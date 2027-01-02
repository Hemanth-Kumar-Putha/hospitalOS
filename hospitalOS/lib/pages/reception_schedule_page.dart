import 'package:flutter/material.dart';

import '../models/schedule_models.dart';
import '../services/schedule_service.dart';
import '../services/session_manager.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import '../widgets/universal_calendar_widget.dart';

class ReceptionSchedulePage extends StatefulWidget {
  const ReceptionSchedulePage({super.key});

  @override
  State<ReceptionSchedulePage> createState() => _ReceptionSchedulePageState();
}

class _ReceptionSchedulePageState extends State<ReceptionSchedulePage> {
  DateTime _focusedMonthUtc = _todayUtc();
  DateTime _selectedDateUtc = _todayUtc();
  TimeOfDay? _checkTimeUtc;
  String _searchQuery = '';

  List<DoctorScheduleSummary> _doctors = [];
  bool _loading = true;
  String? _error;

  static DateTime _todayUtc() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _focusedMonthUtc = DateTime.utc(_selectedDateUtc.year, _selectedDateUtc.month, 1);
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final doctors = await ScheduleService.getReceptionAvailability(
        dateUtc: _selectedDateUtc,
      );
      if (mounted) {
        setState(() {
          _doctors = doctors;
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

  ({String label, Color color}) _statusAtTime(DoctorScheduleSummary doc) {
    if (_checkTimeUtc == null) {
      final hasAvail = doc.blocks.any((b) => b.blockType == 'available');
      if (hasAvail) {
        return (label: 'Has Available Slots', color: AppColors.success);
      }
      if (doc.blocks.isEmpty && doc.appointments.isEmpty) {
        return (label: 'No Schedule Set', color: AppColors.textSecondary);
      }
      return (label: 'Scheduled / Busy', color: AppColors.warning);
    }

    final target = DateTime.utc(
      _selectedDateUtc.year,
      _selectedDateUtc.month,
      _selectedDateUtc.day,
      _checkTimeUtc!.hour,
      _checkTimeUtc!.minute,
    );

    for (final a in doc.appointments) {
      if (!target.isBefore(a.startUtc) && target.isBefore(a.endUtc)) {
        return (label: 'Booked (${a.patientName})', color: const Color(0xFF4EA8DE));
      }
    }

    for (final b in doc.blocks) {
      if (!target.isBefore(b.startUtc) && target.isBefore(b.endUtc)) {
        if (b.blockType == 'available') {
          return (label: 'Available', color: AppColors.success);
        }
        return (
          label: '${b.blockType.toUpperCase()} (${b.title})',
          color: blockTypeColor(b.blockType),
        );
      }
    }

    return (label: 'Not Scheduled', color: AppColors.textSecondary);
  }

  List<DateTime> _generateSlots(ScheduleBlock block, List<CalendarAppointment> appts) {
    if (block.blockType != 'available') return [];
    final step = Duration(minutes: block.slotMinutes.clamp(1, 480));
    final slots = <DateTime>[];
    var cursor = block.startUtc;
    while (cursor.add(step).compareTo(block.endUtc) <= 0 && slots.length < 48) {
      final slotEnd = cursor.add(step);
      final isTaken = appts.any(
        (a) => a.startUtc.isBefore(slotEnd) && a.endUtc.isAfter(cursor),
      );
      if (!isTaken) {
        slots.add(cursor);
      }
      cursor = slotEnd;
    }
    return slots;
  }

  Future<void> _openWalkInBookingDialog(
    DoctorScheduleSummary doctor, {
    DateTime? prefilledStartUtc,
    int prefilledDuration = 30,
  }) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    int durationMinutes = prefilledDuration;
    final durationCtrl = TextEditingController(text: '$durationMinutes');

    TimeOfDay startTime = prefilledStartUtc != null
        ? TimeOfDay(hour: prefilledStartUtc.hour, minute: prefilledStartUtc.minute)
        : (_checkTimeUtc ?? const TimeOfDay(hour: 9, minute: 0));

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Book Walk-In / Guest — ${UserService.formatDoctorName(doctor.fullName)}'),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date: ${ScheduleService.formatUtcDate(_selectedDateUtc)} (Universal Time UTC)\nNo patient login or sign-in required.',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Patient Full Name *',
                          hintText: 'Walk-in patient name',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: phoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number (optional)',
                          hintText: '+1 555 0100',
                        ),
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
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 130,
                            child: TextField(
                              controller: durationCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Minutes',
                              ),
                              onChanged: (v) {
                                final parsed = int.tryParse(v);
                                if (parsed != null && parsed > 0) {
                                  durationMinutes = parsed;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [10, 15, 20, 30, 45, 60].map((m) {
                          return ActionChip(
                            label: Text('${m}m'),
                            onPressed: () {
                              setDialogState(() {
                                durationMinutes = m;
                                durationCtrl.text = '$m';
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Reason / Notes (optional)',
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
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Confirm Walk-In Booking'),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter the patient name.')),
                      );
                      return;
                    }
                    final startDt = DateTime.utc(
                      _selectedDateUtc.year,
                      _selectedDateUtc.month,
                      _selectedDateUtc.day,
                      startTime.hour,
                      startTime.minute,
                    );
                    try {
                      await ScheduleService.bookAppointment(
                        doctorId: doctor.doctorId,
                        startUtc: startDt,
                        durationMinutes: durationMinutes,
                        patientName: nameCtrl.text.trim(),
                        patientPhone: phoneCtrl.text.trim(),
                        isWalkIn: true,
                        notes: notesCtrl.text.trim(),
                        bookedBy: SessionManager.username ?? 'Reception',
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Booked ${nameCtrl.text.trim()} with Dr. ${doctor.fullName} at ${ScheduleService.formatUtcHm(startDt)} UTC',
                            ),
                          ),
                        );
                      }
                      _loadAvailability();
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Booking failed: $e')),
                        );
                      }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _updateStatus(int id, String status) async {
    try {
      await ScheduleService.updateAppointmentStatus(appointmentId: id, status: status);
      _loadAvailability();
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
    final filteredDoctors = _doctors.where((d) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return d.fullName.toLowerCase().contains(q) ||
          d.department.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reception — Doctor Availability & Walk-In Booking'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadAvailability,
          ),
        ],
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
                  final isWide = constraints.maxWidth >= 950;
                  final leftPane = Column(
                    children: [
                      UniversalMonthCalendar(
                        focusedMonthUtc: _focusedMonthUtc,
                        selectedDateUtc: _selectedDateUtc,
                        activeDates: const {},
                        onMonthChanged: (m) => setState(() => _focusedMonthUtc = m),
                        onDateSelected: (d) {
                          setState(() => _selectedDateUtc = d);
                          _loadAvailability();
                        },
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Check Availability at Exact UTC Time',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.access_time),
                                      label: Text(
                                        _checkTimeUtc == null
                                            ? 'Pick UTC Time'
                                            : '${_checkTimeUtc!.hour.toString().padLeft(2, '0')}:${_checkTimeUtc!.minute.toString().padLeft(2, '0')} UTC',
                                      ),
                                      onPressed: () async {
                                        final picked = await showTimePicker(
                                          context: context,
                                          initialTime: _checkTimeUtc ?? TimeOfDay.now(),
                                          builder: (c, child) => MediaQuery(
                                            data: MediaQuery.of(c)
                                                .copyWith(alwaysUse24HourFormat: true),
                                            child: child!,
                                          ),
                                        );
                                        if (picked != null) {
                                          setState(() => _checkTimeUtc = picked);
                                        }
                                      },
                                    ),
                                  ),
                                  if (_checkTimeUtc != null)
                                    IconButton(
                                      tooltip: 'Clear time filter',
                                      icon: const Icon(Icons.clear),
                                      onPressed: () => setState(() => _checkTimeUtc = null),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.search),
                                  hintText: 'Search doctor, department...',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onChanged: (v) => setState(() => _searchQuery = v),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );

                  final rightPane = _loading
                      ? const Center(child: CircularProgressIndicator())
                      : filteredDoctors.isEmpty
                          ? const Center(child: Text('No doctors found.'))
                          : ListView.builder(
                              itemCount: filteredDoctors.length,
                              itemBuilder: (_, i) => _buildDoctorCard(filteredDoctors[i]),
                            );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 360, child: SingleChildScrollView(child: leftPane)),
                        const SizedBox(width: 16),
                        Expanded(child: rightPane),
                      ],
                    );
                  }
                  return ListView(
                    children: [
                      leftPane,
                      const SizedBox(height: 12),
                      SizedBox(height: 520, child: rightPane),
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

  Widget _buildDoctorCard(DoctorScheduleSummary doc) {
    final status = _statusAtTime(doc);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Text(
                    doc.fullName.isNotEmpty ? doc.fullName[0].toUpperCase() : 'D',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UserService.formatDoctorName(doc.fullName),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        [doc.specialization, doc.department, doc.designation]
                            .where((e) => e.isNotEmpty)
                            .join(' • '),
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: status.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: status.color),
                  ),
                  child: Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: status.color,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => _openWalkInBookingDialog(doc),
                  icon: const Icon(Icons.directions_walk, size: 18),
                  label: const Text('Book Walk-In'),
                ),
              ],
            ),
            const Divider(height: 20),
            if (doc.blocks.isEmpty && doc.appointments.isEmpty)
              const Text(
                'No schedule blocks or appointments on this UTC date. You can still book a custom walk-in time.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            if (doc.blocks.isNotEmpty) ...[
              const Text(
                'Schedule Blocks (UTC):',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              ...doc.blocks.map((b) {
                final color = blockTypeColor(b.blockType);
                final openSlots = _generateSlots(b, doc.appointments);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${ScheduleService.formatUtcHm(b.startUtc)} - ${ScheduleService.formatUtcHm(b.endUtc)} UTC  •  ${b.title} (${b.blockType.toUpperCase()}, ${b.slotMinutes}m slots)',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      if (openSlots.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: openSlots.map((slot) {
                            return ActionChip(
                              backgroundColor: AppColors.success.withValues(alpha: 0.2),
                              label: Text(
                                '${ScheduleService.formatUtcHm(slot)} UTC',
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () => _openWalkInBookingDialog(
                                doc,
                                prefilledStartUtc: slot,
                                prefilledDuration: b.slotMinutes,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
            if (doc.appointments.isNotEmpty) ...[
              const SizedBox(height: 6),
              const Text(
                'Booked Appointments (UTC):',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              ...doc.appointments.map((a) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    a.isWalkIn ? Icons.directions_walk : Icons.person,
                    color: const Color(0xFF4EA8DE),
                    size: 20,
                  ),
                  title: Text(
                    '${ScheduleService.formatUtcHm(a.startUtc)} - ${ScheduleService.formatUtcHm(a.endUtc)} UTC  •  ${a.patientName}${a.isWalkIn ? ' (Walk-In)' : ''}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Status: ${a.status}${a.patientPhone.isNotEmpty ? ' • ${a.patientPhone}' : ''}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (s) => _updateStatus(a.id, s),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'Scheduled', child: Text('Scheduled')),
                      PopupMenuItem(value: 'Checked-In', child: Text('Checked-In')),
                      PopupMenuItem(value: 'Completed', child: Text('Completed')),
                      PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
