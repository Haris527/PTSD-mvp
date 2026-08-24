class Question {
  final int itemNumber;
  final String text;

  const Question({
    required this.itemNumber,
    required this.text,
  });

  factory Question.fromJson(
    Map<String, dynamic> json,
  ) {
    return Question(
      itemNumber: json['item_number'] as int,
      text: json['text'] as String,
    );
  }
}