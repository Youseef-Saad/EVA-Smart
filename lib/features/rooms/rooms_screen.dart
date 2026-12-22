import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/device.dart';
import '../../models/room.dart';
import '../../shared/providers.dart';
import '../../screens/floor_plan_screen.dart';
import '../../widgets/app_background.dart';

const _uuid = Uuid();

// ─── Rooms Screen ────────────────────────────────────────────────
class RoomsScreen extends ConsumerStatefulWidget {
  final bool showBackButton;
  const RoomsScreen({super.key, this.showBackButton = true});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  bool _isDragging = false;
  String? _dragOverRoomId;

  Future<void> _handleRefresh() async {
    await ref.read(devicesProvider.notifier).refreshStatus();
  }

  void _showAddRoomSheet({Room? editing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _RoomFormSheet(
        editing: editing,
        onSave: (name, icon, colorValue) async {
          if (editing != null) {
            editing.name = name;
            editing.icon = icon;
            editing.colorValue = colorValue;
            await ref.read(roomsProvider.notifier).updateRoom(editing);
            for (final deviceId in editing.deviceIds) {
              final idx = ref.read(devicesProvider).devices.indexWhere((d) => d.id == deviceId);
              if (idx != -1) {
                await ref.read(devicesProvider.notifier).updateDeviceRoom(
                  ref.read(devicesProvider).devices[idx],
                  name,
                );
              }
            }
          } else {
            final room = Room(
              id: _uuid.v4(),
              name: name,
              icon: icon,
              colorValue: colorValue,
            );
            await ref.read(roomsProvider.notifier).addRoom(room);
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(Room room) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.confirmDeleteRoom(room.name)),
        content: Text(
          l10n.willUnassignDevices(room.deviceIds.length),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final devices = ref.read(devicesProvider).devices;
      for (final deviceId in room.deviceIds) {
        final idx = devices.indexWhere((d) => d.id == deviceId);
        if (idx != -1) {
          await ref.read(devicesProvider.notifier).updateDeviceRoom(devices[idx], '');
        }
      }
      await ref.read(roomsProvider.notifier).deleteRoom(room.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rooms = ref.watch(roomsProvider);
    final deviceState = ref.watch(devicesProvider);

    final assignedIds = rooms.expand((r) => r.deviceIds).toSet();
    final unassigned = deviceState.devices.where((d) => !assignedIds.contains(d.id)).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
              child: Row(
                children: [
                  if (widget.showBackButton) ...[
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
                          l10n.roomsTitle,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.roomsSubtitle(rooms.length, deviceState.devices.length),
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.map_outlined, size: 20),
                    color: AppColors.textSecondary,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FloorPlanScreen()),
                    ),
                    tooltip: l10n.floorPlanTooltip,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => _showAddRoomSheet(),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.addRoom),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      backgroundColor: AppColors.accent.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),

            // ── Drag hint ────────────────────────────
            if (_isDragging)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.accent.withOpacity(0.08),
                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 14, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Text(
                      l10n.dragHint,
                      style: const TextStyle(fontSize: 11, color: AppColors.accent),
                    ),
                  ],
                ),
              ),

            // ── Content ──────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: _handleRefresh,
                color: AppColors.accent,
                backgroundColor: AppColors.surface,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      sliver: rooms.isEmpty
                          ? SliverToBoxAdapter(child: _buildEmptyRooms(l10n))
                          : SliverGrid(
                              delegate: SliverChildBuilderDelegate(
                                (_, i) => _buildRoomCard(rooms[i], deviceState.devices, l10n),
                                childCount: rooms.length,
                              ),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 1.05,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                            ),
                    ),

