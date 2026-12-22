import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/device.dart';
import '../../models/room.dart';
import '../../models/scene.dart';
import '../../shared/providers.dart';

const _uuid = Uuid();

// ─── Create / Edit Scene Screen ──────────────────────────────────
class CreateSceneScreen extends ConsumerStatefulWidget {
  final Scene? editing;
  const CreateSceneScreen({super.key, this.editing});

  @override
  ConsumerState<CreateSceneScreen> createState() => _CreateSceneScreenState();
}

class _CreateSceneScreenState extends ConsumerState<CreateSceneScreen> {
  late final TextEditingController _nameCtrl;
  late String _icon;
  late int _colorValue;

  // deviceId → 'on' | 'off' | 'ignore'
  final Map<String, String> _deviceActions = {};

  bool _saving = false;
  bool get _isEdit => widget.editing != null;

  static const _colors = kRoomColors;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _icon = e?.icon ?? kSceneIcons.first;
    _colorValue = e?.colorValue ?? kRoomColors.first;

    if (e != null) {
      _deviceActions.addAll(e.deviceActions);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final devices = ref.watch(devicesProvider).devices;
    final rooms = ref.watch(roomsProvider);
    final selectedColor = Color(_colorValue);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                    color: AppColors.text,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isEdit ? l10n.editScene : l10n.addScene,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: selectedColor.withOpacity(0.15),
                      border: Border.all(color: selectedColor.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_icon, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          _nameCtrl.text.isEmpty ? l10n.scenePreviewLabel : _nameCtrl.text,
                          style: TextStyle(
                            color: selectedColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Form ───────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _SectionLabel(l10n.sceneNameLabel),
                  TextField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: AppColors.text),
                    decoration: InputDecoration(
                      hintText: l10n.sceneNameHint,
                      hintStyle: const TextStyle(color: AppColors.textSecondary),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixText: '$_icon  ',
                      prefixStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _SectionLabel(l10n.iconLabel),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kSceneIcons.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final ic = kSceneIcons[i];
                        final sel = ic == _icon;
                        return GestureDetector(
                          onTap: () => setState(() => _icon = ic),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: sel ? selectedColor.withOpacity(0.2) : AppColors.surface,
                              border: Border.all(
                                color: sel ? selectedColor : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(child: Text(ic, style: const TextStyle(fontSize: 22))),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  _SectionLabel(l10n.colorLabel),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _colors.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final c = _colors[i];
                        final sel = c == _colorValue;
                        return GestureDetector(
                          onTap: () => setState(() => _colorValue = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(c),
                              border: Border.all(
                                color: sel ? Colors.white : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: sel
                                  ? [BoxShadow(color: Color(c).withOpacity(0.5), blurRadius: 8)]
                                  : [],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),

                  Container(height: 1, color: AppColors.border),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      _SectionLabel(l10n.deviceActionsLabel),
                      const Spacer(),
                      Text(
                        l10n.devicesSelectedCount(
                          _deviceActions.values.where((v) => v != 'ignore').length,
                        ),
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.deviceActionsHint,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),

                  ..._buildDeviceSections(devices, rooms, l10n),

                  const SizedBox(height: 40),
                ],
              ),
            ),

            // ── Save button ─────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : () => _save(l10n),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selectedColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          _isEdit ? l10n.saveChanges : l10n.saveScene,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDeviceSections(
    List<Device> devices,
    List<Room> rooms,
    AppLocalizations l10n,
  ) {
    if (devices.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: Text(
              l10n.noDevicesAdded,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      ];
    }

    final Map<String, Room> assignedRoomIds = Map.fromEntries(
      rooms.expand((r) => r.deviceIds.map((id) => MapEntry(id, r))),
    );

    final grouped = <String, List<Device>>{};
    for (final device in devices) {
      final roomName = assignedRoomIds[device.id]?.name ?? l10n.noRoom;
      grouped.putIfAbsent(roomName, () => []).add(device);
    }

    final widgets = <Widget>[];
    for (final entry in grouped.entries) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            entry.key,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
        ),
      );
      for (final device in entry.value) {
        widgets.add(_DeviceActionRow(
          device: device,
          currentAction: _deviceActions[device.id] ?? 'ignore',
          accentColor: Color(_colorValue),
          l10n: l10n,
          onChanged: (action) => setState(() => _deviceActions[device.id] = action),
        ));
        widgets.add(const SizedBox(height: 8));
      }
      widgets.add(const SizedBox(height: 8));
    }
    return widgets;
  }

  Future<void> _save(AppLocalizations l10n) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sceneNameRequired),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final actions = Map<String, String>.fromEntries(
      _deviceActions.entries.where((e) => e.value != 'ignore'),
    );

    if (_isEdit) {
      final scene = widget.editing!;
      scene.name = name;
      scene.icon = _icon;
      scene.colorValue = _colorValue;
      scene.deviceActions = actions;
      await ref.read(scenesProvider.notifier).updateScene(scene);
    } else {
      await ref.read(scenesProvider.notifier).addScene(
        Scene(
          id: _uuid.v4(),
          name: name,
          icon: _icon,
          colorValue: _colorValue,
          deviceActions: actions,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }
}

// ─── Device Action Row ───────────────────────────────────────────
class _DeviceActionRow extends StatelessWidget {
  final Device device;
  final String currentAction;
  final Color accentColor;
  final AppLocalizations l10n;
  final ValueChanged<String> onChanged;

  const _DeviceActionRow({
    required this.device,
    required this.currentAction,
    required this.accentColor,
    required this.l10n,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.surface,
        border: Border.all(
          color: currentAction != 'ignore'
              ? accentColor.withOpacity(0.3)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.surface2,
            ),
            child: Center(
              child: Text(device.icon, style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  device.room.isEmpty ? l10n.noRoom : device.room,
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _ActionToggle(
            currentAction: currentAction,
            accentColor: accentColor,
            l10n: l10n,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ─── Action Toggle (OFF / IGNORE / ON) ──────────────────────────
class _ActionToggle extends StatelessWidget {
  final String currentAction;
  final Color accentColor;
  final AppLocalizations l10n;
  final ValueChanged<String> onChanged;

  const _ActionToggle({
    required this.currentAction,
    required this.accentColor,
    required this.l10n,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionBtn(
          label: l10n.actionOff,
          icon: Icons.power_settings_new,
          selected: currentAction == 'off',
          color: AppColors.red,
          onTap: () => onChanged(currentAction == 'off' ? 'ignore' : 'off'),
        ),
        const SizedBox(width: 4),
        _ActionBtn(
          label: l10n.actionOn,
          icon: Icons.bolt,
          selected: currentAction == 'on',
          color: AppColors.green,
          onTap: () => onChanged(currentAction == 'on' ? 'ignore' : 'on'),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: selected ? color.withOpacity(0.2) : AppColors.surface2,
          border: Border.all(
            color: selected ? color.withOpacity(0.6) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: selected ? color : AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section Label ───────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
