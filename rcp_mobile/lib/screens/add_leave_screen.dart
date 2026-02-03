import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/leave_provider.dart';
import '../providers/employee_provider.dart';
import '../models/leave.dart';
import '../models/employee.dart';
import '../l10n/app_localizations.dart';

class AddLeaveScreen extends StatefulWidget {
  final String? employeeId;
  final Leave? existingLeave;

  const AddLeaveScreen({
    Key? key,
    this.employeeId,
    this.existingLeave,
  }) : super(key: key);

  @override
  State<AddLeaveScreen> createState() => _AddLeaveScreenState();
}

class _AddLeaveScreenState extends State<AddLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedEmployeeId;
  DateTime _selectedDate = DateTime.now();
  double _hours = 8.0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedEmployeeId = widget.employeeId ?? widget.existingLeave?.employeeId;
    
    if (widget.existingLeave != null) {
      _selectedDate = widget.existingLeave!.date;
      _hours = widget.existingLeave!.hours;
    }

    // Load employees if not filtering by specific employee
    if (widget.employeeId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingLeave != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edytuj urlop' : 'Dodaj urlop'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Employee selection (if not specified)
            if (widget.employeeId == null) _buildEmployeeSelector(),
            
            const SizedBox(height: 20),
            
            // Date picker
            _buildDateField(),
            
            const SizedBox(height: 20),
            
            // Hours input
            _buildHoursField(),
            
            const SizedBox(height: 32),
            
            // Submit button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isEditing ? 'Zapisz zmiany' : 'Dodaj urlop',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeSelector() {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return DropdownButtonFormField<String>(
          value: _selectedEmployeeId,
          decoration: const InputDecoration(
            labelText: 'Pracownik',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          items: provider.employees.map((Employee employee) {
            return DropdownMenuItem<String>(
              value: employee.id,
              child: Text('${employee.firstName} ${employee.lastName}'),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedEmployeeId = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Wybierz pracownika';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _pickDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Data urlopu',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(
          '${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.year}',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildHoursField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          initialValue: _hours.toString(),
          decoration: const InputDecoration(
            labelText: 'Liczba godzin',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.access_time),
            suffixText: 'h',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) {
            final parsed = double.tryParse(value);
            if (parsed != null) {
              setState(() {
                _hours = parsed;
              });
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Podaj liczbę godzin';
            }
            final hours = double.tryParse(value);
            if (hours == null) {
              return 'Nieprawidłowa wartość';
            }
            if (hours <= 0) {
              return 'Liczba godzin musi być większa od 0';
            }
            if (hours > 24) {
              return 'Liczba godzin nie może przekraczać 24';
            }
            return null;
          },
        ),
        const SizedBox(height: 8),
        Slider(
          value: _hours.clamp(0, 24),
          min: 0,
          max: 24,
          divisions: 48, // 0.5h steps
          label: '${_hours.toStringAsFixed(1)}h',
          onChanged: (value) {
            setState(() {
              _hours = value;
            });
          },
        ),
        Center(
          child: Text(
            '${_hours.toStringAsFixed(1)} godzin',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedEmployeeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wybierz pracownika'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final provider = Provider.of<LeaveProvider>(context, listen: false);
    bool success;

    if (widget.existingLeave != null) {
      // Update existing leave
      success = await provider.updateLeave(
        widget.existingLeave!.id,
        date: _selectedDate,
        hours: _hours,
      );
    } else {
      // Add new leave
      success = await provider.addLeave(
        employeeId: _selectedEmployeeId!,
        date: _selectedDate,
        hours: _hours,
      );
    }

    setState(() {
      _isSubmitting = false;
    });

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingLeave != null 
                  ? 'Urlop zaktualizowany' 
                  : 'Urlop dodany',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Wystąpił błąd'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
