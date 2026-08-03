class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.date,
    required this.studentId,
    required this.teacherId,
    required this.status,
    this.studentName = '',
  });

  final int id;
  final String date;
  final String studentId;
  final String teacherId;
  final String status;
  final String studentName;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'] as int,
        date: json['date'] as String,
        studentId: json['studentId'] as String,
        teacherId: json['teacherId'] as String,
        status: json['status'] as String,
        studentName: (json['studentName'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'studentId': studentId,
    'teacherId': teacherId,
    'status': status,
    'studentName': studentName,
  };
}
