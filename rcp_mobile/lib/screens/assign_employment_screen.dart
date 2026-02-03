import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/employment_provider.dart';
import '../providers/employee_provider.dart';
import '../models/employment_type.dart';

class AssignEmploymentScreen extends StatefulWidget {
  final String employeeId;
  
  const AssignEmploymentScreen({
    Key? key,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<AssignEmploymentScreen> createState() => _AssignEmploymentScreenState();
}

class _AssignEmploymentScreenState extends State<AssignEmploymentScreen> {
  final _formKey = GlobalKey<FormState>();
  EmploymentType? _selectedType;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _isLoading = false;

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

  Future<void> _assignEmployment() async {
    if (!_formKey.currentState!.validate() || _selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wybierz typ zatrudnienia'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = Provider.of<EmploymentProvider>(context, listen: false);
    final success = await provider.assignEmployment(
      employeeId: widget.employeeId,
      employmentTypeId: _selectedType!.id,
      startDate: _startDate,
      endDate: _endDate,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        // Reload employee data
        final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
        await employeeProvider.fetchEmployee(widget.employeeId);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Zatrudnienie przypisane'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Błąd przypisywania zatrudnienia'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Przypisz zatrudnienie'),
      ),
      body: Consumer<EmploymentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.employmentTypes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wybierz typ zatrudnienia',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          if (provider.employmentTypes.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.orange[200]!),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.warning, color: Colors.orange[700]),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Brak typów zatrudnienia. Utwórz najpierw typ zatrudnienia.',
                                      style: TextStyle(color: Colors.orange[900]),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...provider.employmentTypes.map((type) {
                              final isSelected = _selectedType?.id == type.id;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: InkWell(
                                  onTap: () => setState(() => _selectedType = type),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(context).primaryColor.withOpacity(0.1)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey[300]!,
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Radio<String>(
                                          value: type.id,
                                          groupValue: _selectedType?.id,
                                          onChanged: (value) {
                                            setState(() => _selectedType = type);
                                          },
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                type.name,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: isSelected
                                                      ? Theme.of(context).primaryColor
                                                      : Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${type.workingHours}h / dzień • Przerwa: ${type.breakTimeFormatted}',
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Okres zatrudnienia',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _startDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setState(() => _startDate = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Data rozpoczęcia',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.calendar_today),
                              ),
                              child: Text(
                                DateFormat('dd.MM.yyyy').format(_startDate),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _endDate ?? _startDate.add(const Duration(days: 365)),
                                firstDate: _startDate,
                                lastDate: DateTime(2100),
                              );
                              setState(() => _endDate = picked);
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Data zakończenia (opcjonalnie)',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.event),
                                suffixIcon: _endDate != null
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () => setState(() => _endDate = null),
                                      )
                                    : null,
                              ),
                              child: Text(
                                _endDate != null
                                    ? DateFormat('dd.MM.yyyy').format(_endDate!)
                                    : 'Nieokreślona',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _endDate != null ? Colors.black87 : Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isLoading || provider.employmentTypes.isEmpty
                        ? null
                        : _assignEmployment,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(_isLoading ? 'Przypisywanie...' : 'Przypisz zatrudnienie'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
