import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/constants/app_colors.dart';
import '../../core/notifications/notification_service.dart';
import '../../l10n/app_localizations.dart';
import '../../models/device.dart';
import '../../models/command_log.dart';
import '../../models/room.dart';
import '../../shared/providers.dart';
import '../../shared/weather_providers.dart';
import '../../widgets/device_statistics_card.dart';
import '../../widgets/quick_actions_bar.dart';
import '../pairing/pairing_screen.dart';
import '../voice/voice_screen.dart';
import '../settings/settings_screen.dart';
import '../rooms/rooms_screen.dart';
import '../scenes/scenes_screen.dart';
import '../scenes/create_scene_screen.dart';
import '../schedules/schedules_screen.dart';
import '../../screens/floor_plan_screen.dart';
import '../../widgets/app_background.dart';
import '../../widgets/eva_orb.dart';
import 'device_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pages = [
      const _HomeTab(),
      const PairingScreen(),
      const VoiceScreen(),
      const SchedulesScreen(showBackButton: false),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: _FloatingNavBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          l10n: l10n,
        ),
      ),
    );
  }
}

// ─── Floating Nav Bar ─────────────────────────────────────────────
class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final AppLocalizations l10n;

  const _FloatingNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 74,
          decoration: BoxDecoration(
            color: const Color(0xD90E1117),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _navItem(0, Icons.home_rounded, Icons.home_outlined, l10n.navHome),
              _navItem(1, Icons.add_circle_rounded, Icons.add_circle_outline, l10n.addDevice),
              _centerVoiceButton(),
              _navItem(3, Icons.schedule_rounded, Icons.schedule_outlined, l10n.navSchedules),
              _navItem(4, Icons.settings_rounded, Icons.settings_outlined, l10n.navSettings),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                color: isActive ? AppColors.accent : Colors.transparent,
                boxShadow: isActive
                    ? [BoxShadow(color: AppColors.accent, blurRadius: 8)]
                    : null,
              ),
            ),
            const SizedBox(height: 4),
            Icon(
              isActive ? activeIcon : inactiveIcon,
              size: 22,
              color: isActive ? Colors.white : const Color(0xFF6A7484),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? Colors.white : const Color(0xFF6A7484),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centerVoiceButton() {
    final isActive = currentIndex == 2;
    return GestureDetector(
      onTap: () => onTap(2),
      child: Transform.translate(
        offset: Offset(0, isActive ? -12 : -6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isActive
                  ? const [Color(0xFF5EB6FF), Color(0xFF2F86D9)]
                  : const [Color(0xB35EB6FF), Color(0xB32F86D9)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5EB6FF).withOpacity(0.5),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 2),
          ),
          child: const Icon(
            Icons.auto_awesome,
            size: 22,
            color: Color(0xFF0A0E15),
          ),
        ),
      ),
    );
  }
}

