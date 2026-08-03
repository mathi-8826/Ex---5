class MarkRecord {
  const MarkRecord({
    required this.id,
    required this.studentId,
    required this.teacherId,
    required this.subject,
    required this.testName,
    required this.marksObtained,
    required this.maximumMarks,
    required this.percentage,
    required this.grade,
    required this.remarks,
    this.studentName = '',
  });

  final int id;
  final String studentId;
  final String teacherId;
  final String subject;
  final String testName;
  final double marksObtained;
  final double maximumMarks;
  final double percentage;
  final String grade;
  final String remarks;
  final String studentName;

  factory MarkRecord.fromJson(Map<String, dynamic> json) => MarkRecord(
    id: json['id'] as int,
    studentId: json['studentId'] as String,
    teacherId: json['teacherId'] as String,
    subject: json['subject'] as String,
    testName: json['testName'] as String,
    marksObtained: (json['marksObtained'] as num).toDouble(),
    maximumMarks: (json['maximumMarks'] as num).toDouble(),
    percentage: (json['percentage'] as num).toDouble(),
    grade: json['grade'] as String,
    remarks: (json['remarks'] ?? '') as String,
    studentName: (json['studentName'] ?? '') as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'studentId': studentId,
    'teacherId': teacherId,
    'subject': subject,
    'testName': testName,
    'marksObtained': marksObtained,
    'maximumMarks': maximumMarks,
    'percentage': percentage,
    'grade': grade,
    'remarks': remarks,
    'studentName': studentName,
  };
}
