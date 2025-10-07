import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/services/auth_api_service.dart';
import 'data/services/shift_api_service.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/shift_repository_impl.dart';

import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/shift_repository.dart';
import 'domain/usecases/auth_usecases.dart';
import 'domain/usecases/shift_usecases.dart';

import 'presentation/bloc/auth_bloc.dart';
import 'presentation/bloc/shift_bloc.dart';
import 'presentation/screens/auth_screen.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final sharedPreferences = await SharedPreferences.getInstance();
  final dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:3000/api',
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      final token = sharedPreferences.getString('auth_token');
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
    onError: (error, handler) {
      if (error.response?.statusCode == 401) {
        sharedPreferences.remove('auth_token');
      }
      handler.next(error);
    },
  ));

  runApp(TimeTrackerApp(
    sharedPreferences: sharedPreferences,
    dio: dio,
  ));
}

class TimeTrackerApp extends StatelessWidget {
  final SharedPreferences sharedPreferences;
  final Dio dio;

  const TimeTrackerApp({
    super.key,
    required this.sharedPreferences,
    required this.dio,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) {
            final authApiService = AuthApiService(dio);
            final authRepository = AuthRepositoryImpl(authApiService, sharedPreferences);
            
            final loginUseCase = LoginUseCase(authRepository);
            final registerUseCase = RegisterUseCase(authRepository);
            final logoutUseCase = LogoutUseCase(authRepository);
            final getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);

            return AuthBloc(
              loginUseCase: loginUseCase,
              registerUseCase: registerUseCase,
              logoutUseCase: logoutUseCase,
              getCurrentUserUseCase: getCurrentUserUseCase,
            )..add(AuthCheckRequested());
          },
        ),
        
        BlocProvider<ShiftBloc>(
          create: (context) {
            final shiftApiService = ShiftApiService(dio);
            final shiftRepository = ShiftRepositoryImpl(shiftApiService);
            
            final startShiftUseCase = StartShiftUseCase(shiftRepository);
            final finishShiftUseCase = FinishShiftUseCase(shiftRepository);
            final getUserShiftsUseCase = GetUserShiftsUseCase(shiftRepository);
            final getActiveShiftUseCase = GetActiveShiftUseCase(shiftRepository);

            return ShiftBloc(
              startShiftUseCase: startShiftUseCase,
              finishShiftUseCase: finishShiftUseCase,
              getUserShiftsUseCase: getUserShiftsUseCase,
              getActiveShiftUseCase: getActiveShiftUseCase,
            );
          },
        ),
      ],
      child: MaterialApp(
        title: 'Time Tracker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        initialRoute: '/auth',
        routes: {
          '/auth': (context) => const AuthScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}