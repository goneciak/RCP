import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/attendance_provider.dart';
import '../models/monthly_report.dart';
import '../l10n/app_localizations.dart';

class MonthlyReportScreen extends StatefulWidget {
  final String employeeId;
  final int year;
  final int month;

  const MonthlyReportScreen({
    super.key,
    required this.employeeId,
    required this.year,
    required this.month,
  });

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen>
    with SingleTickerProviderStateMixin {
  late int _currentYear;
  late int _currentMonth;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _currentYear = widget.year;
    _currentMonth = widget.month;
    _tabController = TabController(length: 2, vsync: this);
    _loadReport();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    final attendanceProvider =
        Provider.of<AttendanceProvider>(context, listen: false);
    await attendanceProvider.fetchMonthlyReport(
      widget.employeeId,
      _currentYear,
      _currentMonth,
    );
  }

  void _previousMonth() {
    setState(() {
      if (_currentMonth == 1) {
        _currentMonth = 12;
        _currentYear--;
      } else {
        _currentMonth--;
      }
    });
    _loadReport();
  }

  void _nextMonth() {
    setState(() {
      if (_currentMonth == 12) {
        _currentMonth = 1;
        _currentYear++;
      } else {
        _currentMonth++;
      }
    });
    _loadReport();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Raport miesięczny'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _showDownloadDialog(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Podsumowanie', icon: Icon(Icons.summarize)),
            Tab(text: 'Szczegóły dni', icon: Icon(Icons.list)),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: Consumer<AttendanceProvider>(
              builder: (context, attendanceProvider, child) {
                if (attendanceProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (attendanceProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 64, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text(
                          'Błąd: ${attendanceProvider.error}',
                          style: TextStyle(color: Colors.red[700]),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadReport,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Spróbuj ponownie'),
                        ),
                      ],
                    ),
                  );
                }

                final report = attendanceProvider.currentMonthReport;
                if (report == null) {
                  return const Center(
                    child: Text('Brak danych dla wybranego miesiąca'),
                  );
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Summary
                    RefreshIndicator(
                      onRefresh: _loadReport,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: _buildSummaryCard(report),
                      ),
                    ),

                    // Tab 2: Days Table
                    RefreshIndicator(
                      onRefresh: _loadReport,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: _buildDaysTable(report),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _previousMonth,
          ),
          Text(
            DateFormat('MMMM yyyy', 'pl_PL')
                .format(DateTime(_currentYear, _currentMonth)),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextMonth,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(MonthlyReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Podsumowanie',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            _buildSummaryRow(
              'Przepracowane',
              report.totalWorkedFormatted,
              Colors.blue,
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              'Wymagane',
              report.requiredFormatted,
              Colors.orange,
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              'Nadgodziny',
              report.overtimeFormatted,
              Colors.green,
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              'Deficyt',
              report.deficitFormatted,
              Colors.red,
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              'Urlopy',
              '${report.totalLeaveHours}h ${report.totalLeaveMinutes}m',
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDaysTable(MonthlyReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Szczegóły dni',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                  Theme.of(context).primaryColor.withOpacity(0.1),
                ),
                columns: const [
                  DataColumn(label: Text('Data')),
                  DataColumn(label: Text('Typ')),
                  DataColumn(label: Text('Wejście')),
                  DataColumn(label: Text('Wyjście')),
                  DataColumn(label: Text('Przepracowane')),
                  DataColumn(label: Text('Wymagane')),
                ],
                rows: report.reportData.map((day) {
                  return DataRow(
                    cells: [
                      DataCell(Text(day.date)),
                      DataCell(_buildDayTypeChip(day.type)),
                      DataCell(Text(day.startTime ?? '-')),
                      DataCell(Text(day.endTime ?? '-')),
                      DataCell(Text(day.workedFormatted)),
                      DataCell(Text(day.requiredFormatted)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayTypeChip(String type) {
    Color color;
    if (type.toLowerCase().contains('weekend') ||
        type.toLowerCase().contains('sobota') ||
        type.toLowerCase().contains('niedziela')) {
      color = Colors.orange;
    } else if (type.toLowerCase().contains('holiday') ||
        type.toLowerCase().contains('święto')) {
      color = Colors.red;
    } else {
      color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        type,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _showDownloadDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pobierz raport'),
        content: const Text('Wybierz format pliku do pobrania:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _downloadReport('pdf');
            },
            child: const Text('PDF'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _downloadReport('csv');
            },
            child: const Text('CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuluj'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadReport(String format) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pobieranie raportu $format...'),
        duration: const Duration(seconds: 2),
      ),
    );

    // TODO: Implement actual download with path_provider and file_picker
    // This would require additional permissions and platform-specific setup
  }
}
