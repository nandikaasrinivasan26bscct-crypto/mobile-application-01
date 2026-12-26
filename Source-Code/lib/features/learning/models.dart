class StoryPage {
  const StoryPage({required this.text, required this.guidance, this.image});
  final String text;
  final String guidance;
  final String? image;
}

class Story {
  const Story({
    required this.id,
    required this.title,
    required this.description,
    required this.topic,
    required this.topicId,
    required this.icon,
    required this.pages,
    required this.takeaway,
  });
  final String id;
  final String title;
  final String description;
  final String topic;
  final String topicId;
  final String icon;
  final List<StoryPage> pages;
  final String takeaway;
}

class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explanation,
  });
  final String prompt;
  final List<String> choices;
  final int answer;
  final String explanation;
}

class SafetyQuiz {
  const SafetyQuiz({
    required this.id,
    required this.title,
    required this.description,
    required this.topicIds,
    required this.questions,
  });
  final String id;
  final String title;
  final String description;
  final List<String> topicIds;
  final List<QuizQuestion> questions;
}
