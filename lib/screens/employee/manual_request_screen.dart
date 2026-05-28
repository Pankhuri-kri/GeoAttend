import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:geopunch/models/request_model.dart';
import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/services/attendance_service.dart';
import 'package:geopunch/utils/app_theme.dart';
import 'package:geopunch/widgets/gp_button.dart';
import 'package:geopunch/widgets/gp_text_field.dart';

class ManualRequestScreen extends StatefulWidget {
  final UserModel user;

  const ManualRequestScreen({
    super.key,
    required this.user,
  });

  @override
  State<ManualRequestScreen> createState() => _ManualRequestScreenState();
}

class _ManualRequestScreenState extends State<ManualRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _attendanceService = AttendanceService();

  RequestType _selectedType = RequestType.missingCheckIn;

  DateTime? _checkIn;
  DateTime? _checkOut;

  bool _isSubmitting = false;

  Future<void> _pickTime(bool isCheckIn) async {
    final now = DateTime.now();

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.hour, minute: now.minute),
    );

    if (time == null) return;

    final selected = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isCheckIn) {
        _checkIn = selected;
      } else {
        _checkOut = selected;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final request = ManualRequest(
        id: const Uuid().v4(),
        userId: widget.user.uid,
        userName: widget.user.name,
        userEmail: widget.user.email,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        type: _selectedType,
        reason: _reasonController.text.trim(),
        requestedCheckIn: _checkIn,
        requestedCheckOut: _checkOut,
        createdAt: DateTime.now(),
      );

      await _attendanceService.submitManualRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Request submitted"),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }

    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manual Attendance Request"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              DropdownButtonFormField<RequestType>(
                value: _selectedType,
                items: RequestType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
                decoration: const InputDecoration(
                  labelText: "Request Type",
                ),
              ),

              const SizedBox(height: 20),

              if (_selectedType == RequestType.missingCheckIn ||
                  _selectedType == RequestType.other)
                Column(
                  children: [
                    _TimePickerTile(
                      label: "Requested Check In",
                      time: _checkIn,
                      onTap: () => _pickTime(true),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),

              if (_selectedType == RequestType.missingCheckOut ||
                  _selectedType == RequestType.other)
                Column(
                  children: [
                    _TimePickerTile(
                      label: "Requested Check Out",
                      time: _checkOut,
                      onTap: () => _pickTime(false),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),

              const SizedBox(height: 20),

              GpTextField(
                controller: _reasonController,
                label: "Reason",
                hint: "Explain why correction is needed",
                validator: (v) =>
                v == null || v.isEmpty ? "Reason required" : null,
              ),

              const SizedBox(height: 30),

              GpButton(
                text: "Submit Request",
                onPressed: _submit,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  final String label;
  final DateTime? time;
  final VoidCallback onTap;

  const _TimePickerTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final display = time == null
        ? "Select time"
        : DateFormat('hh:mm a').format(time!);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_rounded),
            const SizedBox(width: 10),
            Expanded(child: Text(label)),
            Text(
              display,
              style: const TextStyle(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
