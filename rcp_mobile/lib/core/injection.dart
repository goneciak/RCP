import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/employee_provider.dart';
import '../providers/invite_provider.dart';
import '../providers/card_provider.dart';

final getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() {
  // Services
  getIt.registerLazySingleton<ApiService>(() => ApiService());

  // Providers
  getIt.registerLazySingleton<AuthProvider>(() => AuthProvider());
  getIt.registerLazySingleton<AttendanceProvider>(() => AttendanceProvider());
  getIt.registerLazySingleton<EmployeeProvider>(() => EmployeeProvider());
  getIt.registerLazySingleton<InviteProvider>(() => InviteProvider());
  getIt.registerLazySingleton<CardProvider>(() => CardProvider());
}
