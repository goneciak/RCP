import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/workday_adjustment_provider.dart';
import '../models/workday_adjustment.dart';
import '../l10n/app_localizations.dart';

class WorkdayAdjustmentsScreen extends StatefulWidget {
  const WorkdayAdjustmentsScreen({Key? key}) : super(key: key);

  @override
  State<WorkdayAdjustmentsScreen> createState() => _WorkdayAdjustmentsScreenState();
}

class _WorkdayAdjustmentsScreenState extends State<WorkdayAdjustmentsScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAdjustments();
    });
  }

  Future<void> _loadAdjustments() async {
    final provider = Provider.of<WorkdayAdjustmentProvider>(context, listen: false);
    await provider.getByMonth(_selectedYear, _selectedMonth);
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth += delta;
      if (_selectedMonth > 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else if (_selectedMonth < 1) {
        _selectedMonth = 12;
        _selectedYear--;
      }
    });
    _loadAdjustments();
  }

  @override
  Widget build(BuildContext context) {
    final monthName = DateFormat('LLLL yyyy', 'pl_PL')
        .format(DateTime(_selectedYear, _selectedMonth));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Korekty dni roboczych'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text(
                monthName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAdjustments,
          ),
        ],
      ),
      body: Consumer<WorkdayAdjustmentProvider>(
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
                    onPressed: _loadAdjustments,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Spróbuj ponownie'),
                  ),
                ],
              ),
            );
          }

          if (provider.adjustments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit_calendar, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Brak korekt w $monthName',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadAdjustments,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.adjustments.length,
              itemBuilder: (context, index) {
                final adjustment = provider.adjustments[index];
                return _buildAdjustmentCard(adjustment);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAdjustmentDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAdjustmentCard(WorkdayAdjustment adjustment) {
    final dateFormat = DateFormat('EEEE, d MMMM', 'pl_PL');
    
    Color typeColor;
    IconData typeIcon;
    switch (adjustment.type) {
      case 'EARLY_START':
        typeColor = Colors.blue;
        typeIcon = Icons.wb_sunny;
        break;
      case 'LATE_START':
        typeColor = Colors.orange;
        typeIcon = Icons.schedule;
        break;
      case 'EARLY_END':
        typeColor = Colors.green;
        typeIcon = Icons.home;
        break;
      case 'LATE_END':
        typeColor = Colors.red;
        typeIcon = Icons.nights_stay;
        break;
      default:
        typeColor = Colors.grey;
        typeIcon = Icons.edit;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: typeColor,
          child: Icon(typeIcon, color: Colors.white),
        ),
        title: Text(
          adjustment.typeDisplayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(dateFormat.format(adjustment.date)),
            Text('Godzina: ${adjustment.time}'),
            if (adjustment.reason != null)
              Text(
                adjustment.reason!,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
          ],
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteAdjustment(adjustment),
        ),
      ),
    );
  }

  void _showAddAdjustmentDialog() {
    final reasonController = TextEditingController();
    final timeController = TextEditingController(text: '08:00');
    DateTime selectedDate = DateTime(_selectedYear, _selectedMonth, 1);
    String selectedType = 'LATE_START';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Dodaj korektę'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(_selectedYear - 1),
                        lastDate: DateTime(_selectedYear + 1),
                      );
                      if (picked != null) {
                        setState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Data',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        DateFormat('d MMMM yyyy', 'pl_PL').format(selectedDate),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Typ korekty',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'EARLY_START',
                        child: Text('Wcześniejszy początek'),
                      ),
                      DropdownMenuItem(
                        value: 'LATE_START',
                        child: Text('Późniejszy początek'),
                      ),
                      DropdownMenuItem(
                        value: 'EARLY_END',
                        child: Text('Wcześniejszy koniec'),
                      ),
                      DropdownMenuItem(
                        value: 'LATE_END',
                        child: Text('Późniejszy koniec'),
                      ),
                    ],
                    onChanged: (value) => setState(() => selectedType = value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: timeController,
                    decoration: const InputDecoration(
                      labelText: 'Godzina (HH:MM)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.access_time),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Podaj godzinę';
                      }
                      if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(value)) {
                        return 'Format: HH:MM';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Powód (opcjonalnie)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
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
                  final provider = Provider.of<WorkdayAdjustmentProvider>(context, listen: false);
                  final success = await provider.create(
                    date: selectedDate,
                    time: timeController.text,
                    type: selectedType,
                    reason: reasonController.text.isEmpty ? null : reasonController.text,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success ? 'Korekta dodana' : provider.error ?? 'Błąd',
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
      ),
    );
  }

  void _deleteAdjustment(WorkdayAdjustment adjustment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Usunąć korektę?'),
        content: Text(
          'Czy na pewno chcesz usunąć korektę z dnia ${adjustment.formattedDate}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<WorkdayAdjustmentProvider>(context, listen: false);
              final success = await provider.delete(adjustment.id);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Korekta usunięta' : provider.error ?? 'Błąd',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Usuń'),
          ),
        ],
      ),
    );
  }
}
