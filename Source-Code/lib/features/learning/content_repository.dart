import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class ContentRepository {
  Future<List<Story>> loadStories() async {
    final raw = await rootBundle.loadString('assets/content/stories.json');
    final List<dynamic> data = _readVersionedList(raw, 'stories');
    return data.map((item) {
      final map = item as Map<String, dynamic>;
      final pages = (map['pages'] as List<dynamic>).map((page) {
        final pageMap = page as Map<String, dynamic>;
        return StoryPage(
          text: pageMap['text'] as String,
          guidance: pageMap['guidance'] as String,
          image: pageMap['image'] as String?,
        );
      }).toList();
      return Story(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        topic: map['topic'] as String,
        topicId: map['topicId'] as String,
        icon: map['icon'] as String,
        pages: pages,
        takeaway: map['takeaway'] as String,
      );
    }).toList();
  }

  Future<List<SafetyQuiz>> loadQuizzes() async {
    final raw = await rootBundle.loadString('assets/content/quizzes.json');
    final List<dynamic> data = _readVersionedList(raw, 'quizzes');
    return data.map((item) {
      final map = item as Map<String, dynamic>;
      final questions = (map['questions'] as List<dynamic>).map((question) {
        final questionMap = question as Map<String, dynamic>;
        return QuizQuestion(
          prompt: questionMap['prompt'] as String,
          choices: (questionMap['choices'] as List<dynamic>)
              .map((choice) => choice as String)
              .toList(),
          answer: questionMap['answer'] as int,
          explanation: questionMap['explanation'] as String,
        );
      }).toList();
      return SafetyQuiz(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        topicIds: (map['topicIds'] as List<dynamic>)
            .map((topic) => topic as String)
            .toList(),
        questions: questions,
      );
    }).toList();
  }

  List<dynamic> _readVersionedList(String raw, String key) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['version'] != 1) {
      throw FormatException('Unsupported bundled content version for $key.');
    }
    final entries = decoded[key];
    if (entries is! List<dynamic>) {
      throw FormatException('Bundled $key content is not a list.');
    }
    return entries;
  }
}
