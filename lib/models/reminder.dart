class Reminder {
  final int? id;
  final String title;
  final String? description;
  final DateTime dateTime;
  final bool isCompleted;
  final String? category;

  Reminder({
    this.id,
    required this.title,
    this.description,
    required this.dateTime,
    this.isCompleted = false,
    this.category,
  });

  // Convert Reminder to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'category': category,
    };
  }

  // Create Reminder from Map
  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      dateTime: DateTime.parse(map['dateTime'] as String),
      isCompleted: (map['isCompleted'] as int) == 1,
      category: map['category'] as String?,
    );
  }

  // Copy with method for updating
  Reminder copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dateTime,
    bool? isCompleted,
    String? category,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
    );
  }

  bool get isPast => dateTime.isBefore(DateTime.now());
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }
}