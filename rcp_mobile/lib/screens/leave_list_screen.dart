import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/leave_provider.dart';
import '../models/leave.dart';
import 'add_leave_screen.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

class LeaveListScreen extends StatefulWidget {
  final String? employeeId; // Optional: filter by employee

  const LeaveListScreen({Key? key, this.employeeId}) : super(key: key);

  @override
  State<LeaveListScreen> createState() => _LeaveListScreenState();
}

class _LeaveListScreenState extends State<LeaveListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLeaves();
    });
  }

  Future<void> _loadLeaves() async {
    final provider = Provider.of<LeaveProvider>(context, listen: false);
    await provider.getLeaves();
    
    // If employeeId specified, also load remaining leave
    if (widget.employeeId != null) {
      await provider.getRemainingLeave(widget.employeeId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Urlopy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLeaves,
          ),
        ],
      ),
      body: Consumer<LeaveProvider>(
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
                    onPressed: _loadLeaves,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Spróbuj ponownie'),
                  ),
                ],
              ),
            );
          }

          final leaves = widget.employeeId != null
              ? provider.getLeavesForEmployee(widget.employeeId!)
              : provider.leaves;

          return Column(
            children: [
              // Remaining leave card (if employee specified)
              if (widget.employeeId != null && provider.remainingLeave != null)
                _buildRemainingLeaveCard(provider.remainingLeave!),
              
              // Leaves list
              Expanded(
                child: leaves.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'Brak urlopów',
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadLeaves,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: leaves.length,
                          itemBuilder: (context, index) {
                            final leave = leaves[index];
                            return _buildLeaveCard(leave);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddLeaveScreen(
                employeeId: widget.employeeId,
              ),
            ),
          ).then((_) => _loadLeaves());
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRemainingLeaveCard(RemainingLeave remaining) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bilans urlopów',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(
                  'Wykorzystane',
                  '${remaining.usedHours.toStringAsFixed(0)}h',
                  Colors.orange,
                ),
                _buildStatColumn(
                  'Pozostałe',
                  '${remaining.remainingHours.toStringAsFixed(0)}h',
                  Colors.green,
                ),
                _buildStatColumn(
                  'Łącznie',
                  '${remaining.totalHours.toStringAsFixed(0)}h',
                  Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: remaining.usedPercentage / 100,
                minHeight: 12,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  remaining.usedPercentage > 80 ? Colors.red : Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Wykorzystano: ${remaining.usedPercentage.toStringAsFixed(1)}%',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildLeaveCard(Leave leave) {
    final dateFormat = DateFormat('dd.MM.yyyy');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Text(
            '${leave.hours.toInt()}h',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        title: Text(
          leave.employeeName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          dateFormat.format(leave.date),
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _editLeave(leave);
            } else if (value == 'delete') {
              _deleteLeave(leave);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edytuj'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Usuń', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editLeave(Leave leave) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddLeaveScreen(
          employeeId: leave.employeeId,
          existingLeave: leave,
        ),
      ),
    ).then((_) => _loadLeaves());
  }

  void _deleteLeave(Leave leave) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Usunąć urlop?'),
        content: Text(
          'Czy na pewno chcesz usunąć urlop dla ${leave.employeeName} z dnia ${DateFormat('dd.MM.yyyy').format(leave.date)}?',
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
              final provider = Provider.of<LeaveProvider>(context, listen: false);
              final success = await provider.removeLeave(leave.id);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Urlop usunięty' : provider.error ?? 'Błąd usuwania urlopu',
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