                    if (unassigned.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: AppColors.surface2,
                                ),
                                child: Text(
                                  l10n.unassignedSection,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.roomDeviceCount(unassigned.length),
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                              if (rooms.isNotEmpty) ...[
                                const Spacer(),
                                Text(
                                  l10n.dragToAssign,
                                  style: const TextStyle(fontSize: 10, color: AppColors.accent),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _buildDraggableDevice(unassigned[i], l10n),
                            childCount: unassigned.length,
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],

                    const SliverToBoxAdapter(child: SizedBox(height: 80)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRoomSheet(),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text(l10n.addRoom, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildRoomCard(Room room, List<Device> allDevices, AppLocalizations l10n) {
    final roomDevices = allDevices.where((d) => room.deviceIds.contains(d.id)).toList();
    final onCount = roomDevices.where((d) => d.isOn).length;
    final color = Color(room.colorValue);
    final isTarget = _dragOverRoomId == room.id;

    return DragTarget<Device>(
      onWillAcceptWithDetails: (details) {
        setState(() => _dragOverRoomId = room.id);
        return true;
      },
      onLeave: (_) => setState(() => _dragOverRoomId = null),
      onAcceptWithDetails: (details) async {
        setState(() {
          _dragOverRoomId = null;
          _isDragging = false;
        });
        final device = details.data;
        await ref.read(roomsProvider.notifier).addDeviceToRoom(device.id, room.id);
        await ref.read(devicesProvider.notifier).updateDeviceRoom(device, room.name);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.deviceMovedTo(device.name, '${room.icon} ${room.name}')),
              backgroundColor: color,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      builder: (_, candidates, rejected) {
        final highlight = candidates.isNotEmpty || isTarget;
        return Semantics(
          label: '${room.name}, ${l10n.roomDeviceCount(roomDevices.length)}${onCount > 0 ? ', ${l10n.onCountBadge(onCount)}' : ''}',
          hint: l10n.tapToOpen,
          button: true,
          child: GestureDetector(
          onTap: () => _navigateToDetail(room, allDevices),
          onLongPress: () => _showRoomOptions(room, l10n),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.glassBackground,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: highlight
                    ? [color.withOpacity(0.28), color.withOpacity(0.10)]
                    : onCount > 0
                        ? [AppColors.amber.withOpacity(0.10), AppColors.glassBackground]
                        : [color.withOpacity(0.08), AppColors.glassBackground],
              ),
              border: Border.all(
                color: highlight
                    ? color.withOpacity(0.75)
                    : onCount > 0
                        ? AppColors.amber.withOpacity(0.28)
                        : color.withOpacity(0.20),
                width: highlight ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: highlight
                      ? color.withOpacity(0.28)
                      : onCount > 0
                          ? AppColors.amber.withOpacity(0.14)
                          : color.withOpacity(0.06),
                  blurRadius: highlight ? 20 : onCount > 0 ? 14 : 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'room_icon_${room.id}',
                      child: Text(room.icon, style: const TextStyle(fontSize: 28)),
                    ),
                    const Spacer(),
                    if (onCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: color.withOpacity(0.18),
                          border: Border.all(color: color.withOpacity(0.35)),
                          boxShadow: [BoxShadow(color: color.withOpacity(0.20), blurRadius: 6)],
                        ),
                        child: Text(
                          l10n.onCountBadge(onCount),
                          style: TextStyle(
                            fontSize: 9,
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  room.name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.roomDeviceCount(roomDevices.length),
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                if (onCount > 0) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      await ref.read(devicesProvider.notifier).turnOffDevices(room.deviceIds);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.allDevicesTurnedOff(room.name)),
                            backgroundColor: AppColors.surface2,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.red.withOpacity(0.15),
                        border: Border.all(color: AppColors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.power_settings_new, size: 12, color: AppColors.red),
                          const SizedBox(width: 4),
                          Text(l10n.turnAllOff, style: const TextStyle(fontSize: 10, color: AppColors.red)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ),
        );
      },
    );
  }

  Widget _buildDraggableDevice(Device device, AppLocalizations l10n) {
    return LongPressDraggable<Device>(
      data: device,
      onDragStarted: () => setState(() => _isDragging = true),
      onDragEnd: (_) => setState(() {
        _isDragging = false;
        _dragOverRoomId = null;
      }),
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 200,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.surface2,
            border: Border.all(color: AppColors.accent.withOpacity(0.5)),
            boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.2), blurRadius: 16)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(device.icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  device.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _DeviceRow(device: device, showAssign: false),
      ),
      child: _DeviceRow(
        device: device,
        showAssign: ref.watch(roomsProvider).isNotEmpty,
        onAssign: () => _showRoomPicker(device),
      ),
    );
  }

  void _navigateToDetail(Room room, List<Device> allDevices) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomDetailScreen(room: room)),
    );
  }

