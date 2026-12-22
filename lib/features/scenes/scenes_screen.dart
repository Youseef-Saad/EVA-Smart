import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/scene.dart';
import '../../shared/providers.dart';
import '../../widgets/app_background.dart';
import 'create_scene_screen.dart';

// ─── Scenes Screen ───────────────────────────────────────────────
class ScenesScreen extends ConsumerWidget {
  final bool showBackButton;
  const ScenesScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scenesState = ref.watch(scenesProvider);
    final scenes = scenesState.scenes;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 12),
              child: Row(
                children: [
                  if (showBackButton) ...[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      onPressed: () => Navigator.pop(context),
                      color: AppColors.text,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.scenesTitle,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.scenesSubtitle(
                            scenes.where((s) => !s.isBuiltIn).length,
                            scenes.where((s) => s.isBuiltIn).length,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Built-in section label ──────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.surface2,
                    ),
                    child: Text(
                      l10n.builtInSection,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Scenes grid ────────────────────────
            Expanded(
              child: scenes.isEmpty
                  ? _EmptyScenesState()
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.95,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: scenes.length,
                      itemBuilder: (_, i) {
                        final scene = scenes[i];
                        return _SceneCard(
                          scene: scene,
                          isExecuting: scenesState.executingSceneId == scene.id,
                          onExecute: () => _execute(context, ref, scene, l10n),
                          onEdit: scene.isBuiltIn
                              ? null
                              : () => _editScene(context, ref, scene),
                          onDelete: scene.isBuiltIn
                              ? null
                              : () => _deleteScene(context, ref, scene, l10n),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateSceneScreen()),
        ),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text(l10n.addScene, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _execute(
    BuildContext context,
    WidgetRef ref,
    Scene scene,
    AppLocalizations l10n,
  ) async {
    final devices = ref.read(devicesProvider).devices;
    final rooms = ref.read(roomsProvider);

    final result =
        await ref.read(scenesProvider.notifier).executeScene(scene, devices, rooms);

    ref.read(devicesProvider.notifier).reloadFromHive();

    if (!context.mounted) return;

    if (result.nothingToDo) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${scene.icon} ${l10n.nothingToExecute}'),
          backgroundColor: AppColors.surface2,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final msg = result.hasErrors
        ? '${scene.icon} "${scene.name}": ${l10n.scenePartialResult(result.success, result.failed)}'
        : '${scene.icon} ${l10n.sceneExecuted(scene.name)}';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            result.hasErrors ? AppColors.red.withOpacity(0.9) : AppColors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _editScene(BuildContext context, WidgetRef ref, Scene scene) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateSceneScreen(editing: scene)),
    );
  }

  Future<void> _deleteScene(
    BuildContext context,
    WidgetRef ref,
    Scene scene,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.confirmDeleteScene(scene.name)),
        content: Text(
          l10n.cannotUndo,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(scenesProvider.notifier).deleteScene(scene.id);
    }
  }
}

// ─── Scene Card ──────────────────────────────────────────────────
class _SceneCard extends ConsumerWidget {
  final Scene scene;
  final bool isExecuting;
  final VoidCallback? onExecute;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _SceneCard({
    required this.scene,
    required this.isExecuting,
    this.onExecute,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final color = Color(scene.colorValue);
    final allDevices = ref.watch(devicesProvider).devices;

    final deviceCount = scene.isBuiltIn
        ? null
        : scene.deviceActions.entries
            .where((e) => e.key != '__mode__' && e.value != 'ignore')
            .length;

    return GestureDetector(
      onLongPress: (onEdit != null || onDelete != null)
          ? () => _showOptions(context, l10n)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.glassBackground,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isExecuting
                ? [color.withOpacity(0.28), color.withOpacity(0.10)]
                : [color.withOpacity(0.12), AppColors.glassBackground],
          ),
          border: Border.all(
            color: isExecuting ? color : color.withOpacity(0.22),
            width: isExecuting ? 1.5 : 1,
          ),
          boxShadow: isExecuting
              ? [BoxShadow(color: color.withOpacity(0.30), blurRadius: 20, offset: const Offset(0, 4))]
              : [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isExecuting
                      ? SizedBox(
                          key: const ValueKey('loading'),
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: color,
                          ),
                        )
                      : Text(
                          scene.icon,
                          key: const ValueKey('icon'),
                          style: const TextStyle(fontSize: 30),
                        ),
                ),
                const Spacer(),
                if (scene.isBuiltIn)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      color: color.withOpacity(0.12),
                      border: Border.all(color: color.withOpacity(0.30)),
                      boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 6)],
                    ),
                    child: Text(
                      l10n.builtInBadge,
                      style: TextStyle(
                        fontSize: 9,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),

            const Spacer(),

            Text(
              scene.name,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            Text(
              scene.isBuiltIn
                  ? _builtInSubtitle(scene.deviceActions['__mode__'] ?? '', l10n)
                  : l10n.scenesDeviceCount(deviceCount!),
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),

            GestureDetector(
              onTap: isExecuting ? null : onExecute,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isExecuting
                      ? color.withOpacity(0.08)
                      : color.withOpacity(0.15),
                  border: Border.all(
                    color: isExecuting
                        ? color.withOpacity(0.25)
                        : color.withOpacity(0.45),
                  ),
                  boxShadow: isExecuting
                      ? null
                      : [BoxShadow(color: color.withOpacity(0.18), blurRadius: 8)],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isExecuting ? Icons.hourglass_empty : Icons.play_arrow_rounded,
                      color: color,
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isExecuting ? l10n.runningScene : l10n.runScene,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _builtInSubtitle(String mode, AppLocalizations l10n) {
    switch (mode) {
      case 'sleep':
        return l10n.sceneSleepSubtitle;
      case 'morning':
        return l10n.sceneMorningSubtitle;
      case 'cinema':
        return l10n.sceneCinemaSubtitle;
      case 'leaving':
        return l10n.sceneLeavingSubtitle;
      default:
        return l10n.sceneAutoSubtitle;
    }
  }

  void _showOptions(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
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
            const SizedBox(height: 16),
            Text(
              '${scene.icon} ${scene.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            if (onEdit != null)
              _OptionRow(
                icon: Icons.edit_outlined,
                label: l10n.editScene,
                color: AppColors.accent,
                onTap: () {
                  Navigator.pop(context);
                  onEdit?.call();
                },
              ),
            if (onDelete != null)
              _OptionRow(
                icon: Icons.delete_outline,
                label: l10n.deleteScene,
                color: AppColors.red,
                onTap: () {
                  Navigator.pop(context);
                  onDelete?.call();
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────
class _EmptyScenesState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accent.withOpacity(0.08),
              border: Border.all(color: AppColors.accent.withOpacity(0.2)),
            ),
            child: const Center(child: Text('⭐', style: TextStyle(fontSize: 36))),
          ),
          const SizedBox(height: 20),
          Text(l10n.noScenesYet,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            l10n.addSceneHint,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ─── Option Row ──────────────────────────────────────────────────
class _OptionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OptionRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: color.withOpacity(0.08),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
