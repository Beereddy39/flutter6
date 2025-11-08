class Grade {
  int? id;
  String studentName;
  String subject;
  double marks;
  String grade;

  Grade({
    this.id,
    required this.studentName,
    required this.subject,
    required this.marks,
    required this.grade,
  });

  factory Grade.fromMap(Map<String, dynamic> map) {
    return Grade(
      id: map['id'],
      studentName: map['studentName'],
      subject: map['subject'],
      marks: map['marks'],
      grade: map['grade'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentName': studentName,
      'subject': subject,
      'marks': marks,
      'grade': grade,
    };
  }
}