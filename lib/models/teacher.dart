class Teacher {
  const Teacher({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.subject,
    required this.department,
    required this.qualification,
    required this.experience,
    required this.gender,
    required this.address,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String subject;
  final String department;
  final String qualification;
  final String experience;
  final String gender;
  final String address;

  factory Teacher.fromJson(Map<String, dynamic> json) => Teacher(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    phoneNumber: json['phoneNumber'] as String,
    subject: json['subject'] as String,
    department: json['department'] as String,
    qualification: json['qualification'] as String,
    experience: json['experience'] as String,
    gender: json['gender'] as String,
    address: json['address'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phoneNumber': phoneNumber,
    'subject': subject,
    'department': department,
    'qualification': qualification,
    'experience': experience,
    'gender': gender,
    'address': address,
  };
}
