import 'package:learnova/Models/Auth/user.dart';

class AuthRespond {
  UserModel user;
  String? token;
  int status;
  AuthRespond({required this.user, this.token, required this.status});
  factory AuthRespond.fromJson(Map<String, dynamic> json) {
    return AuthRespond(
      user: UserModel.fromJson(json["data"]['user_information']),
      token: json["data"]["token"],
      status: json["status"],
    );
  }
}