// ─── Home Tab ─────────────────────────────────────────────────────
class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab();

  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab> {
  String? _filterRoomId;

  void _showNotifCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _NotifCenterSheet(),
    );
  }

  String _greeting(BuildContext context) {
    final h = DateTime.now().hour;
    final l10n = AppLocalizations.of(context)!;
    if (h < 12) return l10n.greetingMorning;
    if (h < 17) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final deviceState = ref.watch(devicesProvider);
    final rooms = ref.watch(roomsProvider);
    final scenesState = ref.watch(scenesProvider);
    final logs = ref.watch(logsProvider);
    final isGridView = ref.watch(isGridViewProvider);
    final userName = ref.watch(userNameProvider);
    // Eagerly initialize the scheduler so its timer starts on app launch,
    // not only when the user navigates to the Automations screen.
    ref.watch(schedulesProvider);
    final List<Device> allDevices = deviceState.devices;
    final List<Device> favorites = allDevices.where((d) => d.isFavorite).toList();
    final List<Device> devices = _buildFilteredDevices(allDevices, rooms);

    return AppBackground(
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(devicesProvider.notifier).refreshStatus();
            ref.read(logsProvider.notifier).refresh();
            ref.invalidate(outsideTempProvider);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.refreshedMessage),
                backgroundColor: AppColors.green,
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
          color: AppColors.accent,
          backgroundColor: AppColors.surface,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Greeting row ────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.green,
                                    boxShadow: [
                                      BoxShadow(color: AppColors.green, blurRadius: 10),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.dashboardConnected,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF9AA3B2),
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${_greeting(context)} 👋',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF9AA3B2),
                                letterSpacing: -0.1,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userName.isEmpty ? 'EVA Smart' : userName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: -0.4,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          _BellButton(
                            onTap: () => _showNotifCenter(context),
                          ),
                          const SizedBox(width: 10),
                          _AvatarButton(
                            name: userName.isEmpty ? 'E' : userName[0].toUpperCase(),
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── EVA Status Card ──────────────────────────
              SliverToBoxAdapter(
                child: _EvaStatusCard(
                  onlineCount: allDevices.where((d) => d.isOn).length,
                  totalCount: allDevices.length,
                ),
              ),

              // ── Quick Scenes (2×2) ───────────────────────
              if (scenesState.scenes.isNotEmpty)
                SliverToBoxAdapter(
                  child: _ScenesQuickRow(
                    scenes: scenesState.scenes,
                    onViewAll: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScenesScreen()),
                    ),
                  ),
                ),

              // ── Rooms Section ────────────────────────────
              SliverToBoxAdapter(
                child: _RoomsSection(rooms: rooms, allDevices: allDevices),
              ),

              // ── Camera Strip ─────────────────────────────
              const SliverToBoxAdapter(
                child: _CameraSection(),
              ),

              // ── Statistics card ──────────────────────
              if (allDevices.isNotEmpty)
                SliverToBoxAdapter(
                  child: DeviceStatisticsCard(
                    total: allDevices.length,
                    online: allDevices.where((d) => d.isOn).length,
                    offline: allDevices.where((d) => !d.isOn).length,
                  ),
                ),

              // ── Quick Actions ────────────────────────
              if (allDevices.isNotEmpty)
                SliverToBoxAdapter(
                  child: QuickActionsBar(
                    onAddDevice: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PairingScreen()),
                    ),
                  ),
                ),

              // ── Room filter chips ────────────────────
              if (rooms.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      children: [
                        _RoomChip(
                          label: l10n.allRoomsFilter,
                          selected: _filterRoomId == null,
                          onTap: () =>
                              setState(() => _filterRoomId = null),
                        ),
                        ...rooms.map((room) => _RoomChip(
                              label: '${room.icon} ${room.name}',
                              color: Color(room.colorValue),
                              selected: _filterRoomId == room.id,
                              onTap: () =>
                                  setState(() => _filterRoomId = room.id),
                            )),
                        _RoomChip(
                          label: l10n.unassignedFilter,
                          selected: _filterRoomId == '',
                          onTap: () =>
                              setState(() => _filterRoomId = ''),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Favorites ────────────────────────────
              if (favorites.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                        child: Text(
                          l10n.favoritesSection,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: favorites.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) =>
                              _FavoriteMiniCard(device: favorites[i]),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Devices section label ────────────────
              if (allDevices.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Row(
                      children: [
                        Text(
                          l10n.devicesSection,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_filterRoomId != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            _filterLabel(rooms),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (allDevices.isNotEmpty)
                          GestureDetector(
                            onTap: () =>
                                ref.read(isGridViewProvider.notifier).toggle(),
                            child: Icon(
                              isGridView
                                  ? Icons.view_list_outlined
                                  : Icons.grid_view_outlined,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const FloorPlanScreen()),
                          ),
                          child: const Icon(Icons.map_outlined,
                              size: 18, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Devices Grid or List ─────────────────
              allDevices.isEmpty
                  ? SliverFillRemaining(child: _EmptyState())
                  : devices.isEmpty
                      ? SliverFillRemaining(
                          child: _FilteredEmptyState(
                              filterRoomId: _filterRoomId,
                              rooms: rooms),
                        )
                      : isGridView
                          ? SliverPadding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              sliver: SliverGrid(
                                delegate: SliverChildBuilderDelegate(
                                  (_, i) => DeviceCard(device: devices[i]),
                                  childCount: devices.length,
                                ),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.82,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                              ),
                            )
                          : SliverPadding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (_, i) =>
                                      DeviceListTile(device: devices[i]),
                                  childCount: devices.length,
                                ),
                              ),
                            ),

              // ── Recent Activity ──────────────────────
              if (logs.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                        child: Text(
                          l10n.recentActivitySection,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        margin:
                            const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            for (int i = 0;
                                i < logs.length && i < 10;
                                i++) ...[
                              _ActivityItem(log: logs[i]),
                              if (i < logs.length - 1 && i < 9)
                                Divider(
                                    height: 1,
                                    color: AppColors.border,
                                    indent: 58),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  List<Device> _buildFilteredDevices(
      List<Device> allDevices, List<Room> rooms) {
    if (_filterRoomId == null) return allDevices;
    if (_filterRoomId == '') {
      final assignedIds = rooms.expand((r) => r.deviceIds).toSet();
      return allDevices.where((d) => !assignedIds.contains(d.id)).toList();
    }
    final idx = rooms.indexWhere((r) => r.id == _filterRoomId);
    if (idx == -1) return [];
    final room = rooms[idx];
    return allDevices.where((d) => room.deviceIds.contains(d.id)).toList();
  }

  String _filterLabel(List<Room> rooms) {
    if (_filterRoomId == '') {
      return AppLocalizations.of(context)!.unassignedFilter;
    }
    try {
      final room = rooms.firstWhere((r) => r.id == _filterRoomId);
      return '${room.icon} ${room.name}';
    } catch (_) {
      return '';
    }
  }
}

// ─── Bell Button ──────────────────────────────────────────────────
// ─── Notification Center Sheet ────────────────────────────────────
class _NotifCenterSheet extends StatefulWidget {
  const _NotifCenterSheet();

  @override
  State<_NotifCenterSheet> createState() => _NotifCenterSheetState();
}

class _NotifCenterSheetState extends State<_NotifCenterSheet> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notifs = NotificationService.instance.recentNotifications;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          decoration: BoxDecoration(
            color: const Color(0xF00E1117),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_outlined,
                        size: 20, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.notificationsSection,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (notifs.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          NotificationService.instance.clearAll();
                          setState(() {});
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.amber,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.notifClearAll,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(color: Colors.white10, height: 1),
              // List or empty state
              if (notifs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          size: 40, color: Colors.white.withOpacity(0.2)),
                      const SizedBox(height: 12),
                      Text(
                        l10n.notifEmpty,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.35),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shrinkWrap: true,
                    itemCount: notifs.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Colors.white10, height: 1, indent: 56),
                    itemBuilder: (context, i) {
                      final n = notifs[i];
                      final h = n.time.hour.toString().padLeft(2, '0');
                      final m = n.time.minute.toString().padLeft(2, '0');
                      return ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accent.withOpacity(0.12),
                          ),
                          child: const Icon(Icons.notifications_outlined,
                              size: 18, color: AppColors.accent),
                        ),
                        title: Text(
                          n.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Text(
                          n.body,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.55),
                          ),
                        ),
                        trailing: Text(
                          '$h:$m',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Bell Button ──────────────────────────────────────────────────
class _BellButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BellButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NotificationService.instance.notifCount,
      builder: (context, count, _) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.04),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(Icons.notifications_outlined,
                      size: 18, color: Color(0xFF9AA3B2)),
                ),
                if (count > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.amber,
                        boxShadow: [
                          BoxShadow(color: AppColors.amber, blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Avatar Button ────────────────────────────────────────────────
class _AvatarButton extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _AvatarButton({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.amber, Color(0xFFD97A3A)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.amber.withOpacity(0.3),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A0F06),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Rooms Section ────────────────────────────────────────────────
enum _IsoViewMode { house, grid }

class _RoomsSection extends StatefulWidget {
  final List<Room> rooms;
  final List<Device> allDevices;

  const _RoomsSection({required this.rooms, required this.allDevices});

  @override
  State<_RoomsSection> createState() => _RoomsSectionState();
}

class _RoomsSectionState extends State<_RoomsSection> {
  _IsoViewMode _viewMode = _IsoViewMode.house;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final rooms = widget.rooms.take(4).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.navRooms,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                if (!isAr) ...[
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)!.navRooms,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6A7484)),
                  ),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _viewMode =
                      _viewMode == _IsoViewMode.house
                          ? _IsoViewMode.grid
                          : _IsoViewMode.house),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: AppColors.accent.withOpacity(0.08),
                      border: Border.all(
                          color: AppColors.accent.withOpacity(0.22)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _viewMode == _IsoViewMode.house
                              ? Icons.grid_view_rounded
                              : Icons.view_in_ar_rounded,
                          size: 12,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _viewMode == _IsoViewMode.house
                              ? AppLocalizations.of(context)!.viewGridTooltip
                              : AppLocalizations.of(context)!.view3D,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_viewMode == _IsoViewMode.house)
            _InteractiveIsoHouse(
              allDevices: widget.allDevices,
              rooms: widget.rooms,
            )
          else if (rooms.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.0,
                ),
                itemCount: rooms.length,
                itemBuilder: (context, i) => _RoomCard(
                  room: rooms[i],
                  allDevices: widget.allDevices,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white.withOpacity(0.03),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🏠',
                        style: TextStyle(fontSize: 28)),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)!.noRoomsYet,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6A7484)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Room Card ────────────────────────────────────────────────────
class _RoomCard extends StatelessWidget {
  final Room room;
  final List<Device> allDevices;

  const _RoomCard({required this.room, required this.allDevices});

  @override
  Widget build(BuildContext context) {
    final roomDevices =
        allDevices.where((d) => room.deviceIds.contains(d.id)).toList();
    final onCount = roomDevices.where((d) => d.isOn).length;
    final isLit = onCount > 0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomDetailScreen(room: room),
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLit
                ? [
                    AppColors.amber.withOpacity(0.10),
                    const Color(0x8D141820),
                  ]
                : [
                    const Color(0x8D141820),
                    const Color(0x7A141820),
                  ],
          ),
          border: Border.all(
            color: isLit
                ? AppColors.amber.withOpacity(0.2)
                : AppColors.glassBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    color: isLit
                        ? AppColors.amber.withOpacity(0.18)
                        : Colors.white.withOpacity(0.04),
                  ),
                  child: Center(
                    child: Text(
                      room.icon,
                      style: TextStyle(
                        fontSize: 16,
                        color: isLit ? AppColors.amber : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: onCount > 0
                        ? AppColors.green.withOpacity(0.12)
                        : Colors.white.withOpacity(0.04),
                    border: Border.all(
                      color: onCount > 0
                          ? AppColors.green.withOpacity(0.22)
                          : AppColors.glassBorder,
                    ),
                  ),
                  child: Text(
                    onCount > 0
                        ? AppLocalizations.of(context)!.onCountBadge(onCount)
                        : AppLocalizations.of(context)!.roomStatusOff,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: onCount > 0
                          ? AppColors.green
                          : const Color(0xFF6A7484),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              room.name,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.roomDeviceCount(roomDevices.length),
              style: const TextStyle(
                  fontSize: 11, color: Color(0xFF9AA3B2)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Zone data ────────────────────────────────────────────────────
class _Zone {
  final String id;
  final double x, y, w, d;
  final String icon, label, labelAr;
  const _Zone(this.id, this.x, this.y, this.w, this.d, this.icon, this.label,
      this.labelAr);
}

// ─── Interactive Isometric House ──────────────────────────────────
class _InteractiveIsoHouse extends ConsumerStatefulWidget {
  final List<Device> allDevices;
  final List<Room> rooms;

  const _InteractiveIsoHouse(
      {required this.allDevices, required this.rooms});

  @override
  ConsumerState<_InteractiveIsoHouse> createState() =>
      _InteractiveIsoHouseState();
}

class _InteractiveIsoHouseState extends ConsumerState<_InteractiveIsoHouse>
    with SingleTickerProviderStateMixin {
  String? _selectedRoom;
  late AnimationController _glowCtrl;

  static const List<_Zone> _zones = [
    _Zone('living',  0,  0,  14, 10, '🛋️', 'Living Room', 'المعيشة'),
    _Zone('kitchen', 14, 0,  10, 6,  '🍳', 'Kitchen',     'المطبخ'),
    _Zone('bath',    14, 6,  10, 4,  '🚿', 'Bath',        'الحمام'),
    _Zone('bedroom', 0,  10, 10, 8,  '🛏️', 'Bedroom',     'غرفة النوم'),
    _Zone('balcony', 10, 10, 14, 8,  '🌿', 'Balcony',     'الشرفة'),
  ];

  static const Map<String, Offset> _shifts = {
    'living':  Offset(4, 2),
    'kitchen': Offset(-12, 7),
    'bath':    Offset(-14, -2),
    'bedroom': Offset(12, -10),
    'balcony': Offset(-5, -12),
  };

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  bool _isZoneLit(String zoneId) {
    final zone = _zones.firstWhere((z) => z.id == zoneId);
    for (final room in widget.rooms) {
      if (room.name.toLowerCase().contains(zone.label.split(' ')[0].toLowerCase())) {
        if (widget.allDevices
            .where((d) => room.deviceIds.contains(d.id))
            .any((d) => d.isOn)) return true;
      }
    }
    return false;
  }

  Room? _matchRoom(String zoneId) {
    final zone = _zones.firstWhere((z) => z.id == zoneId);
    try {
      return widget.rooms.firstWhere((r) =>
          r.name.toLowerCase().contains(zone.label.split(' ')[0].toLowerCase()));
    } catch (_) {
      return null;
    }
  }

  void _onTap(Offset localPos, Size canvasSize) {
    const double isoC = 0.866 * 14.0;
    const double isoS = 0.5 * 14.0;
    const double vbMinX = -218.0, vbMinY = -84.0, vbW = 509.0, vbH = 378.0;
    final scale = math.min(canvasSize.width / vbW, canvasSize.height / vbH) * 0.88;
    final ox = -vbMinX * scale + (canvasSize.width - vbW * scale) / 2;
    final oy = -vbMinY * scale + (canvasSize.height - vbH * scale) / 2 + 8;
    final cx = (localPos.dx - ox) / scale;
    final cy = (localPos.dy - oy) / scale;

    for (final zone in _zones.reversed) {
      final p0 = Offset((zone.x - zone.y) * isoC, (zone.x + zone.y) * isoS);
      final p1 = Offset((zone.x + zone.w - zone.y) * isoC, (zone.x + zone.w + zone.y) * isoS);
      final p2 = Offset((zone.x + zone.w - zone.y - zone.d) * isoC, (zone.x + zone.w + zone.y + zone.d) * isoS);
      final p3 = Offset((zone.x - zone.y - zone.d) * isoC, (zone.x + zone.y + zone.d) * isoS);
      if (_pointInPolygon(Offset(cx, cy), [p0, p1, p2, p3])) {
        setState(() {
          _selectedRoom = _selectedRoom == zone.id ? null : zone.id;
        });
        return;
      }
    }
    setState(() => _selectedRoom = null);
  }

  bool _pointInPolygon(Offset pt, List<Offset> poly) {
    bool inside = false;
    for (int i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      if ((poly[i].dy > pt.dy) != (poly[j].dy > pt.dy) &&
          pt.dx <
              (poly[j].dx - poly[i].dx) *
                      (pt.dy - poly[i].dy) /
                      (poly[j].dy - poly[i].dy) +
                  poly[i].dx) {
        inside = !inside;
      }
    }
    return inside;
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final shift =
        _selectedRoom != null ? (_shifts[_selectedRoom!] ?? Offset.zero) : Offset.zero;
    final panelVisible = _selectedRoom != null;

    return Container(
      height: 392,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1018), Color(0xFF080B10)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // House canvas
            AnimatedSlide(
              offset: Offset(shift.dx / 350.0, shift.dy / 392.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              child: AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => LayoutBuilder(
                  builder: (context, constraints) => GestureDetector(
                    onTapUp: (d) => _onTap(
                        d.localPosition,
                        Size(constraints.maxWidth,
                            constraints.maxHeight)),
                    child: CustomPaint(
                      painter: _IsoHousePainter(
                        selectedRoom: _selectedRoom,
                        glowAnim: _glowCtrl.value,
                        roomLit: {
                          for (final z in _zones) z.id: _isZoneLit(z.id)
                        },
                        zones: _zones,
                      ),
                      size: Size(
                          constraints.maxWidth, constraints.maxHeight),
                    ),
                  ),
                ),
              ),
            ),

            // Badges
            Positioned(
              top: 14,
              left: 14,
              child: Row(
                children: [
                  _houseBadge('LIVE · ISO', AppColors.green),
                  const SizedBox(width: 6),
                  _houseBadge('5 ZONES', AppColors.accent),
                ],
              ),
            ),

            // Bottom panel
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              bottom: panelVisible ? 0 : -90,
              left: 0,
              right: 0,
              child: panelVisible
                  ? _buildBottomPanel(isAr)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _houseBadge(String text, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withOpacity(0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  boxShadow: [BoxShadow(color: color, blurRadius: 4)],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                text,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel(bool isAr) {
    if (_selectedRoom == null) return const SizedBox.shrink();
    final zone = _zones.firstWhere((z) => z.id == _selectedRoom!);
    final label = isAr ? zone.labelAr : zone.label;
    final isLit = _isZoneLit(_selectedRoom!);
    final matchRoom = _matchRoom(_selectedRoom!);
    final roomDevices = matchRoom != null
        ? widget.allDevices
            .where((d) => matchRoom.deviceIds.contains(d.id))
            .toList()
        : <Device>[];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: const Color(0xCC080B10),
            border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.08))),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: isLit
                      ? AppColors.amber.withOpacity(0.18)
                      : Colors.white.withOpacity(0.06),
                ),
                child: Center(
                    child: Text(zone.icon,
                        style: const TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(
                      roomDevices.isEmpty
                          ? AppLocalizations.of(context)!.noDevicesConnected
                          : AppLocalizations.of(context)!.devicesActiveCount(
                              roomDevices.where((d) => d.isOn).length,
                              roomDevices.length,
                            ),
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF9AA3B2)),
                    ),
                  ],
                ),
              ),
              if (roomDevices.isEmpty)
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PairingScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.accent.withOpacity(0.12),
                      border: Border.all(
                          color: AppColors.accent.withOpacity(0.3)),
                    ),
                    child: Text(AppLocalizations.of(context)!.addDevice,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600)),
                  ),
                )
              else
                Row(
                  children: roomDevices
                      .take(3)
                      .map((d) => GestureDetector(
                            onTap: () => showDeviceDetails(context, d),
                            child: Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9),
                                color: d.isOn
                                    ? AppColors.amber.withOpacity(0.18)
                                    : Colors.white.withOpacity(0.06),
                                border: Border.all(
                                  color: d.isOn
                                      ? AppColors.amber.withOpacity(0.4)
                                      : Colors.white.withOpacity(0.08),
                                ),
                              ),
                              child: Text(d.icon,
                                  style: const TextStyle(fontSize: 14)),
                            ),
                          ))
                      .toList(),
                ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _selectedRoom = null),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                  child: const Icon(Icons.close,
                      size: 14, color: Color(0xFF9AA3B2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Iso House Painter ────────────────────────────────────────────
class _IsoHousePainter extends CustomPainter {
  final String? selectedRoom;
  final double glowAnim;
  final Map<String, bool> roomLit;
  final List<_Zone> zones;

  // iso constants: unit=14, isoC=cos30°, isoS=sin30°
  static const double _c = 0.866 * 14.0;
  static const double _s = 0.5 * 14.0;
  static const double _wallU = 14.0;
  static const double _wallH = 2.6;

  // ViewBox: minX=-218, minY=-84, w=509, h=378
  static const double _vbMinX = -218.0;
  static const double _vbMinY = -84.0;
  static const double _vbW = 509.0;
  static const double _vbH = 378.0;

  _IsoHousePainter({
    required this.selectedRoom,
    required this.glowAnim,
    required this.roomLit,
    required this.zones,
  });

  Offset _iso(double x, double y, [double z = 0]) =>
      Offset((x - y) * _c, (x + y) * _s - z * _wallU);

  void _applyTransform(Canvas canvas, Size size) {
    final scale = math.min(size.width / _vbW, size.height / _vbH) * 0.88;
    final ox = -_vbMinX * scale + (size.width - _vbW * scale) / 2;
    final oy = -_vbMinY * scale + (size.height - _vbH * scale) / 2 + 8;
    canvas.translate(ox, oy);
    canvas.scale(scale);
  }

  // Floor colors from house.jsx — warm wood/stone/tile tones
  static const Map<String, Color> _floorColors = {
    'living':  Color(0xFFa98a64),
    'kitchen': Color(0xFFcdd2da),
    'bath':    Color(0xFF7d97a8),
    'bedroom': Color(0xFF8a7058),
    'balcony': Color(0xFF3a4050),
  };
  static const Map<String, Color> _floorColorsAlt = {
    'living':  Color(0xFF9b7b56),
    'kitchen': Color(0xFFbac0c9),
    'bath':    Color(0xFF6f8898),
    'bedroom': Color(0xFF7c6249),
    'balcony': Color(0xFF333845),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _applyTransform(canvas, size);
    _drawFloors(canvas);
    _drawShell(canvas);
    _drawFurniture(canvas);
    _drawGlows(canvas);
    _drawCeilingLights(canvas);
    _drawLabels(canvas);
    canvas.restore();
  }

  void _drawFloors(Canvas canvas) {
    final sorted = [...zones]..sort((a, b) => (a.x + a.y).compareTo(b.x + b.y));
    for (final zone in sorted) {
      final isSelected = selectedRoom == zone.id;
      final isLit = roomLit[zone.id] ?? false;
      final base = _floorColors[zone.id] ?? const Color(0xFF9b8b7a);
      final alt = _floorColorsAlt[zone.id] ?? const Color(0xFF8a7a69);

      // Striped wood/tile planks at 0.8-unit intervals in y
      const plankD = 0.8;
      int plankI = 0;
      double py = zone.y;
      while (py < zone.y + zone.d) {
        final ph = math.min(plankD, zone.y + zone.d - py);
        _drawTile(canvas, zone.x, py, zone.w, ph,
            plankI % 2 == 0 ? base : alt, stroke: true);
        py += ph;
        plankI++;
      }

      // Lighting/selection overlay
      if (isLit) {
        _drawTile(canvas, zone.x, zone.y, zone.w, zone.d,
            const Color(0x1AFFD28C));
      } else if (isSelected) {
        _drawTile(canvas, zone.x, zone.y, zone.w, zone.d,
            const Color(0x1F5EB6FF));
      } else {
        _drawTile(canvas, zone.x, zone.y, zone.w, zone.d,
            const Color(0x33000000));
      }

      // Selection highlight border
      if (isSelected) {
        final path = _floorPath(zone);
        canvas.drawPath(
            path,
            Paint()
              ..color = AppColors.amber.withOpacity(0.85)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8);
      }
    }
  }

  void _drawTile(Canvas canvas, double x, double y, double w, double d,
      Color color, {bool stroke = false}) {
    final path = Path()
      ..moveTo(_iso(x, y).dx, _iso(x, y).dy)
      ..lineTo(_iso(x + w, y).dx, _iso(x + w, y).dy)
      ..lineTo(_iso(x + w, y + d).dx, _iso(x + w, y + d).dy)
      ..lineTo(_iso(x, y + d).dx, _iso(x, y + d).dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    if (stroke) {
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.black.withOpacity(0.10)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5);
    }
  }

  Path _floorPath(_Zone z) {
    final p = Path()
      ..moveTo(_iso(z.x, z.y).dx, _iso(z.x, z.y).dy)
      ..lineTo(_iso(z.x + z.w, z.y).dx, _iso(z.x + z.w, z.y).dy)
      ..lineTo(_iso(z.x + z.w, z.y + z.d).dx, _iso(z.x + z.w, z.y + z.d).dy)
      ..lineTo(_iso(z.x, z.y + z.d).dx, _iso(z.x, z.y + z.d).dy)
      ..close();
    return p;
  }

  // Outer house shell + interior walls (back-walls visible from viewer's angle)
  void _drawShell(Canvas canvas) {
    const H = _wallH;
    const t = 0.3;
    // Back wall along x-axis: y=0, x=0..24
    _wallX(canvas, 0, 0, 24, H, t,
        fill: const Color(0xFF1f2330),
        top: const Color(0xFF2c313e),
        side: const Color(0xFF181b24));
    // Left wall along y-axis: x=0, y=0..18
    _wallY(canvas, 0, 0, 18, H, t,
        fill: const Color(0xFF1a1e29),
        top: const Color(0xFF2c313e),
        side: const Color(0xFF13161e));
    // Interior: kitchen/bath from living (x=14, y=0..10) — transparent fill, top edge visible
    _wallY(canvas, 13.85, 0, 10, H * 0.95, t,
        fill: Colors.transparent,
        top: const Color(0xFF2c313e),
        side: const Color(0xFF181b24));
    // Interior: kitchen/bath split (y=6, x=14..24)
    _wallX(canvas, 14, 5.85, 10, H * 0.95, t,
        fill: Colors.transparent,
        top: const Color(0xFF2c313e),
        side: const Color(0xFF181b24));
    // Interior: living/bedroom split (y=10, x=0..10)
    _wallX(canvas, 0, 9.85, 10, H * 0.95, t,
        fill: Colors.transparent,
        top: const Color(0xFF2c313e),
        side: const Color(0xFF181b24));
    // Interior: bedroom/balcony (x=10, y=10..18)
    _wallY(canvas, 9.85, 10, 8, H * 0.95, t,
        fill: Colors.transparent,
        top: const Color(0xFF2c313e),
        side: const Color(0xFF181b24));
  }

  void _wallX(Canvas canvas, double x, double y, double w, double h, double t,
      {required Color fill, required Color top, required Color side}) {
    // Front face at y+t
    _drawQuad(canvas, _iso(x, y + t, 0), _iso(x + w, y + t, 0),
        _iso(x + w, y + t, h), _iso(x, y + t, h), fill);
    // Right cap at x+w
    _drawQuad(canvas, _iso(x + w, y, 0), _iso(x + w, y + t, 0),
        _iso(x + w, y + t, h), _iso(x + w, y, h), side);
    // Top face
    _drawQuad(canvas, _iso(x, y, h), _iso(x + w, y, h),
        _iso(x + w, y + t, h), _iso(x, y + t, h), top);
  }

  void _wallY(Canvas canvas, double x, double y, double d, double h, double t,
      {required Color fill, required Color top, required Color side}) {
    // Right-facing face at x+t
    _drawQuad(canvas, _iso(x + t, y, 0), _iso(x + t, y + d, 0),
        _iso(x + t, y + d, h), _iso(x + t, y, h), fill);
    // End cap at y+d
    _drawQuad(canvas, _iso(x, y + d, 0), _iso(x + t, y + d, 0),
        _iso(x + t, y + d, h), _iso(x, y + d, h), side);
    // Top face
    _drawQuad(canvas, _iso(x, y, h), _iso(x, y + d, h),
        _iso(x + t, y + d, h), _iso(x + t, y, h), top);
  }

  void _drawQuad(Canvas canvas, Offset a, Offset b, Offset c, Offset d,
      Color color) {
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(d.dx, d.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    if (color.alpha > 0) {
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.white.withOpacity(0.04)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5);
    }
  }

  void _drawGlows(Canvas canvas) {
    for (final zone in zones) {
      final isLit = roomLit[zone.id] ?? false;
      final isSelected = selectedRoom == zone.id;
      if (!isLit && !isSelected) continue;

      final cx = zone.x + zone.w / 2;
      final cy = zone.y + zone.d / 2;
      final center = _iso(cx, cy);
      final radius = (zone.w + zone.d) * 5.5;
      final color = isLit ? AppColors.amber : AppColors.accent;
      final alpha = isLit ? 0.13 + glowAnim * 0.08 : 0.07 + glowAnim * 0.04;

      canvas.drawCircle(
          center,
          radius,
          Paint()
            ..shader = RadialGradient(
              colors: [color.withOpacity(alpha), Colors.transparent],
            ).createShader(
                Rect.fromCircle(center: center, radius: radius)));
    }
  }

  void _drawFurniture(Canvas canvas) {
    final kLiving = roomLit['living'] ?? false;

    // ── KITCHEN (back corner — draw first) ──────────────────────
    // L-shaped counter along back wall and right wall
    _box(canvas, 14.4, 0.4, 9.2, 1.2, 0.95,
        const Color(0xFFcfd2d8), const Color(0xFF3a4050), const Color(0xFF2a2f3c));
    _box(canvas, 22.4, 1.6, 1.2, 4.0, 0.95,
        const Color(0xFFcfd2d8), const Color(0xFF3a4050), const Color(0xFF2a2f3c));
    // Stove
    _box(canvas, 17.0, 0.5, 1.6, 1.6, 0.95,
        const Color(0xFF1a1d24), const Color(0xFF2a2f3c), const Color(0xFF1f232c));
    // Fridge (tall, light color)
    _box(canvas, 14.6, 0.5, 1.4, 1.4, 2.4,
        const Color(0xFFe0e3e8), const Color(0xFFcdd1d8), const Color(0xFFa8acb3));
    // Dining stools
    _cylinder(canvas, 16.0, 3.5, 0.4, 0.7,
        const Color(0xFF2a2f3a), const Color(0xFF1f232c));
    _cylinder(canvas, 17.5, 3.5, 0.4, 0.7,
        const Color(0xFF2a2f3a), const Color(0xFF1f232c));

    // ── BATHROOM ────────────────────────────────────────────────
    // Shower floor tile (light blue tint)
    _drawTile(canvas, 14.5, 6.4, 2.5, 3.2, const Color(0x1A7FD6FF), stroke: true);
    // Toilet — base + tank
    _box(canvas, 17.6, 8.2, 0.9, 1.4, 0.45,
        const Color(0xFFf0f0f3), const Color(0xFFd4d4d8), const Color(0xFFb8b8bc));
    _box(canvas, 17.6, 8.2, 0.9, 0.4, 1.0,
        const Color(0xFFf0f0f3), const Color(0xFFd4d4d8), const Color(0xFFb8b8bc));
    // Sink counter
    _box(canvas, 19.5, 6.4, 1.6, 1.0, 0.85,
        const Color(0xFFcfd2d8), const Color(0xFF9aa0aa), const Color(0xFF777d87));

    // ── LIVING ROOM ─────────────────────────────────────────────
    // Rug
    _drawTile(canvas, 3, 3, 8, 5, const Color(0xCC5d4a38));
    // TV stand
    _box(canvas, 9.0, 1.0, 3.2, 0.6, 0.4,
        const Color(0xFF1a1d24), const Color(0xFF13151a), const Color(0xFF0d0f13));
    // TV screen (above stand)
    _box(canvas, 9.6, 1.15, 2.0, 0.15, 1.3,
        const Color(0xFF0a0a0c),
        kLiving ? const Color(0xFF1a3a55) : const Color(0xFF0a0a0c),
        const Color(0xFF08080a),
        z: 0.4);
    // Sofa base
    _box(canvas, 1.5, 4.5, 5.0, 1.6, 0.5,
        const Color(0xFF3d4a5c), const Color(0xFF2f3a48), const Color(0xFF28323e));
    // Sofa backrest
    _box(canvas, 1.5, 6.1, 5.0, 0.4, 1.4,
        const Color(0xFF2f3a48), const Color(0xFF262e38), const Color(0xFF1f2630));
    // Sofa cushions (3 across, on seat)
    _box(canvas, 1.7, 4.7, 1.4, 1.2, 0.3,
        const Color(0xFF4a5a70), const Color(0xFF3a4658), const Color(0xFF303a48), z: 0.5);
    _box(canvas, 3.3, 4.7, 1.4, 1.2, 0.3,
        const Color(0xFF4a5a70), const Color(0xFF3a4658), const Color(0xFF303a48), z: 0.5);
    _box(canvas, 4.9, 4.7, 1.4, 1.2, 0.3,
        const Color(0xFF4a5a70), const Color(0xFF3a4658), const Color(0xFF303a48), z: 0.5);
    // Coffee table
    _box(canvas, 4.0, 5.5, 2.2, 1.2, 0.5,
        const Color(0xFF9b8265), const Color(0xFF7a6650), const Color(0xFF5d4d3c));
    // Corner lamp (cylinder)
    _cylinder(canvas, 1.2, 1.2, 0.18, 0.85,
        const Color(0xFFffd07a), kLiving ? const Color(0xFFffe9b8) : const Color(0xFF3a3a3a));
    // Small plant (cylinder)
    _cylinder(canvas, 12.5, 8.5, 0.4, 1.0,
        const Color(0xFF3e6b4a), const Color(0xFF2a4a32));

    // ── BEDROOM ─────────────────────────────────────────────────
    final kBedroom = roomLit['bedroom'] ?? false;
    // Rug
    _drawTile(canvas, 1.0, 11.5, 8.0, 6.0, const Color(0xCC4a3d2e));
    // Bed frame
    _box(canvas, 3.4, 12.0, 3.2, 4.4, 0.4,
        const Color(0xFF2a2e38), const Color(0xFF1f232c), const Color(0xFF181b22));
    // Headboard (tall, front of bed at y=12)
    _box(canvas, 3.4, 12.0, 3.2, 0.3, 1.5,
        const Color(0xFF3a4050), const Color(0xFF2a2f3c), const Color(0xFF222632));
    // Mattress
    _box(canvas, 3.55, 12.5, 2.9, 3.7, 0.35,
        const Color(0xFFe8e4dc), const Color(0xFFcfcbc3), const Color(0xFFb8b4ac), z: 0.4);
    // Pillows
    _box(canvas, 3.7, 12.7, 1.2, 0.6, 0.18,
        const Color(0xFFf6f3ec), const Color(0xFFdad7d0), const Color(0xFFc2bfb8), z: 0.75);
    _box(canvas, 5.1, 12.7, 1.2, 0.6, 0.18,
        const Color(0xFFf6f3ec), const Color(0xFFdad7d0), const Color(0xFFc2bfb8), z: 0.75);
    // Duvet
    _box(canvas, 3.55, 13.6, 2.9, 2.6, 0.12,
        const Color(0xFF5a6478), const Color(0xFF48506a), const Color(0xFF3b4258), z: 0.75);
    // Nightstands
    _box(canvas, 2.0, 12.0, 1.2, 1.2, 0.9,
        const Color(0xFF7a6650), const Color(0xFF5d4d3c), const Color(0xFF46392c));
    _box(canvas, 6.8, 12.0, 1.2, 1.2, 0.9,
        const Color(0xFF7a6650), const Color(0xFF5d4d3c), const Color(0xFF46392c));
    // Bedside lamps
    _cylinder(canvas, 2.6, 12.5, 0.18, 0.85,
        kBedroom ? const Color(0xFFffe9b8) : const Color(0xFF3a3a3a),
        kBedroom ? const Color(0xFFffd07a) : const Color(0xFF2a2a2a));
    _cylinder(canvas, 7.4, 12.5, 0.18, 0.85,
        kBedroom ? const Color(0xFFffe9b8) : const Color(0xFF3a3a3a),
        kBedroom ? const Color(0xFFffd07a) : const Color(0xFF2a2a2a));
    // Wardrobe
    _box(canvas, 1.0, 16.6, 7.0, 1.0, 2.3,
        const Color(0xFF3a3027), const Color(0xFF2c241d), const Color(0xFF231d18));

    // ── BALCONY ─────────────────────────────────────────────────
    // Chairs (cylinders)
    _cylinder(canvas, 13.0, 13.0, 0.7, 0.8,
        const Color(0xFF5a6072), const Color(0xFF3e4252));
    _cylinder(canvas, 15.0, 13.0, 0.5, 0.45,
        const Color(0xFF3a3f4a), const Color(0xFF2a2f3a));
    _cylinder(canvas, 17.0, 13.0, 0.5, 0.45,
        const Color(0xFF3a3f4a), const Color(0xFF2a2f3a));
    // Planter box
    _box(canvas, 20.0, 11.0, 3.2, 1.0, 0.8,
        const Color(0xFF3e6b4a), const Color(0xFF2a2f3a), const Color(0xFF1f232c));
  }

  void _box(Canvas canvas, double x, double y, double w, double d, double h,
      Color topC, Color frontC, Color sideC, {double z = 0.0}) {
    // Top face at z+h
    _drawQuad(canvas,
        _iso(x, y, z + h), _iso(x + w, y, z + h),
        _iso(x + w, y + d, z + h), _iso(x, y + d, z + h), topC);
    // Front face at y+d from z to z+h
    _drawQuad(canvas,
        _iso(x, y + d, z), _iso(x + w, y + d, z),
        _iso(x + w, y + d, z + h), _iso(x, y + d, z + h), frontC);
    // Side face at x+w from z to z+h
    _drawQuad(canvas,
        _iso(x + w, y, z), _iso(x + w, y + d, z),
        _iso(x + w, y + d, z + h), _iso(x + w, y, z + h),
        Color.lerp(sideC, Colors.black, 0.20)!);
  }

  void _cylinder(Canvas canvas, double cx, double cy, double r, double h,
      Color topC, Color sideC) {
    // Approximate cylinder as isometric box
    _box(canvas, cx - r, cy - r, r * 2, r * 2, h, topC, sideC, sideC);
  }

  void _drawCeilingLights(Canvas canvas) {
    for (final zone in zones) {
      if (zone.id == 'balcony') continue;
      final isLit = roomLit[zone.id] ?? false;
      final cx = zone.x + zone.w / 2;
      final cy = zone.y + zone.d / 2;
      // Lights rendered at z=0 (floor level, as in house.jsx — open top view)
      final center = _iso(cx, cy, 0.0);

      if (isLit) {
        final ga = 0.25 + glowAnim * 0.20;
        // Outer warm glow
        canvas.drawCircle(
            center,
            28,
            Paint()
              ..color = const Color(0xFFFFC56B).withOpacity(ga * 0.18)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
        // Inner glow
        canvas.drawCircle(
            center,
            14,
            Paint()
              ..color = const Color(0xFFFFDD99).withOpacity(ga * 0.45)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        // Fixture dot
        canvas.drawCircle(
            center, 3.0, Paint()..color = const Color(0xFFFFF1D0));
      } else {
        canvas.drawCircle(
            center, 2.5, Paint()..color = Colors.white.withOpacity(0.15));
        canvas.drawCircle(
            center,
            2.5,
            Paint()
              ..color = const Color(0xFF3a3f4a)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8);
      }
    }
  }

  void _drawLabels(Canvas canvas) {
    for (final zone in zones) {
      final cx = zone.x + zone.w / 2;
      final cy = zone.y + zone.d / 2;
      final pos = _iso(cx, cy - 0.5);
      final isSelected = selectedRoom == zone.id;
      final isLit = roomLit[zone.id] ?? false;

      final textColor = isSelected
          ? AppColors.accent
          : isLit
              ? AppColors.amber
              : Colors.white.withOpacity(0.35);

      final tp = TextPainter(
        text: TextSpan(
          text: zone.label.toUpperCase(),
          style: TextStyle(
            fontSize: 7.5,
            fontWeight: FontWeight.w700,
            color: textColor,
            letterSpacing: 0.7,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_IsoHousePainter old) =>
      old.selectedRoom != selectedRoom ||
      old.glowAnim != glowAnim ||
      old.roomLit.toString() != roomLit.toString();
}

// ─── Camera Section ───────────────────────────────────────────────
class _CameraSection extends StatelessWidget {
  const _CameraSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final cameras = [
      (l10n.cameraFrontDoor, l10n.cameraNoSignal),
      (l10n.cameraLivingRoom, l10n.cameraNoSignal),
      (l10n.cameraGarage, l10n.cameraNoSignal),
      (l10n.cameraGarden, l10n.cameraNoSignal),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.camerasSection,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                if (isAr) ...[
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)!.camerasSubtitleAr,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6A7484)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: cameras.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _CameraCard(
                name: cameras[i].$1,
                status: cameras[i].$2,
                idx: i,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Camera Card ──────────────────────────────────────────────────
class _CameraCard extends StatelessWidget {
  final String name;
  final String status;
  final int idx;

  const _CameraCard(
      {required this.name, required this.status, required this.idx});

  @override
  Widget build(BuildContext context) {
    final tints = [
      const Color(0xFF1A2A3A),
      const Color(0xFF2A1A3A),
      const Color(0xFF1A3A2A),
      const Color(0xFF3A2A1A),
    ];
    final tint = tints[idx % 4];
    final icons = [
      Icons.door_front_door_outlined,
      Icons.weekend_outlined,
      Icons.local_parking_outlined,
      Icons.eco_outlined,
    ];

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PairingScreen()),
      ),
      child: Container(
      width: 160,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, const Color(0xFF0A0C12)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Center(
              child: Icon(
                icons[idx % 4],
                size: 42,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
            Positioned(
              top: 8,
              left: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF6A7484),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    status,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x99000000)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.cameraTapToConnect,
                      style: const TextStyle(
                          fontSize: 9, color: Color(0xFF9AA3B2)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

// ─── Metric Chip ─────────────────────────────────────────────────
class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withOpacity(0.04),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: tint),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF6A7484),
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Favorites mini card ──────────────────────────────────────────
class _FavoriteMiniCard extends ConsumerWidget {
  final Device device;
  const _FavoriteMiniCard({required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () => showDeviceDetails(context, device),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.surface,
          border: Border.all(
            color: device.isOn
                ? AppColors.deviceAccent(device.name).withOpacity(0.45)
                : AppColors.glassBorder,
            width: device.isOn ? 1.5 : 1,
          ),
          boxShadow: device.isOn
              ? [
                  BoxShadow(
                    color: AppColors.deviceAccent(device.name).withOpacity(0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(device.icon, style: const TextStyle(fontSize: 22)),
              const Spacer(),
              Text(
                device.name,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          device.isOn ? AppColors.green : AppColors.border,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    device.isOn ? l10n.deviceOn : l10n.deviceOff,
                    style: TextStyle(
                      fontSize: 9,
                      color: device.isOn
                          ? AppColors.green
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Activity item ────────────────────────────────────────────────
class _ActivityItem extends StatelessWidget {
  final CommandLog log;
  const _ActivityItem({required this.log});

  @override
  Widget build(BuildContext context) {
    final isOn = log.action == 'ON';
    final isVoice = log.action == 'VOICE';
    final locale = Localizations.localeOf(context).languageCode;
    final color = isVoice
        ? AppColors.purple
        : isOn
            ? AppColors.green
            : AppColors.red;

    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.12),
            ),
            child: Icon(
              isVoice
                  ? Icons.mic_rounded
                  : isOn
                      ? Icons.power_rounded
                      : Icons.power_off_rounded,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              log.deviceName,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            timeago.format(log.timestamp, locale: locale),
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ─── Scenes Quick Row ─────────────────────────────────────────────
class _ScenesQuickRow extends ConsumerStatefulWidget {
  final List<dynamic> scenes;
  final VoidCallback onViewAll;

  const _ScenesQuickRow({
    required this.scenes,
    required this.onViewAll,
  });

  @override
  ConsumerState<_ScenesQuickRow> createState() => _ScenesQuickRowState();
}

class _ScenesQuickRowState extends ConsumerState<_ScenesQuickRow> {
  final Set<String> _activeSceneIds = {};
  // deviceId → isOn before activation
  final Map<String, Map<String, bool>> _snapshots = {};

  Future<void> _toggle(dynamic scene) async {
    final sceneId = scene.id as String;
    final isActive = _activeSceneIds.contains(sceneId);

    if (isActive) {
      // Deactivate: restore snapshot
      final snapshot = _snapshots.remove(sceneId);
      if (snapshot != null) {
        final notifier = ref.read(devicesProvider.notifier);
        final allDevices = ref.read(devicesProvider).devices;
        for (final device in allDevices) {
          final prev = snapshot[device.id];
          if (prev != null && device.isOn != prev) {
            await notifier.toggleDevice(device);
          }
        }
        ref.read(devicesProvider.notifier).reloadFromHive();
      }
      if (mounted) setState(() => _activeSceneIds.remove(sceneId));
    } else {
      // Capture snapshot before executing
      final allDevices = ref.read(devicesProvider).devices;
      final snap = {for (final d in allDevices) d.id: d.isOn};

      final rooms = ref.read(roomsProvider);
      await ref
          .read(scenesProvider.notifier)
          .executeScene(scene, allDevices, rooms);
      ref.read(devicesProvider.notifier).reloadFromHive();

      if (mounted) {
        _snapshots[sceneId] = snap;
        setState(() => _activeSceneIds.add(sceneId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final executingId =
        ref.watch(scenesProvider.select((s) => s.executingSceneId));

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  l10n.scenesTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                if (!isAr) ...[
                  const SizedBox(width: 8),
                  Text(
                    l10n.quickScenes,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6A7484)),
                  ),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateSceneScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.accent.withOpacity(0.12),
                      border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add, size: 11, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(
                          l10n.newLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: widget.onViewAll,
                  child: Text(
                    l10n.viewAll,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF6A7484)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 68,
              ),
              itemCount: widget.scenes.length > 4 ? 4 : widget.scenes.length,
              itemBuilder: (_, i) {
                final scene = widget.scenes[i];
                final sceneId = scene.id as String;
                final isExec = executingId == sceneId;
                final isActive = _activeSceneIds.contains(sceneId);
                final color = Color(scene.colorValue as int);
                return _SceneHCard(
                  scene: scene,
                  isExecuting: isExec,
                  isActive: isActive,
                  color: color,
                  onTap: isExec ? null : () => _toggle(scene),
                  l10n: l10n,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Room Filter Chip ─────────────────────────────────────────────
class _RoomChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _RoomChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(left: 8),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? c.withOpacity(0.2)
              : AppColors.surface,
          border: Border.all(
            color: selected ? c : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight:
                selected ? FontWeight.w600 : FontWeight.normal,
            color:
                selected ? c : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ─── EVA Status Card ─────────────────────────────────────────────
class _EvaStatusCard extends ConsumerWidget {
  final int onlineCount;
  final int totalCount;

  const _EvaStatusCard({required this.onlineCount, required this.totalCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outsideAsync = ref.watch(outsideTempProvider);
    final offset = ref.watch(insideTempOffsetProvider);
    final outsideTemp = outsideAsync.valueOrNull;
    final outsideLabel = outsideTemp != null ? '${outsideTemp.round()}°' : '--°';
    final insideLabel = outsideTemp != null
        ? '${(outsideTemp + offset).toStringAsFixed(1)}°'
        : '--°';
    final l10n = AppLocalizations.of(context)!;
    final statusText = onlineCount == 0
        ? l10n.homeCalm
        : '$onlineCount ${l10n.devicePlural(onlineCount)} ${l10n.devicesWorkingNow}';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x1A5EB6FF), Color(0x8D141820)],
        ),
        border: Border.all(color: const Color(0x2E5EB6FF)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.07),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Glow blob behind content
          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Column(
            children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VoiceScreen()),
                ),
                child: const EvaOrb(size: 64, animate: true),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'EVA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF6A7484),
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text('·', style: TextStyle(color: Color(0xFF6A7484))),
                        const SizedBox(width: 6),
                        Text(
                          l10n.onlineLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.green,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 13, height: 1.4),
                        children: [
                          TextSpan(
                            text: statusText,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text: ' ${l10n.allSystemsNominal}',
                            style: const TextStyle(color: Color(0xFF9AA3B2)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VoiceScreen()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: Colors.white.withOpacity(0.06),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mic_outlined,
                                size: 11, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              l10n.talkToEva,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MetricChip(
                icon: Icons.thermostat_outlined,
                label: l10n.metricInside,
                value: insideLabel,
                tint: AppColors.amber,
              ),
              const SizedBox(width: 8),
              _MetricChip(
                icon: Icons.cloud_outlined,
                label: l10n.metricOutside,
                value: outsideLabel,
                tint: AppColors.accent,
              ),
              const SizedBox(width: 8),
              _MetricChip(
                icon: Icons.eco_outlined,
                label: l10n.metricAir,
                value: l10n.metricAirExcellent,
                tint: AppColors.green,
              ),
            ],
          ),
            ],
          ),
        ],
      ),
    );
  }

}

// ─── Scene Horizontal Card ────────────────────────────────────────
class _SceneHCard extends StatelessWidget {
  final dynamic scene;
  final bool isExecuting;
  final bool isActive;
  final Color color;
  final VoidCallback? onTap;
  final AppLocalizations l10n;

  const _SceneHCard({
    required this.scene,
    required this.isExecuting,
    required this.isActive,
    required this.color,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final highlight = isActive || isExecuting;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(highlight ? 0.28 : 0.12),
              const Color(0x8D141820),
            ],
          ),
          border: Border.all(
            color: color.withOpacity(highlight ? 0.65 : 0.22),
            width: highlight ? 1.5 : 1,
          ),
          boxShadow: isActive
              ? [BoxShadow(color: color.withOpacity(0.22), blurRadius: 12)]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: color.withOpacity(highlight ? 0.24 : 0.14),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(isActive ? 0.35 : 0.20),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isExecuting
                      ? SizedBox(
                          key: const ValueKey('loading'),
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: color),
                        )
                      : Text(
                          scene.icon as String,
                          key: const ValueKey('icon'),
                          style: const TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _sceneDisplayName(scene, l10n),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isExecuting
                        ? l10n.executingShort
                        : isActive
                            ? l10n.sceneOnTapDeactivate
                            : l10n.sceneTapActivate,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isActive ? color.withOpacity(0.85) : const Color(0xFF6A7484),
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? color : Colors.transparent,
                border: Border.all(
                  color: isActive ? color : color.withOpacity(0.35),
                  width: 1.5,
                ),
                boxShadow: isActive
                    ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 6)]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Returns the localized display name for built-in scenes; falls back to
  /// the stored name for custom scenes.
  String _sceneDisplayName(dynamic scene, AppLocalizations l10n) {
    if (scene.isBuiltIn as bool) {
      final mode =
          (scene.deviceActions as Map<String, String>)['__mode__'];
      return switch (mode) {
        'sleep'   => l10n.sceneSleepName,
        'morning' => l10n.sceneMorningName,
        'cinema'  => l10n.sceneCinemaName,
        'leaving' => l10n.sceneLeavingName,
        _         => scene.name as String,
      };
    }
    return scene.name as String;
  }
}

// ─── Empty States ─────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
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
              border: Border.all(
                  color: AppColors.accent.withOpacity(0.2)),
            ),
            child: const Center(
                child: Text('🏠',
                    style: TextStyle(fontSize: 36))),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.noDevicesYet,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addDeviceHint,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.accent.withOpacity(0.1),
              border: Border.all(
                  color: AppColors.accent.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add,
                    color: AppColors.accent, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.addDevice,
                  style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  final String? filterRoomId;
  final List<Room> rooms;

  const _FilteredEmptyState(
      {this.filterRoomId, required this.rooms});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String label = l10n.noDevicesInFilter;
    if (filterRoomId == '') {
      label = l10n.allDevicesAssigned;
    } else if (filterRoomId != null) {
      try {
        final room =
            rooms.firstWhere((r) => r.id == filterRoomId);
        label = l10n.noDevicesInRoom(room.name);
      } catch (_) {}
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📦',
              style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(label,
              style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
