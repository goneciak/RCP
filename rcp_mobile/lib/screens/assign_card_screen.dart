import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/card_provider.dart';
import '../providers/employee_provider.dart';
import '../l10n/app_localizations.dart';

class AssignCardScreen extends StatefulWidget {
  const AssignCardScreen({super.key});

  @override
  State<AssignCardScreen> createState() => _AssignCardScreenState();
}

class _AssignCardScreenState extends State<AssignCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keyController = TextEditingController();

  String? _selectedEmployeeId;
  bool _isLoading = false;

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
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _assignCard() async {
    final l10n = AppLocalizations.of(context)!;
    
    if (!_formKey.currentState!.validate()) return;
    if (_selectedEmployeeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.selectEmployee),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final cardProvider = Provider.of<CardProvider>(context, listen: false);

    final success = await cardProvider.assignCard(
      key: _keyController.text.trim(),
      employeeId: _selectedEmployeeId!,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.cardAssigned),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cardProvider.error ?? l10n.cardAssignError),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final employeeProvider = Provider.of<EmployeeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assignCard),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card key field
              TextFormField(
                controller: _keyController,
                decoration: InputDecoration(
                  labelText: l10n.cardNumber,
                  hintText: l10n.cardNumberHint,
                  prefixIcon: const Icon(Icons.credit_card),
                  helperText: l10n.uniqueCardId,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.enterCardNumber;
                  }
                  if (value.length < 3) {
                    return l10n.cardNumberTooShort;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Employee dropdown
              DropdownButtonFormField<String>(
                value: _selectedEmployeeId,
                decoration: InputDecoration(
                  labelText: l10n.selectEmployee,
                  prefixIcon: const Icon(Icons.person),
                ),
                hint: Text(l10n.selectEmployee),
                items: employeeProvider.employees.map((employee) {
                  return DropdownMenuItem(
                    value: employee.id,
                    child: Text(employee.fullName),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedEmployeeId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return l10n.selectEmployee;
                  }
                  return null;
                },
              ),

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
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Informacje o kartach RFID',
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
                        l10n.cardInfoDesc,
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
                onPressed: _isLoading ? null : _assignCard,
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
                        l10n.assignCard,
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
