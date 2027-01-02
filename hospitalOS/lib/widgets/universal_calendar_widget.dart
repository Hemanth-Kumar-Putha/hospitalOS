import 'dart:async';
import 'package:flutter/material.dart';

import '../services/schedule_service.dart';
import '../themes/app_theme.dart';

class UniversalTimeClockBar extends StatefulWidget {
  const UniversalTimeClockBar({super.key});

  @override
  State<UniversalTimeClockBar> createState() => _UniversalTimeClockBarState();
}

class _UniversalTimeClockBarState extends State<UniversalTimeClockBar> {
  DateTime _utcNow = DateTime.now().toUtc();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncClock();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _syncClock());
  }

  Future<void> _syncClock() async {
    try {
      final serverUtc = await ScheduleService.getUniversalTime();
      if (mounted) {
        setState(() => _utcNow = serverUtc);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _utcNow = DateTime.now().toUtc());
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: [
          const Icon(Icons.public, size: 20, color: Color(0xFF4EA8DE)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Universal Time (UTC): ${ScheduleService.formatUtcDateTime(_utcNow)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const Text(
            'All calendars synced to UTC',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class UniversalMonthCalendar extends StatelessWidget {
  final DateTime focusedMonthUtc;
  final DateTime selectedDateUtc;
  final Set<String> activeDates;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;

  const UniversalMonthCalendar({
    super.key,
    required this.focusedMonthUtc,
    required this.selectedDateUtc,
    required this.activeDates,
    required this.onMonthChanged,
    required this.onDateSelected,
  });

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime.utc(focusedMonthUtc.year, focusedMonthUtc.month, 1);
    final daysInMonth =
        DateTime.utc(focusedMonthUtc.year, focusedMonthUtc.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1; // Mon = 1 -> 0
    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final todayKey = ScheduleService.formatUtcDate(DateTime.now().toUtc());
    final selectedKey = ScheduleService.formatUtcDate(selectedDateUtc);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous Month',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => onMonthChanged(
                    DateTime.utc(focusedMonthUtc.year, focusedMonthUtc.month - 1, 1),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '${_monthNames[focusedMonthUtc.month - 1]} ${focusedMonthUtc.year} (UTC)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        final now = DateTime.now().toUtc();
                        final today = DateTime.utc(now.year, now.month, now.day);
                        onMonthChanged(DateTime.utc(today.year, today.month, 1));
                        onDateSelected(today);
                      },
                      child: const Text('Today'),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: 'Next Month',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => onMonthChanged(
                    DateTime.utc(focusedMonthUtc.year, focusedMonthUtc.month + 1, 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: _weekDays
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            ...List.generate(rows, (r) {
              return Row(
                children: List.generate(7, (c) {
                  final idx = r * 7 + c;
                  final dayNum = idx - leadingEmpty + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 40));
                  }
                  final cellDate = DateTime.utc(
                    focusedMonthUtc.year,
                    focusedMonthUtc.month,
                    dayNum,
                  );
                  final key = ScheduleService.formatUtcDate(cellDate);
                  final isSelected = key == selectedKey;
                  final isToday = key == todayKey;
                  final hasActivity = activeDates.contains(key);

                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onDateSelected(cellDate),
                      child: Container(
                        height: 40,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF4EA8DE).withValues(alpha: 0.3)
                              : null,
                          borderRadius: BorderRadius.circular(8),
                          border: isSelected
                              ? Border.all(color: const Color(0xFF4EA8DE), width: 1.5)
                              : isToday
                                  ? Border.all(color: AppColors.warning)
                                  : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (hasActivity)
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            }),
          ],
        ),
      ),
    );
  }
}

Color blockTypeColor(String blockType) {
  switch (blockType.toLowerCase()) {
    case 'available':
      return AppColors.success;
    case 'break':
      return AppColors.warning;
    case 'surgery':
      return const Color(0xFF9B59B6);
    case 'rounds':
      return const Color(0xFF4EA8DE);
    case 'busy':
    default:
      return AppColors.danger;
  }
}
