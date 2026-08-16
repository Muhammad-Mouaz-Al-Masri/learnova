import 'package:learnova/Models/Auth/user.dart';

class AuthRespond {
  final UserModel? user;
  final String? token;
  final int status;

  AuthRespond({this.user, this.token, required this.status});

  factory AuthRespond.fromJson(Map<String, dynamic> json) {
    // ✅ الوصول الآمن إلى data و user_information
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final userInfo = data['user_information'] as Map<String, dynamic>? ?? {};

    return AuthRespond(
      user: userInfo.isNotEmpty ? UserModel.fromJson(userInfo) : null,
      token: data['token'] as String?,
      status: (json['status'] as int?) ?? 0,
    );
  }
}
