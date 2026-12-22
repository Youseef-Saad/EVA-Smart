import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../shared/providers.dart';

class QuickActionsBar extends ConsumerWidget {
  final VoidCallback onAddDevice;

  const QuickActionsBar({super.key, required this.onAddDevice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final deviceState = ref.watch(devicesProvider);
    final isRefreshing = deviceState.loading.isNotEmpty;
    final hasOn = deviceState.devices.any((d) => d.isOn);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          _ActionPill(
            icon: Icons.power_settings_new_rounded,
            label: l10n.turnAllOff,
            color: AppColors.red,
            enabled: hasOn,
            onTap: () => _turnAllOff(ref),
          ),
          const SizedBox(width: 10),
          _ActionPill(
            icon: Icons.refresh_rounded,
            label: l10n.refreshLabel,
            color: AppColors.accent,
            loading: isRefreshing,
            onTap: () => ref.read(devicesProvider.notifier).refreshStatus(),
          ),
          const SizedBox(width: 10),
          _ActionPill(
            icon: Icons.add_rounded,
            label: l10n.addDevice,
            color: AppColors.purple,
            onTap: onAddDevice,
          ),
        ],
      ),
    );
  }

  Future<void> _turnAllOff(WidgetRef ref) async {
    final devices = ref.read(devicesProvider).devices;
    for (final d in devices.where((d) => d.isOn).toList()) {
      await ref.read(devicesProvider.notifier).toggleDevice(d);
    }
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;

  const _ActionPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.enabled = true,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading;
    return Expanded(
      child: GestureDetector(
        onTap: active ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withOpacity(0.18),
                      color.withOpacity(0.07),
                    ],
                  )
                : null,
            color: active ? null : AppColors.surface,
            border: Border.all(
              color: active ? color.withOpacity(0.4) : AppColors.glassBorder,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              loading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: color),
                    )
                  : Icon(
                      icon,
                      color: active ? color : AppColors.textSecondary,
                      size: 18,
                    ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: active ? color : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
