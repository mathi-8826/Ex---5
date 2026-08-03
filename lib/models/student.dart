class Student {
  const Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.registerNumber,
    required this.department,
    required this.year,
    required this.section,
    required this.gender,
    required this.dateOfBirth,
    required this.email,
    required this.phoneNumber,
    required this.parentName,
    required this.parentPhone,
    required this.address,
    required this.teacherId,
  });

  final String id;
  final String name;
  final String rollNumber;
  final String registerNumber;
  final String department;
  final String year;
  final String section;
  final String gender;
  final String dateOfBirth;
  final String email;
  final String phoneNumber;
  final String parentName;
  final String parentPhone;
  final String address;
  final String teacherId;

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: json['id'] as String,
    name: json['name'] as String,
    rollNumber: json['rollNumber'] as String,
    registerNumber: json['registerNumber'] as String,
    department: json['department'] as String,
    year: json['year'] as String,
    section: json['section'] as String,
    gender: json['gender'] as String,
    dateOfBirth: json['dateOfBirth'] as String,
    email: json['email'] as String,
    phoneNumber: json['phoneNumber'] as String,
    parentName: json['parentName'] as String,
    parentPhone: json['parentPhone'] as String,
    address: json['address'] as String,
    teacherId: json['teacherId'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'rollNumber': rollNumber,
    'registerNumber': registerNumber,
    'department': department,
    'year': year,
    'section': section,
    'gender': gender,
    'dateOfBirth': dateOfBirth,
    'email': email,
    'phoneNumber': phoneNumber,
    'parentName': parentName,
    'parentPhone': parentPhone,
    'address': address,
    'teacherId': teacherId,
  };
}
