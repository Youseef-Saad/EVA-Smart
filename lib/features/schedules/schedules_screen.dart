import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/schedule.dart';
import '../../widgets/app_background.dart';
import '../../shared/providers.dart';
import 'create_schedule_screen.dart';

class SchedulesScreen extends ConsumerStatefulWidget {
  final bool showBackButton;
  const SchedulesScreen({super.key, this.showBackButton = true});

  @override
  ConsumerState<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends ConsumerState<SchedulesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final schedules = ref.watch(schedulesProvider);
    final active = schedules.where((s) => s.isEnabled).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
              child: Row(
                children: [
                  if (widget.showBackButton)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      color: AppColors.textSecondary,
                      onPressed: () => Navigator.pop(context),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.schedulesTitle,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.schedulesSubtitle(active.length, schedules.length),
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.accent,
                    tooltip: l10n.addSchedule,
                    onPressed: () => _openCreate(context),
                  ),
                ],
              ),
            ),

            // ── Tab Bar ──────────────────────────────────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tab,
                indicator: BoxDecoration(
                  color: AppColors.accent.withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent.withAlpha(80)),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: AppColors.accent,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: l10n.scheduleActiveTab),
                  Tab(text: l10n.scheduleAllTab),
                ],
              ),
            ),

            // ── Tab Views ────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _ScheduleList(
                    schedules: active,
                    emptyTitle: l10n.noActiveSchedules,
                    emptyHint: l10n.noSchedulesHint,
                    onAdd: () => _openCreate(context),
                  ),
                  _ScheduleList(
                    schedules: schedules,
                    emptyTitle: l10n.noSchedulesYet,
                    emptyHint: l10n.noSchedulesHint,
                    onAdd: () => _openCreate(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.bg,
        tooltip: l10n.addSchedule,
        onPressed: () => _openCreate(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateScheduleScreen()),
    );
  }
}

// ─── Schedule List ────────────────────────────────────────────────
class _ScheduleList extends ConsumerWidget {
  final List<Schedule> schedules;
  final String emptyTitle;
  final String emptyHint;
  final VoidCallback onAdd;

