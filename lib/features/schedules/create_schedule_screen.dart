import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/schedule.dart';
import '../../shared/providers.dart';
import '../../core/services/scheduler_service.dart';

const _uuid = Uuid();

const _kDayNamesAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const _kDayNamesEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class CreateScheduleScreen extends ConsumerStatefulWidget {
  final Schedule? existing;
  const CreateScheduleScreen({super.key, this.existing});

  @override
  ConsumerState<CreateScheduleScreen> createState() =>
      _CreateScheduleScreenState();
}

class _CreateScheduleScreenState extends ConsumerState<CreateScheduleScreen> {
  final _nameCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _icon = '⏰';
  int _scheduleType = 0; // 0=device, 1=scene, 2=room
  int _action = 1;       // 0=on, 1=off
  String? _targetId;
  String? _targetName;
  int _repeat = 1;       // 0=once, 1=daily, 2=weekly, 3=countdown
  int? _timeMinutes;     // time of day as minutes from midnight
  List<int> _weekdays = [];
  int _countdownMinutes = 30;
  int _sunTrigger = 0;   // 0=none, 1=sunrise, 2=sunset
  int _sunOffset = 0;    // offset in minutes
  DateTime _oneTimeDate = DateTime.now().add(const Duration(hours: 1));
  bool _isEnabled = true;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    if (s != null) {
      _nameCtrl.text = s.name;
      _icon = s.icon;
      _scheduleType = s.scheduleType;
      _action = s.action;
      _targetId = s.targetId;
      _targetName = s.targetName;
      _repeat = s.repeat;
      _timeMinutes = s.timeMinutes;
      _weekdays = List<int>.from(s.weekdays);
      _countdownMinutes = s.countdownMinutes ?? 30;
      _sunTrigger = s.sunTrigger;
      _sunOffset = s.sunOffsetMinutes ?? 0;
      _oneTimeDate = s.oneTimeDate ?? DateTime.now().add(const Duration(hours: 1));
      _isEnabled = s.isEnabled;
    } else {
      _timeMinutes = TimeOfDay.now().hour * 60 + TimeOfDay.now().minute;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ─── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final dayNames = isAr ? _kDayNamesAr : _kDayNamesEn;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? l10n.editSchedule : l10n.createSchedule,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              l10n.saveSchedule,
              style: const TextStyle(
                  color: AppColors.accent, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Name & Icon ─────────────────────────────────
              _sectionHeader(l10n.scheduleNameLabel),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon picker
                  GestureDetector(
                    onTap: () => _pickIcon(context),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Text(_icon,
                            style: const TextStyle(fontSize: 26)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _nameCtrl,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: l10n.scheduleNameHint,
                        hintStyle: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.accent, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.scheduleNameRequired
                          : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Target Type ──────────────────────────────────
              _sectionHeader(l10n.scheduleTargetTypeLabel),
              _chipRow(
                options: [
                  l10n.scheduleTypeDevice,
                  l10n.scheduleTypeScene,
                  l10n.scheduleTypeRoom,
                ],
                selected: _scheduleType,
                onSelect: (v) => setState(() {
                  _scheduleType = v;
                  _targetId = null;
                  _targetName = null;
                }),
              ),

              const SizedBox(height: 16),

              // ── Target Selector ──────────────────────────────
              _sectionHeader(l10n.scheduleTargetLabel),
              _TargetDropdown(
                scheduleType: _scheduleType,
                selectedId: _targetId,
                onChanged: (id, name) => setState(() {
                  _targetId = id;
                  _targetName = name;
                }),
                l10n: l10n,
              ),

              // ── Action (only for device/room) ────────────────
              if (_scheduleType != 1) ...[
                const SizedBox(height: 24),
                _sectionHeader(l10n.scheduleActionLabel),
                _chipRow(
                  options: [l10n.scheduleActionOn, l10n.scheduleActionOff],
                  selected: _action,
                  onSelect: (v) => setState(() => _action = v),
                  colors: [AppColors.green, AppColors.red],
                ),
              ],

              const SizedBox(height: 24),

              // ── Repeat Type ──────────────────────────────────
              _sectionHeader(l10n.scheduleRepeatLabel),
              _chipRow(
                options: [
                  l10n.scheduleRepeatOnce,
                  l10n.scheduleRepeatDaily,
                  l10n.scheduleRepeatWeekly,
                  l10n.scheduleRepeatCountdown,
                ],
                selected: _repeat,
                onSelect: (v) => setState(() => _repeat = v),
              ),

              const SizedBox(height: 20),

              // ── Timing ───────────────────────────────────────
              if (_repeat == 3) ...[
                // Countdown
                _sectionHeader(l10n.scheduleCountdownLabel),
                _countdownSlider(l10n),
              ] else ...[
                // Date (once only)
                if (_repeat == 0) ...[
                  _sectionHeader(l10n.scheduleDateLabel),
                  _dateTile(context, l10n),
                  const SizedBox(height: 16),
                ],

                // Sun trigger toggle
                _sunTriggerToggle(l10n),

                // Time (fixed) or sun picker
                if (_sunTrigger == 0) ...[
                  const SizedBox(height: 16),
                  _sectionHeader(l10n.scheduleTimeLabel),
                  _timeTile(context, l10n),
                ] else ...[
                  const SizedBox(height: 12),
                  _sunPicker(l10n),
                ],

                // Weekday chips (weekly only)
                if (_repeat == 2) ...[
                  const SizedBox(height: 20),
                  _sectionHeader(l10n.scheduleWeekdaysLabel),
                  _weekdayChips(dayNames),
                ],
              ],

              const SizedBox(height: 24),

              // ── Enable toggle ────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppLocalizations.of(context)!.scheduleEnableToggle,
                      style: const TextStyle(fontSize: 14)),
                  value: _isEnabled,
                  onChanged: (v) => setState(() => _isEnabled = v),
                  activeColor: AppColors.accent,
                ),
              ),

              const SizedBox(height: 32),

              // ── Save Button ──────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.bg,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _isEditing ? l10n.saveSchedule : l10n.createSchedule,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Section widgets ─────────────────────────────────────────

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(title.toUpperCase(),
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.8)),
      );

  Widget _chipRow({
    required List<String> options,
    required int selected,
    required ValueChanged<int> onSelect,
    List<Color>? colors,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(options.length, (i) {
        final isSelected = selected == i;
        final color = colors != null ? colors[i] : AppColors.accent;
        return GestureDetector(
          onTap: () => onSelect(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected ? color.withAlpha(30) : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? color : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Text(
              options[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _dateTile(BuildContext context, AppLocalizations l10n) {
    final formatted =
        '${_oneTimeDate.day}/${_oneTimeDate.month}/${_oneTimeDate.year}';
    return _tappableTile(
      icon: Icons.calendar_today_outlined,
      label: formatted,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _oneTimeDate,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (ctx, child) => _datePickerTheme(ctx, child!),
        );
        if (picked != null) setState(() => _oneTimeDate = picked);
      },
    );
  }

  Widget _timeTile(BuildContext context, AppLocalizations l10n) {
    final tod = TimeOfDay(
      hour: (_timeMinutes ?? 420) ~/ 60,
      minute: (_timeMinutes ?? 420) % 60,
    );
    return _tappableTile(
      icon: Icons.access_time_rounded,
      label: tod.format(context),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: tod,
          builder: (ctx, child) => _datePickerTheme(ctx, child!),
        );
        if (picked != null) {
          setState(() => _timeMinutes = picked.hour * 60 + picked.minute);
        }
      },
    );
  }

  Widget _tappableTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.accent),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w500)),
            const Spacer(),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _sunTriggerToggle(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.scheduleSunTriggerLabel,
            style: const TextStyle(fontSize: 13)),
        subtitle: Text(l10n.scheduleTimeSun,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
        value: _sunTrigger > 0,
        onChanged: (v) =>
            setState(() => _sunTrigger = v ? 1 : 0),
        activeColor: AppColors.accent,
      ),
    );
  }

  Widget _sunPicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sunrise / Sunset chips
        _chipRow(
          options: [l10n.scheduleSunrise, l10n.scheduleSunset],
          selected: _sunTrigger - 1,
          onSelect: (v) => setState(() => _sunTrigger = v + 1),
        ),
        const SizedBox(height: 16),

        // Offset slider
        Text(
          '${l10n.scheduleSunOffsetLabel}: ${_sunOffset >= 0 ? "+$_sunOffset" : "$_sunOffset"} ${l10n.scheduleMinuteUnit}',
          style: const TextStyle(
              fontSize: 12, color: AppColors.textSecondary),
        ),
        Slider(
          value: _sunOffset.toDouble(),
          min: -120,
          max: 120,
          divisions: 48,
          activeColor: AppColors.accent,
          inactiveColor: AppColors.border,
          onChanged: (v) => setState(() => _sunOffset = v.round()),
          label: '${_sunOffset >= 0 ? "+" : ""}$_sunOffset ${l10n.scheduleMinuteUnit}',
        ),

        // Preview
        _sunPreview(l10n),
      ],
    );
  }

  Widget _sunPreview(AppLocalizations l10n) {
    final sun = SchedulerService.sunTimes(DateTime.now());
    final base = _sunTrigger == 1 ? sun.sunrise : sun.sunset;
    final total = (base + _sunOffset).clamp(0, 1439);
    final h = total ~/ 60;
    final m = total % 60;
    final period = h >= 12 ? l10n.schedulePm : l10n.scheduleAm;
    final dh = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    final timeStr = '$dh:${m.toString().padLeft(2, '0')} $period';
    final label = _sunTrigger == 1 ? l10n.scheduleSunrise : l10n.scheduleSunset;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wb_sunny_outlined,
              size: 14, color: AppColors.accent),
          const SizedBox(width: 6),
          Text(
            '$label ${l10n.scheduleToday}: $timeStr',
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _countdownSlider(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.scheduleCountdownMinutes(_countdownMinutes),
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.accent),
        ),
        Slider(
          value: _countdownMinutes.toDouble(),
          min: 1,
          max: 240,
          divisions: 47,
          activeColor: AppColors.accent,
          inactiveColor: AppColors.border,
          onChanged: (v) => setState(() => _countdownMinutes = v.round()),
          label: '$_countdownMinutes ${l10n.scheduleMinuteAbbr}',
        ),
        Text(
          l10n.scheduleCountdownRange,
          style: const TextStyle(
              fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _weekdayChips(List<String> dayNames) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(7, (i) {
        final day = i + 1; // ISO: 1=Mon..7=Sun
        final isSelected = _weekdays.contains(day);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) {
              _weekdays.remove(day);
            } else {
              _weekdays.add(day);
              _weekdays.sort();
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.accent.withAlpha(30)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.accent : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Center(
              child: Text(
                dayNames[i],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected
                      ? AppColors.accent
                      : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }),
    );
  }

  // ─── Dialogs ─────────────────────────────────────────────────

  void _pickIcon(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: kScheduleIcons.map((e) {
                return GestureDetector(
                  onTap: () {
                    setState(() => _icon = e);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: e == _icon
                          ? AppColors.accent.withAlpha(30)
                          : AppColors.surface2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: e == _icon
                            ? AppColors.accent
                            : AppColors.border,
                      ),
                    ),
                    child: Center(
                        child: Text(e,
                            style: const TextStyle(fontSize: 24))),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _datePickerTheme(BuildContext ctx, Widget child) {
    return Theme(
      data: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          onPrimary: AppColors.bg,
          surface: AppColors.surface2,
          onSurface: AppColors.text,
        ),
        dialogBackgroundColor: AppColors.surface,
      ),
      child: child,
    );
  }

  // ─── Save ─────────────────────────────────────────────────────

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_targetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!.scheduleNoTargets),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      return;
    }

    if (_repeat == 2 && _weekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!.scheduleSelectWeekday),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      return;
    }

    final schedule = Schedule(
      id: widget.existing?.id ?? _uuid.v4(),
      name: _nameCtrl.text.trim(),
      icon: _icon,
      scheduleType: _scheduleType,
      action: _action,
      targetId: _targetId,
      targetName: _targetName,
      timeMinutes: _sunTrigger == 0 ? _timeMinutes : null,
      repeat: _repeat,
      weekdays: _repeat == 2 ? List<int>.from(_weekdays) : [],
      isEnabled: _isEnabled,
      createdAt: widget.existing?.createdAt,
      countdownMinutes: _repeat == 3 ? _countdownMinutes : null,
      sunTrigger: _repeat == 3 ? 0 : _sunTrigger,
      sunOffsetMinutes: _sunTrigger > 0 ? _sunOffset : null,
      oneTimeDate: _repeat == 0 ? _oneTimeDate : null,
      lastRun: widget.existing?.lastRun,
    );

    schedule.nextRun =
        _isEnabled ? SchedulerService.computeNextRun(schedule) : null;

    final l10n = AppLocalizations.of(context)!;
    if (_isEditing) {
      ref.read(schedulesProvider.notifier).updateSchedule(schedule);
    } else {
      ref.read(schedulesProvider.notifier).addSchedule(schedule);
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(_isEditing ? l10n.scheduleUpdated : l10n.scheduleCreated),
      backgroundColor: AppColors.green,
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));

    Navigator.pop(context);
  }
}

