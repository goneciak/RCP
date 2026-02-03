import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/invite_provider.dart';
import '../providers/employee_provider.dart';
import '../providers/auth_provider.dart';
import '../models/employee.dart';
import '../l10n/app_localizations.dart';

class SendInviteScreen extends StatefulWidget {
  const SendInviteScreen({super.key});

  @override
  State<SendInviteScreen> createState() => _SendInviteScreenState();
}

class _SendInviteScreenState extends State<SendInviteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  String _selectedRole = 'EMPLOYEE';
  String? _selectedEmployeeId;
  bool _isLoading = false;

  final List<Map<String, String>> _availableRoles = [
    {'value': 'EMPLOYEE', 'label': 'Pracownik'},
    {'value': 'MANAGER', 'label': 'Kierownik'},
    {'value': 'ACCOUNTANT', 'label': 'Księgowy'},
    {'value': 'OWNER', 'label': 'Właściciel'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmployees();
    });
  }

  Future<void> _loadEmployees() async {
    final employeeProvider =
        Provider.of<EmployeeProvider>(context, listen: false);
    await employeeProvider.fetchEmployees();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendInvite() async {
    final l10n = AppLocalizations.of(context)!;
    
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final inviteProvider = Provider.of<InviteProvider>(context, listen: false);

    final success = await inviteProvider.sendInvite(
      email: _emailController.text.trim(),
      role: _selectedRole,
      employeeId: _selectedEmployeeId,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.inviteSent),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(inviteProvider.error ?? l10n.inviteError),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    final isSuperAdmin = authProvider.user?.role == 'SUPER_ADMIN';

    // Dostępne role zależą od roli usera
    final availableRoles = isSuperAdmin
        ? [
            ..._availableRoles,
            {'value': 'SUPER_ADMIN', 'label': 'Super Admin'}
          ]
        : _availableRoles;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sendInvite),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Email field
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: l10n.email,
                  hintText: 'jan.kowalski@firma.pl',
                  prefixIcon: const Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.fieldRequired;
                  }
                  if (!value.contains('@')) {
                    return l10n.invalidEmail;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Role dropdown
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: InputDecoration(
                  labelText: l10n.role,
                  prefixIcon: const Icon(Icons.badge),
                ),
                items: availableRoles
                    .map((role) => DropdownMenuItem(
                          value: role['value'],
                          child: Text(role['label']!),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRole = value!;
                    // Reset employee selection when changing role
                    if (value != 'EMPLOYEE') {
                      _selectedEmployeeId = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 24),

              // Employee dropdown (optional, only for EMPLOYEE role)
              if (_selectedRole == 'EMPLOYEE') ...[
                DropdownButtonFormField<String>(
                  value: _selectedEmployeeId,
                  decoration: const InputDecoration(
                    labelText: 'Powiązany pracownik (opcjonalnie)',
                    hintText: 'Wybierz pracownika',
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Bez powiązania'),
                    ),
                    ...employeeProvider.employees.map((employee) {
                      return DropdownMenuItem(
                        value: employee.id,
                        child: Text(employee.fullName),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedEmployeeId = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Powiązanie z pracownikiem łączy konto użytkownika z danymi pracownika (karty, obecność)',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Info card
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.mail_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Jak to działa?',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '1. Pracownik otrzyma email z linkiem aktywacyjnym\n'
                        '2. Kliknie w link i ustawi hasło\n'
                        '3. Będzie mógł zalogować się do systemu',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : _sendInvite,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        l10n.sendInvite,
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
