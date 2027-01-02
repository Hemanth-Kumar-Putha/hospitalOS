import 'package:flutter/material.dart';

import '../models/schedule_models.dart';
import '../services/schedule_service.dart';
import '../services/session_manager.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import '../widgets/universal_calendar_widget.dart';

class DoctorSchedulePage extends StatefulWidget {
  final int? doctorId;
  final String? doctorName;

  const DoctorSchedulePage({
    super.key,
    this.doctorId,
    this.doctorName,
  });

  @override
  State<DoctorSchedulePage> createState() => _DoctorSchedulePageState();
}

class _DoctorSchedulePageState extends State<DoctorSchedulePage> {
  late int _doctorId;
  DateTime _focusedMonthUtc = _todayUtc();
  DateTime _selectedDateUtc = _todayUtc();

  List<ScheduleBlock> _monthBlocks = [];
  List<CalendarAppointment> _monthAppointments = [];
  bool _loading = true;
  String? _error;

  static DateTime _todayUtc() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _doctorId = widget.doctorId ?? SessionManager.userId ?? 0;
    _focusedMonthUtc = DateTime.utc(_selectedDateUtc.year, _selectedDateUtc.month, 1);
    _loadMonthSchedule();
  }

  Future<void> _loadMonthSchedule() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final start = DateTime.utc(_focusedMonthUtc.year, _focusedMonthUtc.month, 1);
      final end = DateTime.utc(_focusedMonthUtc.year, _focusedMonthUtc.month + 1, 1);
      final result = await ScheduleService.getDoctorSchedule(
        doctorId: _doctorId,
        startUtc: start,
        endUtc: end,
      );
      if (mounted) {
        setState(() {
          _monthBlocks = result.blocks;
          _monthAppointments = result.appointments;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  List<ScheduleBlock> get _dayBlocks {
    final key = ScheduleService.formatUtcDate(_selectedDateUtc);
    return _monthBlocks
        .where((b) => ScheduleService.formatUtcDate(b.startUtc) == key)
        .toList();
  }

  List<CalendarAppointment> get _dayAppointments {
    final key = ScheduleService.formatUtcDate(_selectedDateUtc);
    return _monthAppointments
        .where((a) => ScheduleService.formatUtcDate(a.startUtc) == key)
        .toList();
  }

  Set<String> get _activeDates {
    final dates = <String>{};
    for (final b in _monthBlocks) {
      dates.add(ScheduleService.formatUtcDate(b.startUtc));
    }
    for (final a in _monthAppointments) {
      dates.add(ScheduleService.formatUtcDate(a.startUtc));
    }
    return dates;
  }

  Future<void> _openBlockDialog({
    ScheduleBlock? existing,
    ScheduleBlock? duplicateFrom,
    int? initialHour,
  }) async {
    final seed = existing ?? duplicateFrom;
    final titleCtrl = TextEditingController(text: seed?.title ?? 'Consultation Hours');
    final notesCtrl = TextEditingController(text: seed?.notes ?? '');
    String blockType = seed?.blockType ?? 'available';
    int slotMinutes = seed?.slotMinutes ?? 15;

    TimeOfDay startTime = seed != null
        ? TimeOfDay(hour: seed.startUtc.hour, minute: seed.startUtc.minute)
        : TimeOfDay(hour: initialHour ?? 9, minute: 0);
    TimeOfDay endTime = seed != null
        ? TimeOfDay(hour: seed.endUtc.hour, minute: seed.endUtc.minute)
        : TimeOfDay(hour: ((initialHour ?? 9) + 1).clamp(1, 23), minute: 0);

    final customSlotCtrl = TextEditingController(text: slotMinutes.toString());

    String repeatMode = duplicateFrom != null ? 'daily' : 'single';
    DateTime repeatEndDateUtc = _selectedDateUtc.add(const Duration(days: 29));
    final Set<int> customWeekdays = {0, 1, 2, 3, 4}; // 0=Mon..6=Sun
    const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(
                existing != null
                    ? 'Edit Schedule Block (UTC)'
                    : duplicateFrom != null
                        ? 'Duplicate Time Block Across Days (UTC)'
                        : 'Add Schedule Block (UTC)',
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 440,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          hintText: 'e.g., Morning OPD, Surgery, Lunch Break',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: blockType,
                        decoration: const InputDecoration(labelText: 'Block Type'),
                        items: const [
                          DropdownMenuItem(value: 'available', child: Text('Available for Patients (Public)')),
                          DropdownMenuItem(value: 'busy', child: Text('Busy / Unavailable')),
                          DropdownMenuItem(value: 'break', child: Text('Break')),
                          DropdownMenuItem(value: 'surgery', child: Text('Surgery / Procedure')),
                          DropdownMenuItem(value: 'rounds', child: Text('Ward Rounds')),
                        ],
                        onChanged: (v) {
                          if (v != null) setDialogState(() => blockType = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.schedule),
                              label: Text(
                                'Start: ${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')} UTC',
                              ),
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: startTime,
                                  builder: (c, child) => MediaQuery(
                                    data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
                                    child: child!,
                                  ),
                                );
                                if (picked != null) {
                                  setDialogState(() => startTime = picked);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.schedule),
                              label: Text(
                                'End: ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')} UTC',
                              ),
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: endTime,
                                  builder: (c, child) => MediaQuery(
                                    data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
                                    child: child!,
                                  ),
                                );
                                if (picked != null) {
                                  setDialogState(() => endTime = picked);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: customSlotCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Slot Granularity (minutes)',
                          helperText: 'Supports minute-level (5, 10, 15, 20, 30) or hourly (60)',
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v);
                          if (parsed != null && parsed > 0) {
                            slotMinutes = parsed;
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [5, 10, 15, 30, 60].map((m) {
                          return ActionChip(
                            label: Text('${m}m'),
                            onPressed: () {
                              setDialogState(() {
                                slotMinutes = m;
                                customSlotCtrl.text = '$m';
                              });
                            },
                          );
                        }).toList(),
                      ),
                      if (existing == null) ...[
                        const Divider(height: 24),
                        DropdownButtonFormField<String>(
                          value: repeatMode,
                          decoration: const InputDecoration(
                            labelText: 'Repeat / Duplicate Pattern',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'single', child: Text('Single Day Only')),
                            DropdownMenuItem(value: 'daily', child: Text('Every Day')),
                            DropdownMenuItem(value: 'weekdays', child: Text('Weekdays Only (Mon–Fri, Except Weekends)')),
                            DropdownMenuItem(value: 'except_sunday', child: Text('Every Day Except Sundays (Mon–Sat)')),
                            DropdownMenuItem(value: 'alternate', child: Text('Every Alternate Day')),
                            DropdownMenuItem(value: 'custom', child: Text('Custom Days Combination')),
                          ],
                          onChanged: (v) {
                            if (v != null) setDialogState(() => repeatMode = v);
                          },
                        ),
                        if (repeatMode == 'custom') ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: List.generate(7, (idx) {
                              final selected = customWeekdays.contains(idx);
                              return FilterChip(
                                label: Text(weekdayLabels[idx]),
                                selected: selected,
                                onSelected: (val) {
                                  setDialogState(() {
                                    if (val) {
                                      customWeekdays.add(idx);
                                    } else {
                                      customWeekdays.remove(idx);
                                    }
                                  });
                                },
                              );
                            }),
                          ),
                        ],
                        if (repeatMode != 'single') ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'From ${ScheduleService.formatUtcDate(_selectedDateUtc)} to ${ScheduleService.formatUtcDate(repeatEndDateUtc)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: ctx,
                                    initialDate: repeatEndDateUtc,
                                    firstDate: _selectedDateUtc,
                                    lastDate: _selectedDateUtc.add(const Duration(days: 365)),
                                  );
                                  if (picked != null) {
                                    setDialogState(() {
                                      repeatEndDateUtc = DateTime.utc(
                                        picked.year,
                                        picked.month,
                                        picked.day,
                                      );
                                    });
                                  }
                                },
                                child: const Text('End Date'),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 6,
                            children: [7, 14, 30, 60, 90].map((days) {
                              return ActionChip(
                                label: Text('$days days'),
                                onPressed: () {
                                  setDialogState(() {
                                    repeatEndDateUtc = _selectedDateUtc
                                        .add(Duration(days: days - 1));
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Notes (shown on public profile for consultation blocks)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final startDt = DateTime.utc(
                      _selectedDateUtc.year,
                      _selectedDateUtc.month,
                      _selectedDateUtc.day,
                      startTime.hour,
                      startTime.minute,
                    );
                    final endDt = DateTime.utc(
                      _selectedDateUtc.year,
                      _selectedDateUtc.month,
                      _selectedDateUtc.day,
                      endTime.hour,
                      endTime.minute,
                    );
                    if (!endDt.isAfter(startDt)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('End time must be after start time.')),
                      );
                      return;
                    }
                    try {
                      if (existing != null) {
                        await ScheduleService.updateScheduleBlock(
                          blockId: existing.id,
                          title: titleCtrl.text,
                          blockType: blockType,
                          startUtc: startDt,
                          endUtc: endDt,
                          slotMinutes: slotMinutes,
                          notes: notesCtrl.text,
                        );
                      } else if (repeatMode == 'single') {
                        await ScheduleService.createScheduleBlock(
                          doctorId: _doctorId,
                          title: titleCtrl.text,
                          blockType: blockType,
                          startUtc: startDt,
                          endUtc: endDt,
                          slotMinutes: slotMinutes,
                          notes: notesCtrl.text,
                        );
                      } else {
                        final startHhmm =
                            '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
                        final endHhmm =
                            '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
                        final count = await ScheduleService.createBulkScheduleBlocks(
                          doctorId: _doctorId,
                          title: titleCtrl.text,
                          blockType: blockType,
                          startDateUtc: _selectedDateUtc,
                          endDateUtc: repeatEndDateUtc,
                          startHhmm: startHhmm,
                          endHhmm: endHhmm,
                          slotMinutes: slotMinutes,
                          repeatMode: repeatMode,
                          weekdays: customWeekdays.toList(),
                          notes: notesCtrl.text,
                        );
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Created $count schedule blocks.')),
                          );
                        }
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      _loadMonthSchedule();
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  },
                  child: Text(existing == null ? 'Save Block' : 'Update Block'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteBlock(ScheduleBlock block) async {
    try {
      await ScheduleService.deleteScheduleBlock(block.id);
      _loadMonthSchedule();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  Future<void> _updateAppointmentStatus(int id, String status) async {
    try {
      await ScheduleService.updateAppointmentStatus(appointmentId: id, status: status);
      _loadMonthSchedule();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayBlocks = _dayBlocks;
    final dayAppts = _dayAppointments;
    final dateStr = ScheduleService.formatUtcDate(_selectedDateUtc);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.doctorName != null
              ? '${UserService.formatDoctorName(widget.doctorName!)} — Schedule (UTC)'
              : 'My Schedule & Universal Calendar',
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadMonthSchedule,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBlockDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Time Block'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const UniversalTimeClockBar(),
            const SizedBox(height: 12),
            if (_error != null)
              Card(
                color: AppColors.danger.withValues(alpha: 0.2),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  final calendarPane = UniversalMonthCalendar(
                    focusedMonthUtc: _focusedMonthUtc,
                    selectedDateUtc: _selectedDateUtc,
                    activeDates: _activeDates,
                    onMonthChanged: (m) {
                      _focusedMonthUtc = m;
                      _loadMonthSchedule();
                    },
                    onDateSelected: (d) {
                      setState(() => _selectedDateUtc = d);
                    },
                  );

                  final timelinePane = _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildDayTimeline(dateStr, dayBlocks, dayAppts);

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 360, child: calendarPane),
                        const SizedBox(width: 16),
                        Expanded(child: timelinePane),
                      ],
                    );
                  }
                  return ListView(
                    children: [
                      calendarPane,
                      const SizedBox(height: 12),
                      SizedBox(height: 500, child: timelinePane),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayTimeline(
    String dateStr,
    List<ScheduleBlock> blocks,
    List<CalendarAppointment> appts,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Universal Schedule for $dateStr (UTC)',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openBlockDialog(),
                  icon: const Icon(Icons.add_alarm, size: 18),
                  label: const Text('New Block'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: (blocks.isEmpty && appts.isEmpty)
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.event_available, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 10),
                          const Text('No schedule blocks or appointments on this UTC date.'),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => _openBlockDialog(initialHour: 9),
                            icon: const Icon(Icons.add),
                            label: const Text('Create Hourly or Minute-Level Block'),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      children: [
                        if (blocks.isNotEmpty) ...[
                          const Text(
                            'MY TIME BLOCKS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...blocks.map((b) {
                            final color = blockTypeColor(b.blockType);
                            return Card(
                              color: color.withValues(alpha: 0.14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: color.withValues(alpha: 0.6)),
                              ),
                              child: ListTile(
                                leading: Icon(Icons.access_time, color: color),
                                title: Text(
                                  '${ScheduleService.formatUtcHm(b.startUtc)} - ${ScheduleService.formatUtcHm(b.endUtc)} UTC  •  ${b.title}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  'Type: ${b.blockType.toUpperCase()}  |  Slot size: ${b.slotMinutes} min'
                                  '${b.notes.isNotEmpty ? '\n${b.notes}' : ''}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Duplicate to multiple days',
                                      icon: const Icon(Icons.copy_outlined),
                                      onPressed: () => _openBlockDialog(duplicateFrom: b),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit block',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _openBlockDialog(existing: b),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete block',
                                      icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                                      onPressed: () => _deleteBlock(b),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                        ],
                        if (appts.isNotEmpty) ...[
                          const Text(
                            'BOOKED APPOINTMENTS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...appts.map((a) {
                            return Card(
                              color: const Color(0xFF4EA8DE).withValues(alpha: 0.14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: Color(0xFF4EA8DE)),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  a.isWalkIn ? Icons.directions_walk : Icons.person,
                                  color: const Color(0xFF4EA8DE),
                                ),
                                title: Text(
                                  '${ScheduleService.formatUtcHm(a.startUtc)} - ${ScheduleService.formatUtcHm(a.endUtc)} UTC (${a.durationMinutes}m)  •  ${a.patientName}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  'Status: ${a.status}${a.isWalkIn ? '  •  Walk-In / Guest' : ''}'
                                  '${a.patientPhone.isNotEmpty ? '  •  ${a.patientPhone}' : ''}'
                                  '${a.notes.isNotEmpty ? '\nNotes: ${a.notes}' : ''}',
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (s) => _updateAppointmentStatus(a.id, s),
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'Scheduled', child: Text('Scheduled')),
                                    PopupMenuItem(value: 'Checked-In', child: Text('Checked-In')),
                                    PopupMenuItem(value: 'Completed', child: Text('Completed')),
                                    PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
