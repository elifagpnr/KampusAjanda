/// Haftalık ders programındaki bir ders (ekran 5, 8).
/// Firestore'da: users/{uid}/courses/{slotId}, telefonda da Hive'da saklanır.
class CourseSlot {
  const CourseSlot({
    required this.day,
    required this.startHour,
    required this.endHour,
  });

  final int day; // 1 = Pazartesi ... 5 = Cuma
  final int startHour; // ör. 9
  final int endHour; // ör. 11

  factory CourseSlot.fromJson(Map<String, dynamic> json) {
    return CourseSlot(
      day: json['day'] as int,
      startHour: json['startHour'] as int,
      endHour: json['endHour'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'startHour': startHour,
      'endHour': endHour,
    };
  }
}
