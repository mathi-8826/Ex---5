class Assignment {
  const Assignment({
    required this.id,
    required this.teacherId,
    required this.studentIds,
    required this.updatedAt,
  });

  final int id;
  final String teacherId;
  final List<String> studentIds;
  final String updatedAt;

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
    id: json['id'] as int,
    teacherId: json['teacherId'] as String,
    studentIds: (json['studentIds'] as List<dynamic>).cast<String>(),
    updatedAt: json['updatedAt'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'teacherId': teacherId,
    'studentIds': studentIds,
    'updatedAt': updatedAt,
  };
}