// ─── Target Dropdown ──────────────────────────────────────────────
class _TargetDropdown extends ConsumerWidget {
  final int scheduleType;
  final String? selectedId;
  final void Function(String id, String name) onChanged;
  final AppLocalizations l10n;

  const _TargetDropdown({
    required this.scheduleType,
    required this.selectedId,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = _buildItems(ref);

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(l10n.scheduleNoTargets,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 14)),
      );
    }

    final currentId =
        items.any((e) => e.value == selectedId) ? selectedId : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentId,
          isExpanded: true,
          dropdownColor: AppColors.surface2,
          hint: Text(l10n.scheduleTargetLabel,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          icon: const Icon(Icons.keyboard_arrow_down,
              color: AppColors.textSecondary),
          items: items,
          onChanged: (v) {
            if (v == null) return;
            final label = items
                .firstWhere((e) => e.value == v)
                .child is Text
                ? (items.firstWhere((e) => e.value == v).child as Text).data ??
                    ''
                : v;
            onChanged(v, label);
          },
        ),
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildItems(WidgetRef ref) {
    switch (scheduleType) {
      case 0: // device
        return ref
            .watch(devicesProvider)
            .devices
            .map((d) => DropdownMenuItem(
                  value: d.id,
                  child: Text('${d.icon} ${d.name}',
                      style: const TextStyle(fontSize: 14)),
                ))
            .toList();
      case 1: // scene
        return ref
            .watch(scenesProvider)
            .scenes
            .map((s) => DropdownMenuItem(
                  value: s.id,
                  child: Text('${s.icon} ${s.name}',
                      style: const TextStyle(fontSize: 14)),
                ))
            .toList();
      case 2: // room
        return ref
            .watch(roomsProvider)
            .map((r) => DropdownMenuItem(
                  value: r.id,
                  child: Text('🚪 ${r.name}',
                      style: const TextStyle(fontSize: 14)),
                ))
            .toList();
      default:
        return [];
    }
  }
}
