import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/user.dart';
import '../widgets/employee_widgets.dart';
import '../widgets/today_attendance_card.dart';
import '../l10n/app_localizations.dart';
import 'leave_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attendanceProvider =
        Provider.of<AttendanceProvider>(context, listen: false);

    if (authProvider.employee != null) {
      await attendanceProvider.fetchCurrentMonthReport(
          authProvider.employee!.id);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
            tooltip: l10n.logout,
          ),
        ],
      ),
      drawer: _buildDrawer(context, user),
      body: user == null
          ? Center(child: Text(l10n.noUserData))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildWelcomeCard(context, authProvider),
                    const SizedBox(height: 16),
                    
                    // Employee section
                    if (user.isEmployee == true && authProvider.employee != null) ...[
                      const TodayAttendanceCard(),
                      const SizedBox(height: 16),
                      EmployeeMonthlyCard(employee: authProvider.employee!),
                      const SizedBox(height: 16),
                      const EmployeeQuickActions(),
                      const SizedBox(height: 16),
                    ]
                    // Admin section
                    else ...[
                      if (authProvider.employee != null) ...[ 
                        _buildCurrentMonthSummary(context),
                        const SizedBox(height: 16),
                      ],
                      _buildQuickActions(context, user),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDrawer(BuildContext context, User? user) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.7),
                ],
              ),
            ),
            accountName: Text(
              user?.displayName ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user?.displayName[0].toUpperCase() ?? '?',
                style: TextStyle(
                  fontSize: 32,
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text(l10n.home),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(l10n.profile),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            },
          ),
          if (user?.isEmployee == true && authProvider.employee != null) ...[
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(l10n.myAttendance),
              onTap: () {
                final now = DateTime.now();
                final employee = authProvider.employee!;
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  '/monthly-report',
                  arguments: {
                    'employeeId': employee.id,
                    'year': now.year,
                    'month': now.month,
                    'isSelf': true,
                  },
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.beach_access),
              title: Text(l10n.myLeaves),
              onTap: () {
                final employee = authProvider.employee!;
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LeaveListScreen(employeeId: employee.id),
                  ),
                );
              },
            ),
          ],
          if (user?.canManageEmployees ?? false) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.people),
              title: Text(l10n.employees),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/employees');
              },
            ),
            ListTile(
              leading: const Icon(Icons.beach_access),
              title: Text(l10n.manageLeaves),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/leaves');
              },
            ),
            ListTile(
              leading: const Icon(Icons.work),
              title: Text(l10n.employmentTypes),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/employment-types');
              },
            ),
            ListTile(
              leading: const Icon(Icons.celebration),
              title: Text(l10n.holidays),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/holidays');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_calendar),
              title: Text(l10n.workdayAdjustments),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/workday-adjustments');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: Text(l10n.statistics),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/statistics');
              },
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(l10n.settings),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(l10n.logout,
                style: const TextStyle(color: Colors.red)),
            onTap: () async {
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, AuthProvider authProvider) {
    final l10n = AppLocalizations.of(context)!;
    final user = authProvider.user;
    final employee = authProvider.employee;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.waving_hand,
                    size: 32,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.welcome},',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      Text(
                        employee?.fullName ?? user?.displayName ?? '',
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _getRoleColor(user?.role).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getRoleColor(user?.role).withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getRoleIcon(user?.role),
                    size: 16,
                    color: _getRoleColor(user?.role),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getRoleName(user?.role),
                    style: TextStyle(
                      color: _getRoleColor(user?.role),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              DateFormat('EEEE, d MMMM yyyy', 'pl_PL').format(DateTime.now()),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentMonthSummary(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (context, attendanceProvider, child) {
        final report = attendanceProvider.currentMonthReport;

        if (attendanceProvider.isLoading) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (report == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Icon(Icons.info_outline,
                      size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text(
                    'Brak danych o obecności',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Podsumowanie miesiąca',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        icon: Icons.schedule,
                        label: 'Przepracowane',
                        value: report.totalWorkedFormatted,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        icon: Icons.flag,
                        label: 'Wymagane',
                        value: report.requiredFormatted,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        icon: Icons.trending_up,
                        label: 'Nadgodziny',
                        value: report.overtimeFormatted,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        icon: Icons.trending_down,
                        label: 'Deficyt',
                        value: report.deficitFormatted,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, User? user) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final employee = authProvider.employee;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Szybkie akcje',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (employee != null) ...[
              _buildActionButton(
                context,
                icon: Icons.calendar_month,
                label: 'Miesięczny raport',
                onTap: () {
                  final now = DateTime.now();
                  Navigator.pushNamed(
                    context,
                    '/monthly-report',
                    arguments: {
                      'employeeId': employee.id,
                      'year': now.year,
                      'month': now.month,
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
            _buildActionButton(
              context,
              icon: Icons.person,
              label: 'Mój profil',
              onTap: () {
                Navigator.pushNamed(context, '/profile');
              },
            ),
            if (user?.canManageEmployees ?? false) ...[
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                icon: Icons.people,
                label: 'Lista pracowników',
                onTap: () {
                  Navigator.pushNamed(context, '/employees');
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                icon: Icons.email,
                label: 'Zaproszenia',
                onTap: () {
                  Navigator.pushNamed(context, '/invites');
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                icon: Icons.credit_card,
                label: 'Karty RFID',
                onTap: () {
                  Navigator.pushNamed(context, '/cards');
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                icon: Icons.credit_card_off,
                label: 'Nieprzypisane odczyty',
                onTap: () {
                  Navigator.pushNamed(context, '/unregistered-reads');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Theme.of(context).primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'SUPER_ADMIN':
        return Colors.purple;
      case 'OWNER':
        return Colors.red;
      case 'ACCOUNTANT':
        return Colors.orange;
      case 'MANAGER':
        return Colors.blue;
      case 'EMPLOYEE':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(String? role) {
    switch (role) {
      case 'SUPER_ADMIN':
        return Icons.admin_panel_settings;
      case 'OWNER':
        return Icons.business;
      case 'ACCOUNTANT':
        return Icons.calculate;
      case 'MANAGER':
        return Icons.manage_accounts;
      case 'EMPLOYEE':
        return Icons.person;
      default:
        return Icons.help_outline;
    }
  }

  String _getRoleName(String? role) {
    switch (role) {
      case 'SUPER_ADMIN':
        return 'Super Administrator';
      case 'OWNER':
        return 'Właściciel';
      case 'ACCOUNTANT':
        return 'Księgowy';
      case 'MANAGER':
        return 'Kierownik';
      case 'EMPLOYEE':
        return 'Pracownik';
      default:
        return 'Nieznana rola';
    }
  }
}
