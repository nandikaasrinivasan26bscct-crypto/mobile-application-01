import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressSnapshot {
  const ProgressSnapshot({
    this.completedStoryIds = const {},
    this.completedQuizIds = const {},
    this.completedTopicIds = const {},
  });

  final Set<String> completedStoryIds;
  final Set<String> completedQuizIds;
  final Set<String> completedTopicIds;

  factory ProgressSnapshot.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1) {
      throw const FormatException('Unsupported progress data version.');
    }
    return ProgressSnapshot(
      completedStoryIds: _readIds(json['stories']),
      completedQuizIds: _readIds(json['quizzes']),
      completedTopicIds: _readIds(json['topics']),
    );
  }

  static Set<String> _readIds(Object? value) {
    if (value is! List<dynamic> || value.any((item) => item is! String)) {
      throw const FormatException('Progress data has an invalid ID list.');
    }
    return value.cast<String>().toSet();
  }

  Map<String, dynamic> toJson() => {
    'version': 1,
    'stories': completedStoryIds.toList()..sort(),
    'quizzes': completedQuizIds.toList()..sort(),
    'topics': completedTopicIds.toList()..sort(),
  };
}

class ProgressRepository {
  static const _key = 'learning_progress_v1';
  static const _legacyStoriesKey = 'completed_story_ids';
  static Future<void> _writeQueue = Future<void>.value();
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<ProgressSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      final legacyStories = prefs.getStringList(_legacyStoriesKey);
      if (legacyStories == null || legacyStories.isEmpty) {
        return const ProgressSnapshot();
      }
      final migrated = ProgressSnapshot(
        completedStoryIds: legacyStories.toSet(),
      );
      final saved = await prefs.setString(_key, jsonEncode(migrated.toJson()));
      if (!saved) {
        throw StateError('Existing learning progress could not be migrated.');
      }
      await prefs.remove(_legacyStoriesKey);
      return migrated;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Progress data is not an object.');
    }
    return ProgressSnapshot.fromJson(decoded);
  }

  Future<ProgressSnapshot> completeStory(
    String storyId, {
    required String topicId,
  }) => _update(stories: {storyId}, topics: {topicId});

  Future<ProgressSnapshot> completeQuiz(
    String quizId, {
    required Iterable<String> topicIds,
  }) => _update(quizzes: {quizId}, topics: topicIds.toSet());

  Future<ProgressSnapshot> clear() => _update(clearExisting: true);

  Future<ProgressSnapshot> _update({
    Set<String> stories = const {},
    Set<String> quizzes = const {},
    Set<String> topics = const {},
    bool clearExisting = false,
  }) async {
    final operation = _writeQueue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      final current = await load();
      final updated = ProgressSnapshot(
        completedStoryIds: {
          if (!clearExisting) ...current.completedStoryIds,
          ...stories,
        },
        completedQuizIds: {
          if (!clearExisting) ...current.completedQuizIds,
          ...quizzes,
        },
        completedTopicIds: {
          if (!clearExisting) ...current.completedTopicIds,
          ...topics,
        },
      );
      final saved = await prefs.setString(_key, jsonEncode(updated.toJson()));
      if (!saved) {
        throw StateError('Progress could not be saved on this device.');
      }
      if (clearExisting) await prefs.remove(_legacyStoriesKey);
      revision.value++;
      return updated;
    });
    _writeQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
