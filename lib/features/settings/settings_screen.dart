import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_background.dart';
import '../../core/database/hive_service.dart';
import '../../shared/providers.dart';
import '../../core/notifications/notification_service.dart';
import '../../widgets/eva_orb.dart';

// ─── Avatar Color Palette ────────────────────────────────────────
const _kAvatarColors = [
  Color(0xFF5EB6FF), // updated to match new accent
  Color(0xFF7C3AED),
  Color(0xFF10B981),
  Color(0xFFEF4444),
  Color(0xFFFFB05C), // amber
  Color(0xFFEC4899),
];

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final userName = ref.watch(userNameProvider);
    final avatarColorIdx = ref.watch(avatarColorProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final notificationsOn = ref.watch(notificationsEnabledProvider);
    final avatarColor = _kAvatarColors[avatarColorIdx % _kAvatarColors.length];
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Text(
                l10n.settingsTitle,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // ── Profile ──────────────────────────────
                  _ProfileCard(
                    initial: initial,
                    userName: userName,
                    avatarColor: avatarColor,
                    avatarColorIdx: avatarColorIdx,
                    l10n: l10n,
                  ),
                  const SizedBox(height: 12),
                  Consumer(builder: (context, ref, _) {
                    final deviceCount =
                        ref.watch(devicesProvider).devices.length;
                    final sceneCount =
                        ref.watch(scenesProvider).scenes.length;
                    final scheduleCount =
                        ref.watch(schedulesProvider).length;
                    return _ProfileStats(
                      deviceCount: deviceCount,
                      sceneCount: sceneCount,
                      scheduleCount: scheduleCount,
                    );
                  }),
                  const SizedBox(height: 16),

                  // ── General ──────────────────────────────
                  _SectionHeader(l10n.generalSection),
                  const SizedBox(height: 8),
                  _SettingsCard(children: [
                    Consumer(builder: (context, ref, _) {
                      final state = ref.watch(devicesProvider);
                      return _SwitchTile(
                        icon: Icons.refresh_rounded,
                        label: l10n.autoRefreshLabel,
                        value: state.autoRefresh,
                        onChanged: (v) => ref
                            .read(devicesProvider.notifier)
                            .toggleAutoRefresh(v),
                      );
                    }),
                  ]),
                  const SizedBox(height: 20),

                  // ── Appearance ───────────────────────────
                  _SectionHeader(l10n.appearanceSection),
                  const SizedBox(height: 8),
                  _SettingsCard(children: [
                    _SwitchTile(
                      icon: Icons.dark_mode_rounded,
                      label: l10n.darkModeLabel,
                      value: isDark,
                      onChanged: (_) =>
                          ref.read(themeModeProvider.notifier).toggle(),
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // ── Language ─────────────────────────────
                  _SectionHeader(l10n.languageLabel),
                  const SizedBox(height: 8),
                  _SettingsCard(children: [
                    _LangTile(
                      flag: '🇸🇦',
                      label: l10n.arabicOption,
                      selected: locale.languageCode == 'ar',
                      onTap: () =>
                          ref.read(localeProvider.notifier).setLocale('ar'),
                    ),
                    Divider(height: 1, color: AppColors.border),
                    _LangTile(
                      flag: '🇬🇧',
                      label: l10n.englishOption,
                      selected: locale.languageCode == 'en',
                      onTap: () =>
                          ref.read(localeProvider.notifier).setLocale('en'),
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // ── Notifications ─────────────────────────
                  _SectionHeader(l10n.notificationsSection),
                  const SizedBox(height: 8),
                  _SettingsCard(children: [
                    _SwitchTile(
                      icon: Icons.notifications_rounded,
                      label: l10n.notificationsToggle,
                      value: notificationsOn,
                      onChanged: (_) => ref
                          .read(notificationsEnabledProvider.notifier)
                          .toggle(),
                    ),
                    if (!NotificationService.instance.firebaseAvailable) ...[
                      Divider(height: 1, color: AppColors.border),
                      _InfoTile(
                        icon: Icons.info_outline_rounded,
                        text: l10n.firebaseNotConfigured,
                      ),
                    ],
                  ]),
                  const SizedBox(height: 20),

                  // ── About ─────────────────────────────────
                  _SectionHeader(l10n.aboutSection),
                  const SizedBox(height: 8),
                  _SettingsCard(children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          const EvaOrb(size: 44, animate: false),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.appTitle,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                              const Text('v1.0.0',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Text(
                        l10n.aboutDevText,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // ── Data ──────────────────────────────────
                  _SectionHeader(l10n.dangerSection),
                  const SizedBox(height: 8),
                  _SettingsCard(children: [
                    _DangerTile(
                      icon: Icons.delete_sweep_rounded,
                      label: l10n.resetAppData,
                      l10n: l10n,
                      onConfirmed: () async {
                        await HiveService.devicesBox.clear();
                        await HiveService.logsBox.clear();
                        await HiveService.roomsBox.clear();
                        await HiveService.scenesBox.clear();
                        await HiveService.schedulesBox.clear();
                        ref.read(devicesProvider.notifier).reloadFromHive();
                        ref.read(logsProvider.notifier).refresh();
                        ref.read(roomsProvider.notifier).reload();
                        ref.read(scenesProvider.notifier).reload();
                        ref.read(schedulesProvider.notifier).reload();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.resetSuccessMessage),
                              backgroundColor: AppColors.green,
                            ),
                          );
                        }
                      },
                    ),
                  ]),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

// ─── Profile Stats Row ───────────────────────────────────────────
class _ProfileStats extends StatelessWidget {
  final int deviceCount;
  final int sceneCount;
  final int scheduleCount;

  const _ProfileStats({
    required this.deviceCount,
    required this.sceneCount,
    required this.scheduleCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _StatItem(value: deviceCount, label: l10n.statsDevices, icon: Icons.devices_rounded),
          const _Divider(),
          _StatItem(value: sceneCount, label: l10n.statsScenes, icon: Icons.auto_awesome_rounded),
          const _Divider(),
          _StatItem(value: scheduleCount, label: l10n.statsSchedules, icon: Icons.schedule_rounded),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;

  const _StatItem({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: AppColors.border);
  }
}

// ─── Profile Card ────────────────────────────────────────────────
class _ProfileCard extends ConsumerWidget {
  final String? initial;
  final String userName;
  final Color avatarColor;
  final int avatarColorIdx;
  final AppLocalizations l10n;

  const _ProfileCard({
    required this.initial,
    required this.userName,
    required this.avatarColor,
    required this.avatarColorIdx,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surface,
            avatarColor.withOpacity(0.06),
          ],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              final next = (avatarColorIdx + 1) % _kAvatarColors.length;
              ref.read(avatarColorProvider.notifier).setIndex(next);
            },
            child: Stack(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: avatarColor.withOpacity(0.15),
                    border: Border.all(color: avatarColor, width: 2),
                  ),
                  child: Center(
                    child: initial != null
                        ? Text(
                            initial!,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: avatarColor,
                            ),
                          )
                        : const EvaOrb(size: 46, animate: false),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.palette_rounded,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName.isNotEmpty ? userName : l10n.userNameHint,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: userName.isNotEmpty
                        ? AppColors.text
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _showEditDialog(context, ref),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.edit_rounded,
                          size: 13, color: AppColors.accent),
                      const SizedBox(width: 4),
                      Text(
                        l10n.editProfile,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: List.generate(_kAvatarColors.length, (i) {
                    final selected = i == avatarColorIdx % _kAvatarColors.length;
                    return GestureDetector(
                      onTap: () =>
                          ref.read(avatarColorProvider.notifier).setIndex(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: selected ? 18 : 14,
                        height: selected ? 18 : 14,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _kAvatarColors[i],
                          border: selected
                              ? Border.all(
                                  color: AppColors.text, width: 2)
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.userNameLabel),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.userNameHint,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (_) => _save(ctx, ref, controller.text.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => _save(ctx, ref, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _save(BuildContext ctx, WidgetRef ref, String name) {
    ref.read(userNameProvider.notifier).setName(name);
    Navigator.pop(ctx);
  }
}

// ─── Section Header ──────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ─── Settings Card ───────────────────────────────────────────────
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

// ─── Switch Tile ─────────────────────────────────────────────────
class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.accent.withOpacity(0.1),
            ),
            child: Icon(icon, color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.accent,
          ),
        ],
      ),
    );
  }
}

// ─── Language Tile ───────────────────────────────────────────────
class _LangTile extends StatelessWidget {
  final String flag;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangTile({
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? AppColors.accent : AppColors.text,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.border,
                  width: selected ? 5 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info Tile ───────────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoTile({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Danger Tile ─────────────────────────────────────────────────
class _DangerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppLocalizations l10n;
  final VoidCallback onConfirmed;

  const _DangerTile({
    required this.icon,
    required this.label,
    required this.l10n,
    required this.onConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showConfirm(context),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.red.withOpacity(0.1),
              ),
              child: Icon(icon, color: AppColors.red, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.red),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.red, size: 18),
          ],
        ),
      ),
    );
  }

  void _showConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.resetAppConfirm),
        content: Text(
          l10n.resetAppWarning,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () {
              Navigator.pop(ctx);
              onConfirmed();
            },
            child: Text(l10n.resetConfirmButton),
          ),
        ],
      ),
    );
  }
}