  void _showRoomOptions(Room room, AppLocalizations l10n) {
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
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            Text(
              '${room.icon} ${room.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            _OptionTile(
              icon: Icons.edit_outlined,
              label: l10n.editRoom,
              color: AppColors.accent,
              onTap: () {
                Navigator.pop(context);
                _showAddRoomSheet(editing: room);
              },
            ),
            _OptionTile(
              icon: Icons.meeting_room_outlined,
              label: l10n.openRoom,
              color: AppColors.text,
              onTap: () {
                Navigator.pop(context);
                _navigateToDetail(room, ref.read(devicesProvider).devices);
              },
            ),
            _OptionTile(
              icon: Icons.delete_outline,
              label: l10n.deleteRoom,
              color: AppColors.red,
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(room);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRoomPicker(Device device) async {
    final rooms = ref.read(roomsProvider);
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RoomPickerSheet(
        rooms: rooms,
        device: device,
        onSelect: (room) async {
          await ref.read(roomsProvider.notifier).addDeviceToRoom(device.id, room.id);
          await ref.read(devicesProvider.notifier).updateDeviceRoom(device, room.name);
        },
      ),
    );
  }

  Widget _buildEmptyRooms(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withOpacity(0.08),
                border: Border.all(color: AppColors.accent.withOpacity(0.2)),
              ),
              child: const Center(child: Text('🏠', style: TextStyle(fontSize: 36))),
            ),
            const SizedBox(height: 20),
            Text(l10n.noRoomsYet, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              l10n.addRoomHint,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Room Detail Screen ──────────────────────────────────────────
class RoomDetailScreen extends ConsumerWidget {
  final Room room;
  const RoomDetailScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rooms = ref.watch(roomsProvider);
    final currentRoom = rooms.firstWhere((r) => r.id == room.id, orElse: () => room);
    final deviceState = ref.watch(devicesProvider);
    final roomDevices = deviceState.devices
        .where((d) => currentRoom.deviceIds.contains(d.id))
        .toList();
    final onCount = roomDevices.where((d) => d.isOn).length;
    final color = Color(currentRoom.colorValue);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    onPressed: () => Navigator.pop(context),
                    color: AppColors.text,
                  ),
                  const SizedBox(width: 4),
                  Hero(
                    tag: 'room_icon_${currentRoom.id}',
                    child: Text(currentRoom.icon, style: const TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentRoom.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.devicesSubtitle(roomDevices.length, onCount),
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (onCount > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: GestureDetector(
                  onTap: () async {
                    await ref.read(devicesProvider.notifier).turnOffDevices(currentRoom.deviceIds);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.allDevicesTurnedOff(currentRoom.name)),
                          backgroundColor: AppColors.surface2,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [AppColors.red.withOpacity(0.2), AppColors.red.withOpacity(0.1)],
                      ),
                      border: Border.all(color: AppColors.red.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.power_settings_new, color: AppColors.red, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          l10n.turnOffAll(onCount),
                          style: const TextStyle(
                            color: AppColors.red,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                l10n.devicesSection,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Expanded(
              child: roomDevices.isEmpty
                  ? _EmptyRoomState(color: color, l10n: l10n)
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: roomDevices.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _RoomDeviceCard(
                        device: roomDevices[i],
                        room: currentRoom,
                        allRooms: rooms,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Room Device Card ────────────────────────────────────────────
class _RoomDeviceCard extends ConsumerWidget {
  final Device device;
  final Room room;
  final List<Room> allRooms;

  const _RoomDeviceCard({
    required this.device,
    required this.room,
    required this.allRooms,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(devicesProvider);
    final isLoading = state.loading.contains(device.id);
    final isOn = state.devices.firstWhere((d) => d.id == device.id, orElse: () => device).isOn;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.surface,
        border: Border.all(
          color: isOn ? AppColors.accent.withOpacity(0.3) : AppColors.border,
        ),
        gradient: isOn
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.amber.withOpacity(0.10), AppColors.surface],
              )
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: isOn ? AppColors.accent.withOpacity(0.15) : AppColors.surface2,
            ),
            child: Center(child: Text(device.icon, style: const TextStyle(fontSize: 20))),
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
                  device.ip,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textSecondary),
            onPressed: () => _showDeviceOptions(context, ref),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          isLoading
              ? const SizedBox(
                  width: 28, height: 28,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.amber),
                )
              : GestureDetector(
                  onTap: () {
                    final d = ref.read(devicesProvider).devices.firstWhere((d) => d.id == device.id);
                    ref.read(devicesProvider.notifier).toggleDevice(d);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 44, height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isOn ? AppColors.amber : AppColors.border,
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        width: 18, height: 18,
                        margin: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  void _showDeviceOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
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
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            Text(
              '${device.icon} ${device.name}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            if (allRooms.length > 1)
              _OptionTile(
                icon: Icons.drive_file_move_outlined,
                label: l10n.moveToAnotherRoom,
                color: AppColors.accent,
                onTap: () {
                  Navigator.pop(context);
                  _showMoveToRoom(context, ref);
                },
              ),
            _OptionTile(
              icon: Icons.remove_circle_outline,
              label: l10n.removeFromRoom,
              color: AppColors.red,
              onTap: () async {
                Navigator.pop(context);
                await ref.read(roomsProvider.notifier).removeDeviceFromRoom(device.id, room.id);
                await ref.read(devicesProvider.notifier).updateDeviceRoom(device, '');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMoveToRoom(BuildContext context, WidgetRef ref) {
    final otherRooms = allRooms.where((r) => r.id != room.id).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RoomPickerSheet(
        rooms: otherRooms,
        device: device,
        onSelect: (targetRoom) async {
          await ref.read(roomsProvider.notifier).moveDevice(device.id, targetRoom.id);
          await ref.read(devicesProvider.notifier).updateDeviceRoom(device, targetRoom.name);
        },
      ),
    );
  }
}

// ─── Device Row (for unassigned list) ───────────────────────────
class _DeviceRow extends ConsumerWidget {
  final Device device;
  final bool showAssign;
  final VoidCallback? onAssign;

  const _DeviceRow({required this.device, this.showAssign = true, this.onAssign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isOn = ref.watch(devicesProvider).devices
        .firstWhere((d) => d.id == device.id, orElse: () => device)
        .isOn;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.surface,
        border: Border.all(color: isOn ? AppColors.accent.withOpacity(0.25) : AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.drag_indicator, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(device.icon, style: const TextStyle(fontSize: 20)),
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
                  isOn ? l10n.deviceOn : l10n.deviceOff,
                  style: TextStyle(
                    fontSize: 11,
                    color: isOn ? AppColors.accent : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (showAssign && onAssign != null)
            TextButton(
              onPressed: onAssign,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(l10n.assignRoom, style: const TextStyle(fontSize: 11)),
            ),
        ],
      ),
    );
  }
}

// ─── Room Form Sheet (Add/Edit) ──────────────────────────────────
class _RoomFormSheet extends StatefulWidget {
  final Room? editing;
  final Future<void> Function(String name, String icon, int colorValue) onSave;

  const _RoomFormSheet({this.editing, required this.onSave});

  @override
  State<_RoomFormSheet> createState() => _RoomFormSheetState();
}

class _RoomFormSheetState extends State<_RoomFormSheet> {
  late final TextEditingController _nameCtrl;
  late String _selectedIcon;
  late int _selectedColor;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.editing?.name ?? '');
    _selectedIcon = widget.editing?.icon ?? kRoomIcons.first;
    _selectedColor = widget.editing?.colorValue ?? kRoomColors.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.editing != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isEdit ? l10n.editRoom : l10n.addRoom,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),

          Text(l10n.roomNameLabel, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            style: const TextStyle(color: AppColors.text),
            decoration: InputDecoration(
              hintText: l10n.roomNameHint,
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.surface2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              prefixText: '$_selectedIcon  ',
              prefixStyle: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 20),

          Text(l10n.iconLabel, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kRoomIcons.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final icon = kRoomIcons[i];
                final selected = icon == _selectedIcon;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: selected ? Color(_selectedColor).withOpacity(0.2) : AppColors.surface2,
                      border: Border.all(
                        color: selected ? Color(_selectedColor) : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(child: Text(icon, style: const TextStyle(fontSize: 20))),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          Text(l10n.colorLabel, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kRoomColors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = kRoomColors[i];
                final selected = c == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(c),
                      border: Border.all(
                        color: selected ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: selected
                          ? [BoxShadow(color: Color(c).withOpacity(0.5), blurRadius: 8)]
                          : [],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(_selectedColor),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      isEdit ? l10n.saveChanges : l10n.createRoom,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    await widget.onSave(name, _selectedIcon, _selectedColor);
    if (mounted) Navigator.pop(context);
  }
}

// ─── Room Picker Sheet ───────────────────────────────────────────
class _RoomPickerSheet extends StatelessWidget {
  final List<Room> rooms;
  final Device device;
  final Future<void> Function(Room) onSelect;

  const _RoomPickerSheet({
    required this.rooms,
    required this.device,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.moveDeviceTo(device.name),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          ...rooms.map((room) {
            final color = Color(room.colorValue);
            return GestureDetector(
              onTap: () async {
                await onSelect(room);
                if (context.mounted) Navigator.pop(context);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: color.withOpacity(0.1),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Text(room.icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Text(room.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Icon(Icons.arrow_forward_ios, size: 14, color: color),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Shared Widgets ──────────────────────────────────────────────
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OptionTile({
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
            Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _EmptyRoomState extends StatelessWidget {
  final Color color;
  final AppLocalizations l10n;
  const _EmptyRoomState({required this.color, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: const Center(child: Text('📦', style: TextStyle(fontSize: 28))),
          ),
          const SizedBox(height: 16),
          Text(l10n.noDevicesInThisRoom, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
