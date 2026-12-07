import 'package:dio/dio.dart';

class PasswordRepository {
  final Dio dio;

  PasswordRepository(this.dio);

  Future<String> generatePassword({
    int length = 16,
    bool excludeNumbers = false,
    bool excludeSpecialChars = false,
  }) async {
    var result = '';
    var attempts = 0;

    while (result.length < length) {
      if (++attempts > 10) {
        throw Exception('Не удалось набрать пароль нужной длины');
      }

      final response = await dio.get(
        'passwordgenerator',
        queryParameters: {'length': length},
      );
      var chunk = response.data['random_password'] as String;

      if (excludeNumbers) {
        chunk = chunk.replaceAll(RegExp(r'[0-9]'), '');
      }
      if (excludeSpecialChars) {
        chunk = chunk.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
      }
      result += chunk;
    }

    return result.substring(0, length);
  }
}
