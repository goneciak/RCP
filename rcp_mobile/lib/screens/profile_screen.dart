import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final employee = authProvider.employee;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileHeader(context, user, employee),
            const SizedBox(height: 16),
            _buildAccountInfo(context, user),
            const SizedBox(height: 16),
            if (employee != null) ...[
              _buildEmployeeInfo(context, employee),
              const SizedBox(height: 16),
            ],
            _buildActions(context, authProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(context, user, employee) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                (employee?.firstName ?? user?.displayName ?? '?')[0]
                    .toUpperCase(),
                style: const TextStyle(
                  fontSize: 40,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              employee?.fullName ?? user?.displayName ?? '',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getRoleColor(user?.role).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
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
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInfo(BuildContext context, user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_circle,
                    color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Informacje o koncie',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Email', user?.email ?? '-'),
            const Divider(height: 24),
            _buildInfoRow('Nazwa użytkownika', user?.username ?? '-'),
            const Divider(height: 24),
            _buildInfoRow('ID', user?.id ?? '-'),
            const Divider(height: 24),
            _buildInfoRow(
              'Data utworzenia',
              user?.createdAt != null
                  ? DateFormat('dd.MM.yyyy HH:mm').format(user!.createdAt)
                  : '-',
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'Status',
              user?.isActive ?? false ? 'Aktywny' : 'Nieaktywny',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeInfo(BuildContext context, employee) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Dane pracownika',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Imię', employee.firstName),
            if (employee.middleName != null) ...[
              const Divider(height: 24),
              _buildInfoRow('Drugie imię', employee.middleName!),
            ],
            const Divider(height: 24),
            _buildInfoRow('Nazwisko', employee.lastName),
            if (employee.currentEmployment?.employmentType != null) ...[
              const Divider(height: 24),
              _buildInfoRow(
                'Typ zatrudnienia',
                employee.currentEmployment!.employmentType!.name,
              ),
              const Divider(height: 24),
              _buildInfoRow(
                'Wymiar czasu',
                '${employee.currentEmployment!.employmentType!.workingHours}h',
              ),
            ],
            if (employee.cards != null && employee.cards!.isNotEmpty) ...[
              const Divider(height: 24),
              _buildInfoRow(
                'Liczba kart',
                '${employee.cards!.length}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, AuthProvider authProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Akcje',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _showEditProfileDialog(context, authProvider.user),
              icon: const Icon(Icons.edit),
              label: const Text('Edytuj profil'),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => _showChangePasswordDialog(context),
              icon: const Icon(Icons.lock_reset),
              label: const Text('Zmień hasło'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Wyloguj się'),
                    content:
                        const Text('Czy na pewno chcesz się wylogować?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Anuluj'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Wyloguj'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await authProvider.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushReplacementNamed('/login');
                  }
                }
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Wyloguj się',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zmień hasło'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Stare hasło',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Nowe hasło',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Potwierdź nowe hasło',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Zmień'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      if (newPasswordController.text != confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nowe hasła nie są identyczne'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (newPasswordController.text.length < 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hasło musi mieć minimum 6 znaków'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final authProvider =
          Provider.of<AuthProvider>(context, listen: false);
      await authProvider.changePassword(
        oldPasswordController.text,
        newPasswordController.text,
      );

      if (context.mounted) {
        if (authProvider.error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hasło zostało zmienione'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Błąd: ${authProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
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
    final l10n = AppLocalizations.of(context)!;
    switch (role) {
      case 'SUPER_ADMIN':
        return l10n.superAdmin;
      case 'OWNER':
        return l10n.owner;
      case 'ACCOUNTANT':
        return l10n.accountant;
      case 'MANAGER':
        return l10n.manager;
      case 'EMPLOYEE':
        return l10n.employee;
      default:
        return l10n.unknownRole;
    }
  }

  Future<void> _showEditProfileDialog(BuildContext context, user) async {
    if (user == null) return;

    final usernameController = TextEditingController(text: user.username);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edytuj profil'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Nazwa użytkownika',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Pole wymagane';
                    }
                    if (value.length < 3) {
                      return 'Minimum 3 znaki';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Zapisz'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final success = await authProvider.updateUserProfile(
        username: usernameController.text,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success 
                  ? 'Profil zaktualizowany' 
                  : authProvider.error ?? 'Błąd aktualizacji',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }

    usernameController.dispose();
  }
}
