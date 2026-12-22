import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/constants/app_colors.dart';
import '../../core/network/eva_api.dart';
import '../../l10n/app_localizations.dart';
import '../../models/device.dart';
import '../../shared/providers.dart';

// ─── Shared helper ───────────────────────────────────────────────
void showDeviceDetails(BuildContext context, Device device) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _DeviceDetailsSheet(device: device),
  );
}

// ─── Scale-tap animation wrapper ─────────────────────────────────
class _ScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _ScaleTap({required this.child, this.onTap});

  @override
  State<_ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<_ScaleTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 110));
    _scale = Tween(begin: 1.0, end: 0.93)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

// ─── Shimmer sweep overlay ───────────────────────────────────────
class _ShimmerSweep extends StatefulWidget {
  final BorderRadius borderRadius;
  const _ShimmerSweep({required this.borderRadius});

  @override
  State<_ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<_ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final v = _ctrl.value;
        return ClipRRect(
          borderRadius: widget.borderRadius,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-2 + v * 4, 0),
                end: Alignment(-1 + v * 4, 0),
                colors: const [
                  Colors.transparent,
                  Color(0x20FFFFFF),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Skeleton card (shown during initial load) ───────────────────
class DeviceCardSkeleton extends StatefulWidget {
  const DeviceCardSkeleton({super.key});

  @override
  State<DeviceCardSkeleton> createState() => _DeviceCardSkeletonState();
}

class _DeviceCardSkeletonState extends State<DeviceCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final v = _ctrl.value;
        final shimmer = LinearGradient(
          begin: Alignment(-2 + v * 4, 0),
          end: Alignment(-1 + v * 4, 0),
          colors: const [
            AppColors.surface2,
            Color(0xFF242E44),
            AppColors.surface2
          ],
        );
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: AppColors.surface,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, gradient: shimmer),
                  ),
                  const Spacer(),
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, gradient: shimmer),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 13,
                width: 80,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6), gradient: shimmer),
              ),
              const SizedBox(height: 6),
              Container(
                height: 10,
                width: 50,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6), gradient: shimmer),
              ),
              const Spacer(),
              Container(
                height: 34,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17), gradient: shimmer),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Grid card ───────────────────────────────────────────────────
