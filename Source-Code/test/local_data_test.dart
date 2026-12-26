import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safety_learning/core/storage/secure_store.dart';
import 'package:safety_learning/features/learning/content_repository.dart';
import 'package:safety_learning/features/learning/models.dart';
import 'package:safety_learning/features/learning/quiz_screen.dart';
import 'package:safety_learning/features/learning/story_reader_screen.dart';
import 'package:safety_learning/features/parent/parent_access_repository.dart';
import 'package:safety_learning/features/progress/progress_repository.dart';
import 'package:safety_learning/features/trusted_adults/trusted_adults_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('bundled offline content', () {
    test('loads six stories and quizzes with usable question data', () async {
      final repository = ContentRepository();
      final stories = await repository.loadStories();
      final quizzes = await repository.loadQuizzes();

      expect(stories, hasLength(6));
      expect(stories.every((story) => story.pages.isNotEmpty), isTrue);
      expect(
        stories.every(
          (story) => story.pages.every((page) => page.guidance.isNotEmpty),
        ),
        isTrue,
      );
      expect(quizzes, isNotEmpty);
      expect(
        quizzes.every(
          (quiz) => quiz.questions.every(
            (question) =>
                question.choices.isNotEmpty &&
                question.answer >= 0 &&
                question.answer < question.choices.length,
          ),
        ),
        isTrue,
      );
    });
  });

  group('learning progress', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('merges stories, quizzes and topics across writes', () async {
      final repository = ProgressRepository();
      await Future.wait([
        repository.completeStory('story-a', topicId: 'boundaries'),
        repository.completeQuiz(
          'quiz-a',
          topicIds: const ['boundaries', 'speaking-up'],
        ),
      ]);

      final restored = await ProgressRepository().load();
      expect(restored.completedStoryIds, contains('story-a'));
      expect(restored.completedQuizIds, contains('quiz-a'));
      expect(
        restored.completedTopicIds,
        containsAll(['boundaries', 'speaking-up']),
      );
    });

    group('activity completion', () {
      setUp(() => SharedPreferences.setMockInitialValues({}));

      testWidgets('story reader changes pages and exposes page progress', (
        tester,
      ) async {
        const story = Story(
          id: 'story-test',
          title: 'Test story',
          description: 'A short test.',
          topic: 'Boundaries',
          topicId: 'boundaries',
          icon: 'favorite',
          pages: [
            StoryPage(text: 'First page.', guidance: 'Illustration one.'),
            StoryPage(
              text: 'I can ask for help.',
              guidance: 'A trusted adult listens.',
            ),
          ],
          takeaway: 'I can ask for help.',
        );
        await tester.pumpWidget(
          const MaterialApp(home: StoryReaderScreen(story: story)),
        );
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        expect(find.text('I can ask for help.'), findsOneWidget);
        expect(find.text('Page 2 of 2'), findsOneWidget);
      });

      testWidgets('quiz gives kind feedback after an answer', (tester) async {
        const quiz = SafetyQuiz(
          id: 'quiz-test',
          title: 'Test quiz',
          description: 'A short test.',
          topicIds: ['speaking-up'],
          questions: [
            QuizQuestion(
              prompt: 'What can you do?',
              choices: ['Tell a trusted adult', 'Keep an unsafe secret'],
              answer: 0,
              explanation: 'A trusted adult can help.',
            ),
          ],
        );
        await tester.pumpWidget(
          const MaterialApp(home: QuizRunScreen(quiz: quiz)),
        );
        await tester.tap(find.text('Tell a trusted adult'));
        await tester.pump();
        await tester.tap(find.text('Check answer'));
        await tester.pump();
        expect(find.text('A trusted adult can help.'), findsOneWidget);
      });
    });

    test('clears only local progress markers', () async {
      final repository = ProgressRepository();
      await repository.completeStory('story-a', topicId: 'boundaries');
      await repository.clear();

      final restored = await repository.load();
      expect(restored.completedStoryIds, isEmpty);
      expect(restored.completedQuizIds, isEmpty);
      expect(restored.completedTopicIds, isEmpty);
    });

    test('migrates previously saved story progress', () async {
      SharedPreferences.setMockInitialValues({
        'completed_story_ids': ['story-old'],
      });
      final restored = await ProgressRepository().load();
      expect(restored.completedStoryIds, contains('story-old'));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('completed_story_ids'), isNull);
    });

    test(
      'rejects invalid stored progress rather than silently resetting',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('learning_progress_v1', '{"version":9}');
        await expectLater(ProgressRepository().load(), throwsFormatException);
      },
    );
  });

  group('trusted-adult records', () {
    test('migrates the earlier local record format', () async {
      final store = _MemorySecureStore()
        ..values['trusted_adults'] =
            '[{"id":"old-1","name":"Grandparent","relationship":"Family"}]';
      final repository = TrustedAdultsRepository(storage: store);

      final restored = await repository.load();
      expect(restored.adults.single.name, 'Grandparent');
      expect(store.values.containsKey('trusted_adults'), isFalse);
    });

    test('keeps optional contact private and rejects a stale save', () async {
      final store = _MemorySecureStore();
      final repository = TrustedAdultsRepository(storage: store);
      const adult = TrustedAdult(
        id: 'adult-1',
        name: 'Auntie',
        relationship: 'Family',
        contact: '555-0100',
      );
      final saved = await repository.save(
        adults: const [adult],
        expectedRevision: 0,
      );
      final current = await repository.load();
      expect(current.adults.single.contact, '555-0100');
      expect(store.values['trusted_adults_v1'], contains('"version":1'));

      await repository.save(
        adults: const [adult],
        expectedRevision: saved.revision,
      );
      await expectLater(
        repository.save(adults: const [], expectedRevision: saved.revision),
        throwsStateError,
      );
      expect((await repository.load()).adults, hasLength(1));
    });
  });

  group('parent access', () {
    test('stores a salted verifier and requires confirmation', () async {
      final store = _MemorySecureStore();
      final repository = ParentAccessRepository(storage: store);

      expect(await repository.verifyOrCreate('1234'), isFalse);
      expect(
        await repository.verifyOrCreate('1234', confirmation: '4321'),
        isFalse,
      );
      expect(
        await repository.verifyOrCreate('1234', confirmation: '1234'),
        isTrue,
      );
      final verifier = store.values['parent_access_verifier_v1']!;
      expect(verifier, isNot(contains('1234')));
      expect(await repository.verifyOrCreate('4321'), isFalse);
      expect(await repository.verifyOrCreate('1234'), isTrue);
    });
  });
}

class _MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }
}