  const _ScheduleList({
    required this.schedules,
    required this.emptyTitle,
    required this.emptyHint,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (schedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⏰', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 16),
            Text(emptyTitle,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(emptyHint,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(AppLocalizations.of(context)!.addSchedule),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.bg,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: schedules.length,
      itemBuilder: (_, i) => _ScheduleCard(schedule: schedules[i]),
    );
  }
}

// ─── Schedule Card ────────────────────────────────────────────────
class _ScheduleCard extends ConsumerWidget {
  final Schedule schedule;
  const _ScheduleCard({required this.schedule});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Dismissible(
      key: ValueKey(schedule.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.red.withAlpha(40),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.red),
      ),
      confirmDismiss: (_) => _confirmDelete(context, l10n),
      onDismissed: (_) {
        ref.read(schedulesProvider.notifier).deleteSchedule(schedule.id);
      },
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CreateScheduleScreen(existing: schedule)),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: schedule.isEnabled
                  ? AppColors.accent.withAlpha(60)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icon circle
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (schedule.isEnabled
                              ? AppColors.accent
                              : AppColors.textSecondary)
                          .withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (schedule.isEnabled
                                ? AppColors.accent
                                : AppColors.textSecondary)
                            .withAlpha(60),
                      ),
                    ),
                    child: Center(
                      child: Text(schedule.icon,
                          style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Name + description
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          schedule.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: schedule.isEnabled
                                ? AppColors.text
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _buildDescription(l10n, isAr),
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  // Enable toggle
                  Switch(
                    value: schedule.isEnabled,
                    onChanged: (_) {
                      ref
                          .read(schedulesProvider.notifier)
                          .toggleEnabled(schedule);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(schedule.isEnabled
                            ? l10n.scheduleDisabled
                            : l10n.scheduleEnabled),
                        backgroundColor: schedule.isEnabled
                            ? AppColors.textSecondary
                            : AppColors.green,
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ));
                    },
                    activeColor: AppColors.accent,
                    inactiveThumbColor: AppColors.textSecondary,
                    inactiveTrackColor: AppColors.border,
                  ),
                ],
              ),

              // Next-run / countdown row
              if (schedule.isEnabled && schedule.nextRun != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        schedule.repeat == 3
                            ? Icons.hourglass_bottom_rounded
                            : Icons.schedule_rounded,
                        size: 13,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _buildNextRunLabel(l10n, isAr),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
              ],

              // Target badge
              const SizedBox(height: 8),
              Row(
                children: [
                  _TargetBadge(schedule: schedule),
                  const SizedBox(width: 8),
                  _ActionBadge(schedule: schedule, l10n: l10n),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildDescription(AppLocalizations l10n, bool isAr) {
    final parts = <String>[];

    switch (schedule.repeat) {
      case 0:
        parts.add(l10n.scheduleRepeatOnce);
      case 1:
        parts.add(l10n.scheduleRepeatDaily);
      case 2:
        parts.add(l10n.scheduleRepeatWeekly);
        if (schedule.weekdays.isNotEmpty) {
          parts.add(_formatWeekdays(schedule.weekdays, isAr));
        }
      case 3:
        return '${l10n.scheduleRepeatCountdown} · ${l10n.scheduleCountdownMinutes(schedule.countdownMinutes ?? 30)}';
    }

    if (schedule.sunTrigger > 0) {
      final sunLabel =
          schedule.sunTrigger == 1 ? l10n.scheduleSunrise : l10n.scheduleSunset;
      final offset = schedule.sunOffsetMinutes ?? 0;
      if (offset == 0) {
        parts.add(sunLabel);
      } else if (offset > 0) {
        parts.add('$sunLabel + $offset ${l10n.scheduleMinuteAbbr}');
      } else {
        parts.add('$sunLabel $offset ${l10n.scheduleMinuteAbbr}');
      }
    } else if (schedule.timeMinutes != null) {
      parts.add(_formatMinutes(schedule.timeMinutes!, l10n));
    }

    return parts.join(' · ');
  }

  String _buildNextRunLabel(AppLocalizations l10n, bool isAr) {
    final next = schedule.nextRun!;
    final now = DateTime.now();
    final diff = next.difference(now);

    if (schedule.repeat == 3) {
      // Countdown
      if (diff.inMinutes <= 0) return l10n.scheduleNeverRan;
      return l10n.scheduleCountdownActive(diff.inMinutes);
    }

    final timeStr = _formatMinutes(next.hour * 60 + next.minute, l10n);
    if (next.day == now.day && next.month == now.month &&
        next.year == now.year) {
      return '${l10n.scheduleNextRunLabel}: ${l10n.scheduleToday} · $timeStr';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (next.day == tomorrow.day && next.month == tomorrow.month) {
      return '${l10n.scheduleNextRunLabel}: ${l10n.scheduleTomorrow} · $timeStr';
    }
    return '${l10n.scheduleNextRunLabel}: ${next.day}/${next.month} · $timeStr';
  }

  static String _formatMinutes(int minutes, AppLocalizations l10n) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final period = h >= 12 ? l10n.schedulePm : l10n.scheduleAm;
    final displayH = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$displayH:${m.toString().padLeft(2, '0')} $period';
  }

  static String _formatWeekdays(List<int> days, bool isAr) {
    const shortAr = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
    const shortEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final short = isAr ? shortAr : shortEn;
    return days.map((d) => short[(d - 1).clamp(0, 6)]).join(' ');
  }

  Future<bool?> _confirmDelete(BuildContext ctx, AppLocalizations l10n) {
    return showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.deleteSchedule),
        content: Text(l10n.confirmDeleteSchedule(schedule.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: Text(l10n.delete)),
        ],
      ),
    );
  }
}

// ─── Target Badge ─────────────────────────────────────────────────
class _TargetBadge extends StatelessWidget {
  final Schedule schedule;
  const _TargetBadge({required this.schedule});

  @override
  Widget build(BuildContext context) {
    final icon = switch (schedule.scheduleType) {
      1 => '🎬',
      2 => '🚪',
      _ => '📡',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$icon ${schedule.targetName ?? "—"}',
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
    );
  }
}

// ─── Action Badge ─────────────────────────────────────────────────
class _ActionBadge extends StatelessWidget {
  final Schedule schedule;
  final AppLocalizations l10n;
  const _ActionBadge({required this.schedule, required this.l10n});

  @override
  Widget build(BuildContext context) {
    if (schedule.scheduleType == 1) return const SizedBox.shrink();

    final isOn = schedule.action == 0;
    final color = isOn ? AppColors.green : AppColors.red;
    final label = isOn ? l10n.scheduleActionOn : l10n.scheduleActionOff;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
