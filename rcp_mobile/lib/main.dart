import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/invite_provider.dart';
import 'providers/card_provider.dart';
import 'providers/leave_provider.dart';
import 'providers/employment_provider.dart';
import 'providers/holiday_provider.dart';
import 'providers/workday_adjustment_provider.dart';
import 'providers/statistics_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/login_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/monthly_report_screen.dart';
import 'screens/employee_list_screen.dart';
import 'screens/employee_detail_screen.dart';
import 'screens/invite_list_screen.dart';
import 'screens/card_list_screen.dart';
import 'screens/leave_list_screen.dart';
import 'screens/employment_types_screen.dart';
import 'screens/holiday_management_screen.dart';
import 'screens/workday_adjustments_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/unregistered_card_reads_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pl_PL', null);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => InviteProvider()),
        ChangeNotifierProvider(create: (_) => CardProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => EmploymentProvider()),
        ChangeNotifierProvider(create: (_) => HolidayProvider()),
        ChangeNotifierProvider(create: (_) => WorkdayAdjustmentProvider()),
        ChangeNotifierProvider(create: (_) => StatisticsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, SettingsProvider>(
      builder: (context, authProvider, settingsProvider, _) {
        return MaterialApp(
          title: 'System RCP',
          debugShowCheckedModeBanner: false,
          themeMode: settingsProvider.themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2196F3),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2196F3),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            appBarTheme: AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: const Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              iconTheme: const IconThemeData(color: Colors.white),
              titleTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardTheme: CardThemeData(
              elevation: 2,
              color: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: const Color(0xFF2C2C2C),
            ),
            drawerTheme: const DrawerThemeData(
              backgroundColor: Color(0xFF1E1E1E),
            ),
            listTileTheme: const ListTileThemeData(
              iconColor: Colors.white70,
              textColor: Colors.white,
            ),
            dividerColor: Colors.white24,
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: Color(0xFF2196F3),
              foregroundColor: Colors.white,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                elevation: 2,
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
              ),
            ),
            chipTheme: const ChipThemeData(
              backgroundColor: Color(0xFF2C2C2C),
              labelStyle: TextStyle(color: Colors.white),
            ),
          ),
          locale: settingsProvider.locale,
          supportedLocales: const [
            Locale('pl', ''),
            Locale('en', ''),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: authProvider.isAuthenticated
              ? const HomeScreen()
              : const LoginScreen(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/home': (context) => const HomeScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/employees': (context) => const EmployeeListScreen(),
            '/invites': (context) => const InviteListScreen(),
            '/cards': (context) => const CardListScreen(),
            '/leaves': (context) => const LeaveListScreen(),
            '/employment-types': (context) => const EmploymentTypesScreen(),
            '/holidays': (context) => const HolidayManagementScreen(),
            '/workday-adjustments': (context) => const WorkdayAdjustmentsScreen(),
            '/statistics': (context) => const StatisticsScreen(),
            '/unregistered-reads': (context) => const UnregisteredCardReadsScreen(),
            '/settings': (context) => const SettingsScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/monthly-report') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => MonthlyReportScreen(
                  employeeId: args['employeeId'],
                  year: args['year'],
                  month: args['month'],
                ),
              );
            }
            if (settings.name == '/employee-detail') {
              final employeeId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (context) => EmployeeDetailScreen(
                  employeeId: employeeId,
                ),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
