import 'package:dio/dio.dart';

class AuthService {

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "http://127.0.0.1:8000/api/v1",
    ),
  );

  // REGISTER
  Future<bool> register(
    String email,
    String username,
    String password,
  ) async {

    try {

      final response = await _dio.post(
        "/auth/register",
        data: {
          "email": email,
          "username": username,
          "password": password,
        },
      );

      return response.statusCode == 200;

    } catch (e) {
      print(e);
      return false;
    }
  }

  // LOGIN
  Future<bool> login(
    String username,
    String password,
  ) async {

    try {

      final response = await _dio.post(
        "/auth/login",
        data: FormData.fromMap({
          "username": username,
          "password": password,
        }),
      );

      print(response.data);

      return response.statusCode == 200;

    } catch (e) {
      print(e);
      return false;
    }
  }
}