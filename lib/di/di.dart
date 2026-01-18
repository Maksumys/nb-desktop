import 'package:dio/dio.dart';
import 'package:flutter_application_1/bloc/auth_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setup() async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton(prefs);

  getIt.registerLazySingleton(()=>FlutterSecureStorage());

  getIt.registerLazySingleton(() => Dio());

  getIt.registerLazySingleton(() => AuthBloc());
}