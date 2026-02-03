import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/holiday_provider.dart';
import '../l10n/app_localizations.dart';
import '../models/holiday.dart';

class HolidayManagementScreen extends StatefulWidget {
  const HolidayManagementScreen({Key? key}) : super(key: key);

  @override
  State<HolidayManagementScreen> createState() => _HolidayManagementScreenState();
}

class _HolidayManagementScreenState extends State<HolidayManagementScreen> {
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHolidays();
    });
  }

  Future<void> _loadHolidays() async {
    final provider = Provider.of<HolidayProvider>(context, listen: false);
    await provider.getHolidays(_selectedYear);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalendarz świąt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() => _selectedYear--);
              _loadHolidays();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text(
                _selectedYear.toString(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() => _selectedYear++);
              _loadHolidays();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHolidays,
          ),
        ],
      ),
      body: Consumer<HolidayProvider>(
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
                    onPressed: _loadHolidays,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Spróbuj ponownie'),
                  ),
                ],
              ),
            );
          }

          if (provider.holidays.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.celebration, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Brak świąt w roku $_selectedYear',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadHolidays,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.holidays.length,
              itemBuilder: (context, index) {
                final holiday = provider.holidays[index];
                return _buildHolidayCard(holiday);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddHolidayDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHolidayCard(Holiday holiday) {
    final dateFormat = DateFormat('EEEE, d MMMM', 'pl_PL');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: holiday.isFixed ? Colors.blue : Colors.orange,
          child: Icon(
            holiday.isFixed ? Icons.event : Icons.event_available,
            color: Colors.white,
          ),
        ),
        title: Text(
          holiday.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(dateFormat.format(holiday.date)),
            Text(
              holiday.isFixed ? 'Święto stałe' : 'Święto ruchome',
              style: TextStyle(
                color: holiday.isFixed ? Colors.blue : Colors.orange,
                fontSize: 12,
              ),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteHoliday(holiday),
        ),
      ),
    );
  }

  void _showAddHolidayDialog() {
    final nameController = TextEditingController();
    DateTime selectedDate = DateTime(_selectedYear, 1, 1);
    bool isFixed = true;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Dodaj święto'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nazwa święta',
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
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(_selectedYear, 1, 1),
                      lastDate: DateTime(_selectedYear, 12, 31),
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
                SwitchListTile(
                  title: const Text('Święto stałe'),
                  subtitle: Text(
                    isFixed 
                        ? 'Co roku w tym samym dniu' 
                        : 'Data zmienia się',
                  ),
                  value: isFixed,
                  onChanged: (value) => setState(() => isFixed = value),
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
                  final provider = Provider.of<HolidayProvider>(context, listen: false);
                  final success = await provider.addHoliday(
                    name: nameController.text,
                    date: selectedDate,
                    isFixed: isFixed,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success ? 'Święto dodane' : provider.error ?? 'Błąd',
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

  void _deleteHoliday(Holiday holiday) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Usunąć święto?'),
        content: Text('Czy na pewno chcesz usunąć święto "${holiday.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<HolidayProvider>(context, listen: false);
              final success = await provider.deleteHoliday(holiday.id!, _selectedYear);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Święto usunięte' : provider.error ?? 'Błąd',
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
