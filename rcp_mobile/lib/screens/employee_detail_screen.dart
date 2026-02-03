import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/employee_provider.dart';
import '../providers/employment_provider.dart';
import '../models/employee.dart' show Employee, EmployeeCard, PreferredWorkingHours, EmploymentRecord;
import 'assign_employment_screen.dart';

class EmployeeDetailScreen extends StatefulWidget {
  final String employeeId;

  const EmployeeDetailScreen({
    super.key,
    required this.employeeId,
  });

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmployee();
      _loadEmploymentHistory();
    });
  }

  Future<void> _loadEmployee() async {
    final employeeProvider =
        Provider.of<EmployeeProvider>(context, listen: false);
    await employeeProvider.fetchEmployee(widget.employeeId);
  }

  Future<void> _loadEmploymentHistory() async {
    final employmentProvider =
        Provider.of<EmploymentProvider>(context, listen: false);
    await employmentProvider.getEmployeeEmployment(widget.employeeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Szczegóły pracownika'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              final now = DateTime.now();
              Navigator.pushNamed(
                context,
                '/monthly-report',
                arguments: {
                  'employeeId': widget.employeeId,
                  'year': now.year,
                  'month': now.month,
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<EmployeeProvider>(
        builder: (context, employeeProvider, child) {
          if (employeeProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (employeeProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Błąd: ${employeeProvider.error}',
                    style: TextStyle(color: Colors.red[700]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadEmployee,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Spróbuj ponownie'),
                  ),
                ],
              ),
            );
          }

          final employee = employeeProvider.selectedEmployee;
          if (employee == null) {
            return const Center(child: Text('Nie znaleziono pracownika'));
          }

          return RefreshIndicator(
            onRefresh: _loadEmployee,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildBasicInfo(employee),
                  const SizedBox(height: 16),
                  if (employee.currentEmployment != null)
                    _buildEmploymentInfo(employee.currentEmployment!),
                  if (employee.currentEmployment != null)
                    const SizedBox(height: 16),
                  _buildEmploymentHistorySection(),
                  const SizedBox(height: 16),
                  if (employee.cards != null && employee.cards!.isNotEmpty)
                    _buildCardsSection(employee.cards!),
                  if (employee.cards != null && employee.cards!.isNotEmpty)
                    const SizedBox(height: 16),
                  if (employee.preferredWorkingHours != null &&
                      employee.preferredWorkingHours!.isNotEmpty)
                    _buildWorkingHoursSection(
                        employee.preferredWorkingHours!),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AssignEmploymentScreen(
                employeeId: widget.employeeId,
              ),
            ),
          );
          
          if (result == true && mounted) {
            _loadEmployee();
            _loadEmploymentHistory();
          }
        },
        icon: const Icon(Icons.work),
        label: const Text('Przypisz zatrudnienie'),
      ),
    );
  }

  Widget _buildBasicInfo(Employee employee) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                employee.firstName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              employee.fullName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'ID: ${employee.id}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    'Dodano: ${DateFormat('dd.MM.yyyy').format(employee.createdAt)}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmploymentInfo(EmploymentRecord employment) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.work, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Zatrudnienie',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (employment.employmentType != null) ...[
              _buildInfoRow(
                'Typ',
                employment.employmentType!.name,
              ),
              const Divider(height: 24),
              _buildInfoRow(
                'Wymiar czasu',
                '${employment.employmentType!.workingHours}h',
              ),
              const Divider(height: 24),
            ],
            _buildInfoRow(
              'Data rozpoczęcia',
              DateFormat('dd.MM.yyyy').format(employment.startDate),
            ),
            if (employment.endDate != null) ...[
              const Divider(height: 24),
              _buildInfoRow(
                'Data zakończenia',
                DateFormat('dd.MM.yyyy').format(employment.endDate!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCardsSection(List<EmployeeCard> cards) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.credit_card, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Karty (${cards.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...cards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.credit_card,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              Text(
                                'ID: ${card.id}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkingHoursSection(List<PreferredWorkingHours> hours) {
    // Get current/most recent working hours
    final now = DateTime.now();
    final current = hours.firstWhere(
      (h) =>
          h.startDate.isBefore(now) &&
          (h.endDate == null || h.endDate!.isAfter(now)),
      orElse: () => hours.first,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Preferowane godziny',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Godzina rozpoczęcia',
              current.startTime,
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'Obowiązuje od',
              DateFormat('dd.MM.yyyy').format(current.startDate),
            ),
            if (current.endDate != null) ...[
              const Divider(height: 24),
              _buildInfoRow(
                'Obowiązuje do',
                DateFormat('dd.MM.yyyy').format(current.endDate!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmploymentHistorySection() {
    return Consumer<EmploymentProvider>(
      builder: (context, employmentProvider, child) {
        if (employmentProvider.isLoading) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (employmentProvider.employmentRecords.isEmpty) {
          return const SizedBox.shrink();
        }

        final records = employmentProvider.employmentRecords;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.history, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Historia zatrudnienia',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '${records.length}',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...records.map((record) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: record.endDate == null
                              ? Theme.of(context).primaryColor.withOpacity(0.1)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: record.endDate == null
                                ? Theme.of(context).primaryColor.withOpacity(0.3)
                                : Colors.grey[300]!,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (record.endDate == null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'AKTYWNE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 8),
                                if (record.employmentType != null)
                                  Expanded(
                                    child: Text(
                                      record.employmentType!.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.event, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('dd.MM.yyyy')
                                      .format(record.startDate),
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 13,
                                  ),
                                ),
                                if (record.endDate != null) ...[
                                  const Text(' - '),
                                  Text(
                                    DateFormat('dd.MM.yyyy')
                                        .format(record.endDate!),
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 13,
                                    ),
                                  ),
                                ] else ...[
                                  const Text(' - '),
                                  Text(
                                    'obecnie',
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (record.employmentType != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.schedule, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${record.employmentType!.workingHours}h / dzień',
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }
}
