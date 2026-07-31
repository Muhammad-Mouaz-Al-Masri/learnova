import 'package:json_annotation/json_annotation.dart';
class UserModel {
  final int id;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'full_name')
  final String fullName;
  final String email;
  final String phone;
  @JsonKey(name: 'date_of_birth')
  final String dateOfBirth;
  @JsonKey(name: 'education_level')
  final String educationLevel;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  String? token;
  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.educationLevel,
    this.avatarUrl,
    token,
  });
  factory UserModel.fromJson(Map<String, dynamic> user_information) {
    return UserModel(
      id: user_information["id"] ?? 0,
      firstName: user_information["first_name"] ?? '',
      lastName: user_information["last_name"] ?? '',
      fullName: user_information["full_name"] ?? '',
      email: user_information["email"] ?? '',
      phone: user_information["phone"] ?? '',
      dateOfBirth: user_information["date_of_birth"] ?? '',
      educationLevel: user_information["education_level"] ?? '',
      avatarUrl: user_information["avatar_url"]??'',
    //  token: user_information["token"],
    );
  }
}
