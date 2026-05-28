import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geopunch/models/attendance_model.dart';
import 'package:geopunch/services/attendance_service.dart';
import 'package:geopunch/utils/app_theme.dart';

class ReportsScreen extends StatelessWidget {
  final String employerId;

  const ReportsScreen({super.key, required this.employerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Reports')),
      body: StreamBuilder<List<AttendanceRecord>>(
        stream: AttendanceService().getAllAttendance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final all = snapshot.data!;
          if (all.isEmpty) {
            return const Center(child: Text('No attendance records'));
          }

          // Group records by userId
          final Map<String, List<AttendanceRecord>> byUser = {};
          for (final r in all) {
            byUser.putIfAbsent(r.userId, () => []).add(r);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: byUser.entries.map((entry) {
              final records = entry.value;
              final name = records.first.userName;
              final totalMins = records.fold(
                  0, (s, r) => s + r.totalWorkedMinutes);
              final h = totalMins ~/ 60;
              final m = totalMins % 60;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(name,
                      style:
                          const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${records.length} day(s) recorded'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${h}h ${m}m',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryBlue,
                              fontSize: 15)),
                      const Text('total',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11)),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _EmployeeDetailReport(
                        name: name,
                        records: records,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// ─── Employee Detail Report ───────────────────────────────────────────────────
class _EmployeeDetailReport extends StatelessWidget {
  final String name;
  final List<AttendanceRecord> records;

  const _EmployeeDetailReport(
      {required this.name, required this.records});

  @override
  Widget build(BuildContext context) {
    // Sort by date descending
    final sorted = [...records]
      ..sort((a, b) => b.date.compareTo(a.date));

    final totalMins =
        sorted.fold(0, (s, r) => s + r.totalWorkedMinutes);
    final h = totalMins ~/ 60;
    final m = totalMins % 60;

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Column(
        children: [
          // ── Total summary ──────────────────────────
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, Color(0xFF1565C0)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(name,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text('${h}h ${m}m',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
                Text('${sorted.length} day(s)',
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),

          // ── Per-day list ──────────────────────────
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final record = sorted[i];
                return _DayCard(record: record);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Day Card with expandable sessions ───────────────────────────────────────
class _DayCard extends StatefulWidget {
  final AttendanceRecord record;
  const _DayCard({required this.record});

  @override
  State<_DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<_DayCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    DateTime? parsedDate;
    try {
      parsedDate = DateTime.parse(record.date);
    } catch (_) {}

    final dateStr = parsedDate != null
        ? DateFormat('EEE, dd MMM yyyy').format(parsedDate)
        : record.date;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          // Header row
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      parsedDate != null
                          ? DateFormat('dd\nMMM').format(parsedDate)
                          : '?',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateStr,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          '${record.sessions.length} session(s)',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    record.totalWorkedFormatted,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppTheme.textSecondary,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          // Sessions
          if (_expanded && record.sessions.isNotEmpty) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Column(
                children:
                    record.sessions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final s = entry.value;
                  final dur = s.durationMinutes;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text('S${i + 1}',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary)),
                        const SizedBox(width: 10),
                        Text(
                          DateFormat('hh:mm a').format(s.checkIn),
                          style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600),
                        ),
                        const Text('  →  ',
                            style: TextStyle(
                                color: AppTheme.textSecondary)),
                        Text(
                          s.checkOut != null
                              ? DateFormat('hh:mm a').format(s.checkOut!)
                              : 'Active',
                          style: TextStyle(
                            color: s.checkOut != null
                                ? Colors.red
                                : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        if (s.checkOut != null)
                          Text('${dur ~/ 60}h ${dur % 60}m',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
