import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../data/history_storage.dart';
import '../data/password_repository.dart';
import 'auth_interceptor.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  getIt.registerSingleton<Dio>(
    Dio(BaseOptions(baseUrl: 'https://api.api-ninjas.com/v1/'))
      ..interceptors.addAll([
        AuthInterceptor(dotenv.env['API_KEY'] ?? ''),
        PrettyDioLogger(requestHeader: true, responseBody: true),
      ]),
  );

  getIt.registerSingleton<PasswordRepository>(PasswordRepository(getIt<Dio>()));
  getIt.registerSingleton<HistoryStorage>(HistoryStorage());
}
