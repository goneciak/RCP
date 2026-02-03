import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employment_provider.dart';
import '../models/employment_type.dart';
import '../l10n/app_localizations.dart';

class EmploymentTypesScreen extends StatefulWidget {
  const EmploymentTypesScreen({Key? key}) : super(key: key);

  @override
  State<EmploymentTypesScreen> createState() => _EmploymentTypesScreenState();
}

class _EmploymentTypesScreenState extends State<EmploymentTypesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmploymentTypes();
    });
  }

  Future<void> _loadEmploymentTypes() async {
    final provider = Provider.of<EmploymentProvider>(context, listen: false);
    await provider.getEmploymentTypes();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.employmentTypes),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEmploymentTypes,
          ),
        ],
      ),
      body: Consumer<EmploymentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    provider.error!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadEmploymentTypes,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Spróbuj ponownie'),
                  ),
                ],
              ),
            );
          }

          if (provider.employmentTypes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.work_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Brak typów zatrudnienia',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadEmploymentTypes,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.employmentTypes.length,
              itemBuilder: (context, index) {
                final employmentType = provider.employmentTypes[index];
                return _buildEmploymentTypeCard(employmentType);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEmploymentTypeDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmploymentTypeCard(EmploymentType employmentType) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Text(
            '${employmentType.workingHours.toInt()}h',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        title: Text(
          employmentType.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Godziny pracy: ${employmentType.workingHours}h'),
            Text('Przerwa: ${employmentType.breakTimeFormatted}'),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  void _showAddEmploymentTypeDialog() {
    final nameController = TextEditingController();
    final hoursController = TextEditingController(text: '8');
    final breakController = TextEditingController(text: '30');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dodaj typ zatrudnienia'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nazwa',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Podaj nazwę';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: hoursController,
                decoration: const InputDecoration(
                  labelText: 'Godziny pracy',
                  border: OutlineInputBorder(),
                  suffixText: 'h',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Podaj godziny';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Nieprawidłowa wartość';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: breakController,
                decoration: const InputDecoration(
                  labelText: 'Czas przerwy',
                  border: OutlineInputBorder(),
                  suffixText: 'min',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Podaj czas przerwy';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Nieprawidłowa wartość';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context);
                final provider = Provider.of<EmploymentProvider>(context, listen: false);
                final success = await provider.createEmploymentType(
                  name: nameController.text,
                  workingHours: double.parse(hoursController.text),
                  breakTimeMinutes: int.parse(breakController.text),
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success ? 'Typ zatrudnienia dodany' : provider.error ?? 'Błąd',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Dodaj'),
          ),
        ],
      ),
    );
  }
}
