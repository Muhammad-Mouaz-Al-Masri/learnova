import 'dart:core';
import 'package:dio/dio.dart';
import 'package:learnova/Models/Auth/auth_responde.dart';
import 'package:learnova/core/network/api_exceptions.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class AuthRepo {
  ApiServices apiServices = ApiServices();
  AuthRespond? authRespond;
  Future<AuthRespond?> postAuth({
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String email,
    required String password,
    required String password_confirmation,
  }) async {
    try {
      print("I Am in postAuth");

      print(first_name);
      print(last_name);
      print(phone);
      print(date_of_birth);
      print(education_level);
      print(email);
      print(password);
      print(password_confirmation);

      Response responde;
      responde = await apiServices.post('register', {
        "first_name": first_name,
        "last_name": last_name,
        "phone": phone,
        "date_of_birth": date_of_birth,
        "education_level": education_level,
        "email": email,
        "password": password,
        "password_confirmation": password_confirmation,
        "avatar_url": null,
      });
      print(responde.data);
      AuthRespond authRespond = AuthRespond.fromJson(responde.data);
      print('I Am after reponse');
      print(authRespond.user.email);
      print(authRespond.user.email);
      print(authRespond.user.email);
      print(authRespond.user.email);

      print(authRespond.user);
      print(authRespond.token);
      print(authRespond.status);

      return authRespond;
    } on DioException catch (e) {
      ApiExceptions.handeError(e);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<AuthRespond?> verifyOtp({
    required String email,
    required String otp,
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String password,
    required String password_confirmed,
  }) async {
    try {
      // 1. يجب تحويل البيانات إلى FormData لأن الـ API يتوقع ذلك
      FormData formData = FormData.fromMap({
        "first_name": first_name,
        "last_name": last_name,
        "phone": phone,
        "date_of_birth": date_of_birth,
        "education_level": education_level,
        "email": email,
        "password": password,
        "password_confirmed": password_confirmed,
        // "avatar_url": "", // اتركها غير موجودة إذا لم يكن هناك صورة
      });

      // 2. تمرير الـ email والـ otp كـ queryParameters
      final Response response = await apiServices.post(
        'verify-otp',
        formData, // تمرير الـ FormData
        queryParameters: {"email": email, "otp_code": otp},
      );
      print(response.data);
      print(response.data);
      print(response.data);
      print(response.data);

      // التحقق من أن الاستجابة ليست null (بسبب التعديل القادم في ApiServices)
      if (response.statusCode == 200) {
        final authRespond = AuthRespond.fromJson(response.data);

        if (authRespond.token != null) {
          await PrefHelper.saveToken(authRespond.token!);
        }
        return authRespond;
      }
    } on DioException catch (e) {
      // الآن سيتم التقاط الخطأ هنا بشكل صحيح
      print('❌ Status: ${e.response?.statusCode}');
      print('❌ Data: ${e.response?.data}');
      ApiExceptions.handeError(e);
    } catch (e) {
      print("❌ خطأ عام: $e");
    }
    return null;
  }

  /*

  Future<AuthRespond?> verifyOtp({
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String email,
    required String password,
    required String password_confirmed,
    required String otp,
  }) async {
    try {
      final responde = await apiServices.post(
        'verify-otp',
        {
          "first_name": first_name,
          "last_name": last_name,
          "phone": phone,
          "date_of_birth": date_of_birth,
          "education_level": education_level,
          "password": password,
          "password_confirmed": password_confirmed,
          "avatar_url": null,
          "otp_code": otp,
          "email": email,
        },
        queryParameters: {"otp_code": otp, "email": email},
      );

      var authRespond = AuthRespond.fromJson(responde.data);
      await PrefHelper.saveToken(authRespond.token!);
      print(authRespond.token);
      return authRespond;
    } on DioException catch (e) {
      ApiExceptions.handeError(e);
    } catch (e) {
      print(e);
    }
    return null;
  }

  /*
  Future<UserModel?> signUp({
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String email,
    required String password,
    required String password_confirmation,
  }) async {
    try {
      final responde = await apiServices.post('register', {
        "first_name": first_name,
        "last_name": last_name,
        "phone": phone,
        "date_of_birth": date_of_birth,
        "education_level": education_level,
        "email": email,
        "password": password,
        "password_confirmation": password_confirmation,
        "avatar_url": null,
      });
      var user = UserModel.fromJson(responde.data);
      return user;
    } on DioException catch (e) {
      ApiExceptions.handeError(e);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<UserModel?> verifyOtp({
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String email,
    required String password,
    required String password_confirmation,
    required int otp,
  }) async {
    try {
      final responde = await apiServices.post(
        'register',
        {
          "first_name": first_name,
          "last_name": last_name,
          "phone": phone,
          "date_of_birth": date_of_birth,
          "education_level": education_level,
          "email": email,
          "password": password,
          "password_confirmation": password_confirmation,
          "avatar_url": null,
        },
        queryParameters: {"email": email, "otp_code": otp},
      );
      var user = UserModel.fromJson(responde.data);
      return user;
    } on DioException catch (e) {
      ApiExceptions.handeError(e);
    } catch (e) {
      print(e);
    }
    return null;
  }*/**/
}