class DeviceCard extends ConsumerWidget {
  final Device device;
  const DeviceCard({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(devicesProvider);
    final isLoading = state.loading.contains(device.id);
    final error = state.errors[device.id];
    final l10n = AppLocalizations.of(context)!;
    final cardRadius = BorderRadius.circular(24);
    final accent = AppColors.deviceAccent(device.name);

    final stateLabel = error != null
        ? l10n.errorLabel
        : device.isOn
            ? l10n.deviceOn
            : l10n.deviceOff;

    return Semantics(
      label: '${device.name}, $stateLabel',
      hint: l10n.tapForDetails,
      child: _ScaleTap(
        onTap: () => showDeviceDetails(context, device),
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              decoration: BoxDecoration(
                borderRadius: cardRadius,
                color: AppColors.surface,
                gradient: device.isOn && error == null
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withOpacity(0.18),
                          accent.withOpacity(0.06),
                          AppColors.surface,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      )
                    : null,
                border: Border.all(
                  color: error != null
                      ? AppColors.red.withOpacity(0.5)
                      : device.isOn
                          ? accent.withOpacity(0.5)
                          : AppColors.glassBorder,
                  width: device.isOn && error == null ? 1.5 : 1,
                ),
                boxShadow: device.isOn && error == null
                    ? [
                        BoxShadow(
                          color: accent.withOpacity(0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon circle + favorite star
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: error != null
                                    ? AppColors.red.withOpacity(0.15)
                                    : device.isOn
                                        ? accent.withOpacity(0.2)
                                        : AppColors.surface2,
                                boxShadow: device.isOn && error == null
                                    ? [
                                        BoxShadow(
                                          color: accent.withOpacity(0.45),
                                          blurRadius: 14,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: ExcludeSemantics(
                                  child: Text(
                                    device.icon,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                ),
                              ),
                            ),
                            if (error != null)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.red,
                                    border: Border.all(
                                        color: AppColors.surface, width: 1.5),
                                  ),
                                  child: const Icon(Icons.close,
                                      size: 9, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Semantics(
                          label: device.isFavorite
                              ? l10n.removeFromFavorites
                              : l10n.addToFavorites,
                          button: true,
                          child: GestureDetector(
                            onTap: () => ref
                                .read(devicesProvider.notifier)
                                .toggleFavorite(device.id),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                device.isFavorite
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                key: ValueKey(device.isFavorite),
                                size: 18,
                                color: device.isFavorite
                                    ? const Color(0xFFF59E0B)
                                    : AppColors.border,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Device name
                    Text(
                      device.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Status dot + room
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: error != null
                                ? AppColors.red
                                : device.isOn
                                    ? AppColors.green
                                    : AppColors.border,
                            boxShadow: device.isOn && error == null
                                ? [
                                    BoxShadow(
                                      color: AppColors.green.withOpacity(0.6),
                                      blurRadius: 4,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            error != null
                                ? EvaApi.errorMessage(error)
                                : device.room.isEmpty
                                    ? l10n.noRoom
                                    : device.room,
                            style: TextStyle(
                              fontSize: 10,
                              color: error != null
                                  ? AppColors.red
                                  : AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Full-width pill toggle
                    isLoading
                        ? const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppColors.accent),
                            ),
                          )
                        : Semantics(
                            label: device.isOn
                                ? '${l10n.turnOff} ${device.name}'
                                : '${l10n.turnOn} ${device.name}',
                            button: true,
                            child: GestureDetector(
                              onTap: () => ref
                                  .read(devicesProvider.notifier)
                                  .toggleDevice(device),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: double.infinity,
                                height: 34,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(17),
                                  color: device.isOn
                                      ? accent.withOpacity(0.85)
                                      : AppColors.surface2,
                                  boxShadow: device.isOn
                                      ? [
                                          BoxShadow(
                                            color: accent.withOpacity(0.35),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    device.isOn
                                        ? l10n.deviceOn
                                        : l10n.deviceOff,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: device.isOn
                                          ? Colors.black87
                                          : AppColors.textSecondary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
            if (isLoading)
              Positioned.fill(
                child: _ShimmerSweep(borderRadius: cardRadius),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── List tile ───────────────────────────────────────────────────
class DeviceListTile extends ConsumerWidget {
  final Device device;
  const DeviceListTile({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(devicesProvider);
    final isLoading = state.loading.contains(device.id);
    final error = state.errors[device.id];
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final tileRadius = BorderRadius.circular(18);
    final accent = AppColors.deviceAccent(device.name);

    final stateLabel = error != null
        ? l10n.errorLabel
        : device.isOn
            ? l10n.deviceOn
            : l10n.deviceOff;

    return Semantics(
      label: '${device.name}, $stateLabel',
      hint: l10n.tapForDetails,
      child: _ScaleTap(
        onTap: () => showDeviceDetails(context, device),
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: tileRadius,
                color: AppColors.surface,
                border: Border.all(
                  color: error != null
                      ? AppColors.red.withOpacity(0.4)
                      : device.isOn
                          ? accent.withOpacity(0.45)
                          : AppColors.glassBorder,
                  width: device.isOn && error == null ? 1.5 : 1,
                ),
                boxShadow: device.isOn && error == null
                    ? [
                        BoxShadow(
                          color: accent.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  // Icon circle with glow
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: error != null
                          ? AppColors.red.withOpacity(0.15)
                          : device.isOn
                              ? accent.withOpacity(0.18)
                              : AppColors.surface2,
                      boxShadow: device.isOn && error == null
                          ? [
                              BoxShadow(
                                color: accent.withOpacity(0.35),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: ExcludeSemantics(
                        child: Text(device.icon,
                            style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Name + room + last seen
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: error != null
                                    ? AppColors.red
                                    : device.isOn
                                        ? AppColors.green
                                        : AppColors.border,
                                boxShadow: device.isOn && error == null
                                    ? [
                                        BoxShadow(
                                          color: AppColors.green.withOpacity(0.5),
                                          blurRadius: 4,
                                        )
                                      ]
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                error != null
                                    ? EvaApi.errorMessage(error)
                                    : device.room.isEmpty
                                        ? l10n.noRoom
                                        : device.room,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: error != null
                                      ? AppColors.red
                                      : AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (device.lastSeen != null)
                          ExcludeSemantics(
                            child: Text(
                              timeago.format(device.lastSeen!, locale: locale),
                              style: TextStyle(
                                fontSize: 9,
                                color: AppColors.textSecondary.withOpacity(0.5),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Favorite
                  Semantics(
                    label: device.isFavorite
                        ? l10n.removeFromFavorites
                        : l10n.addToFavorites,
                    button: true,
                    child: GestureDetector(
                      onTap: () => ref
                          .read(devicesProvider.notifier)
                          .toggleFavorite(device.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            device.isFavorite
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            key: ValueKey(device.isFavorite),
                            size: 20,
                            color: device.isFavorite
                                ? const Color(0xFFF59E0B)
                                : AppColors.border,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Toggle
                  isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.accent),
                        )
                      : Semantics(
                          label: device.isOn
                              ? '${l10n.turnOff} ${device.name}'
                              : '${l10n.turnOn} ${device.name}',
                          button: true,
                          child: GestureDetector(
                            onTap: () => ref
                                .read(devicesProvider.notifier)
                                .toggleDevice(device),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 46,
                              height: 26,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                color:
                                    device.isOn ? accent : AppColors.border,
                                boxShadow: device.isOn
                                    ? [
                                        BoxShadow(
                                          color: accent.withOpacity(0.4),
                                          blurRadius: 6,
                                        )
                                      ]
                                    : null,
                              ),
                              child: AnimatedAlign(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                alignment: device.isOn
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  margin: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
            if (isLoading)
              Positioned.fill(
                child: _ShimmerSweep(borderRadius: tileRadius),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Details sheet ───────────────────────────────────────────────
class _DeviceDetailsSheet extends ConsumerWidget {
  final Device device;
  const _DeviceDetailsSheet({required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref
        .watch(devicesProvider)
        .devices
        .firstWhere((d) => d.id == device.id, orElse: () => device);
    final accent = AppColors.deviceAccent(current.name);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
      child: Container(
      decoration: BoxDecoration(
        color: AppColors.glassStrong,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: const Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: current.isOn
                    ? accent.withOpacity(0.2)
                    : AppColors.surface2,
                boxShadow: current.isOn
                    ? [BoxShadow(color: accent.withOpacity(0.4), blurRadius: 20)]
                    : null,
              ),
              child: Center(
                child: Text(current.icon,
                    style: const TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              current.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Text(current.room,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionBtn(
                  icon: Icons.power_settings_new,
                  label: current.isOn ? l10n.turnOff : l10n.turnOn,
                  color: current.isOn ? AppColors.red : AppColors.green,
                  onTap: () {
                    ref.read(devicesProvider.notifier).toggleDevice(current);
                    Navigator.pop(context);
                  },
                ),
                _ActionBtn(
                  icon: Icons.edit_outlined,
                  label: l10n.renameDevice,
                  color: AppColors.accent,
                  onTap: () => _rename(context, ref, l10n),
                ),
                _ActionBtn(
                  icon: Icons.delete_outline,
                  label: l10n.deleteDevice,
                  color: AppColors.red,
                  onTap: () {
                    ref.read(devicesProvider.notifier).removeDevice(current.id);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      ),
      ),
    );
  }

  void _rename(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final ctrl = TextEditingController(text: device.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.renameDevice),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface2,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final current = ref
                  .read(devicesProvider)
                  .devices
                  .firstWhere((d) => d.id == device.id, orElse: () => device);
              ref
                  .read(devicesProvider.notifier)
                  .renameDevice(current, ctrl.text.trim());
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.black,
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.12),
                border: Border.all(color: color.withOpacity(0.35)),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.15), blurRadius: 12),
                ],
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
