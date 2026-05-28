import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geopunch/models/attendance_model.dart';
import 'package:geopunch/services/attendance_service.dart';
import 'package:geopunch/utils/app_theme.dart';

class AttendanceHistoryScreen extends StatelessWidget {
  final String userId;

  const AttendanceHistoryScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: AttendanceService().getUserAttendanceHistory(userId),
      builder: (context, snapshot) {

        // Show spinner only on the very first load (no data yet)
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Show error if something went wrong
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Error loading history:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final records = snapshot.data ?? [];

        if (records.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 56, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                const Text('No attendance records yet',
                    style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                const Text(
                  'Records appear after your first check-in',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          );
        }

        // Grand total
        final grandTotal =
            records.fold(0, (s, r) => s + r.totalWorkedMinutes);
        final gtH = grandTotal ~/ 60;
        final gtM = grandTotal % 60;

        return Column(
          children: [
            // ── Grand Total Banner ─────────────────────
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
                  const Text('Total Worked',
                      style:
                          TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('${gtH}h ${gtM}m',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800)),
                  Text('across ${records.length} day(s)',
                      style: const TextStyle(
                          color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),

            // ── Day List ──────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: records.length,
                itemBuilder: (ctx, i) =>
                    _DayTile(record: records[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Expandable day tile ──────────────────────────────────────────────────────
class _DayTile extends StatefulWidget {
  final AttendanceRecord record;
  const _DayTile({required this.record});

  @override
  State<_DayTile> createState() => _DayTileState();
}

class _DayTileState extends State<_DayTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.record;

    DateTime? parsed;
    try {
      parsed = DateTime.parse(r.date);
    } catch (_) {}

    final dateStr = parsed != null
        ? DateFormat('EEE, dd MMM yyyy').format(parsed)
        : r.date;
    final isToday =
        parsed != null && _sameDay(parsed, DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: isToday
            ? Border.all(color: AppTheme.primaryBlue, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Day number box
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        parsed != null
                            ? parsed.day.toString()
                            : '?',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryBlue,
                            fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(dateStr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue,
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: const Text('Today',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight:
                                            FontWeight.w600)),
                              ),
                            ]
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${r.sessions.length} session(s)',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    r.totalWorkedFormatted,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                        fontSize: 15),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Sessions detail (expanded)
          if (_expanded && r.sessions.isNotEmpty) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                children: r.sessions.asMap().entries.map((e) {
                  final i = e.key;
                  final s = e.value;
                  final dur = s.durationMinutes;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        // Session number circle
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue
                                .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryBlue)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Check-in time
                        Text(
                          DateFormat('hh:mm a')
                              .format(s.checkIn),
                          style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6),
                          child: Text('→',
                              style: TextStyle(
                                  color:
                                      AppTheme.textSecondary)),
                        ),
                        // Check-out time
                        Text(
                          s.checkOut != null
                              ? DateFormat('hh:mm a')
                                  .format(s.checkOut!)
                              : 'Active',
                          style: TextStyle(
                              color: s.checkOut != null
                                  ? Colors.red
                                  : Colors.orange,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                        const Spacer(),
                        // Duration
                        s.checkOut != null
                            ? Text(
                                '${dur ~/ 60}h ${dur % 60}m',
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12),
                              )
                            : const Text('Ongoing',
                                style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                    fontStyle:
                                        FontStyle.italic)),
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

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
