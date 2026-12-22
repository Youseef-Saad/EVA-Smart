import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../widgets/app_background.dart';
import '../models/device.dart';
import '../models/room.dart';
import '../shared/providers.dart';
import '../features/rooms/rooms_screen.dart';

// ─── Floor Plan Screen ───────────────────────────────────────────
class FloorPlanScreen extends ConsumerStatefulWidget {
  const FloorPlanScreen({super.key});

  @override
  ConsumerState<FloorPlanScreen> createState() => _FloorPlanScreenState();
}

class _FloorPlanScreenState extends ConsumerState<FloorPlanScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(roomsProvider);
    final deviceState = ref.watch(devicesProvider);

    final onCount = deviceState.devices.where((d) => d.isOn).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, rooms.length, deviceState.devices.length, onCount),
            Expanded(
              child: rooms.isEmpty
                  ? _EmptyFloorPlan(onManage: () => Navigator.pop(context))
                  : _FloorPlanBody(
                      rooms: rooms,
                      allDevices: deviceState.devices,
                      entranceCtrl: _entranceCtrl,
                      onCount: onCount,
                      totalDevices: deviceState.devices.length,
                    ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, int roomCount, int deviceCount, int onCount) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            onPressed: () => Navigator.pop(context),
            color: AppColors.text,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          const Text('🏠', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.floorPlanTitle,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                Text(
                  l10n.floorPlanHeaderSubtitle(roomCount, onCount, deviceCount),
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: onCount > 0
                  ? AppColors.green.withOpacity(0.1)
                  : AppColors.surface,
              border: Border.all(
                color: onCount > 0
                    ? AppColors.green.withOpacity(0.4)
                    : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onCount > 0 ? AppColors.green : AppColors.textSecondary,
                    boxShadow: onCount > 0
                        ? [BoxShadow(color: AppColors.green, blurRadius: 4)]
                        : [],
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  l10n.liveIndicator,
                  style: TextStyle(
                    fontSize: 10,
                    color: onCount > 0 ? AppColors.green : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

// ─── Floor Plan Body (view + quick rooms panel) ───────────────────
class _FloorPlanBody extends StatelessWidget {
  final List<Room> rooms;
  final List<Device> allDevices;
  final AnimationController entranceCtrl;
  final int onCount;
  final int totalDevices;

  const _FloorPlanBody({
    required this.rooms,
    required this.allDevices,
    required this.entranceCtrl,
    required this.onCount,
    required this.totalDevices,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        // Interactive floor plan takes most of the space
        Expanded(
          flex: 6,
          child: _FloorPlanView(
            rooms: rooms,
            allDevices: allDevices,
            entranceCtrl: entranceCtrl,
          ),
        ),

        // Quick rooms panel (like mockup's glass "Quick rooms" section)
        Container(
          margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.surface,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              // Legend / header row
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                child: Row(
                  children: [
                    _LegendDot(
                        color: AppColors.accent, label: l10n.devicesOnLegend),
                    const SizedBox(width: 14),
                    _LegendDot(
                        color: AppColors.border, label: l10n.devicesOffLegend),
                    const Spacer(),
                    const Icon(Icons.pinch_outlined,
                        size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      l10n.pinchZoomHint,
                      style: const TextStyle(
                          fontSize: 9, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              // Quick rooms list
              ...rooms.take(4).map((room) {
                final roomDevices = allDevices
                    .where((d) => room.deviceIds.contains(d.id))
                    .toList();
                final activeCount = roomDevices.where((d) => d.isOn).length;
                final color = Color(room.colorValue);
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                        top: BorderSide(color: AppColors.border, width: 0.5)),
                  ),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => RoomDetailScreen(room: room)),
                    ),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              color: color.withOpacity(0.12),
                              border: Border.all(
                                  color: color.withOpacity(0.25)),
                            ),
                            child: Center(
                              child: Text(room.icon,
                                  style: const TextStyle(fontSize: 14)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              room.name,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (activeCount > 0) ...[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.green,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.green.withOpacity(0.6),
                                    blurRadius: 4,
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$activeCount ${l10n.devicesOnLegend}',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600),
                            ),
                          ] else
                            Text(
                              l10n.roomDeviceCount(roomDevices.length),
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary),
                            ),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right,
                              size: 14, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Floor Plan View ─────────────────────────────────────────────
class _FloorPlanView extends StatelessWidget {
  final List<Room> rooms;
  final List<Device> allDevices;
  final AnimationController entranceCtrl;

  const _FloorPlanView({
    required this.rooms,
    required this.allDevices,
    required this.entranceCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 0.6,
      maxScale: 4.0,
      boundaryMargin: const EdgeInsets.all(80),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: AspectRatio(
            aspectRatio: 1.4,
            child: LayoutBuilder(
              builder: (_, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final slots = _buildSlots(rooms.length, w, h);

                return Stack(
                  children: [
                    // House outer wall
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _HouseWallPainter(wallColor: AppColors.border),
                      ),
                    ),

                    // Room cards
                    for (int i = 0; i < rooms.length && i < slots.length; i++)
                      Positioned(
                        left: slots[i].left,
                        top: slots[i].top,
                        width: slots[i].width,
                        height: slots[i].height,
                        child: FadeTransition(
                          opacity: CurvedAnimation(
                            parent: entranceCtrl,
                            curve: Interval(
                              (i * 0.08).clamp(0.0, 0.7),
                              ((i * 0.08) + 0.5).clamp(0.0, 1.0),
                              curve: Curves.easeOut,
                            ),
                          ),
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.12),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: entranceCtrl,
                              curve: Interval(
                                (i * 0.08).clamp(0.0, 0.7),
                                ((i * 0.08) + 0.5).clamp(0.0, 1.0),
                                curve: Curves.easeOut,
                              ),
                            )),
                            child: _FloorRoomCard(
                              room: rooms[i],
                              devices: allDevices
                                  .where((d) => rooms[i].deviceIds.contains(d.id))
                                  .toList(),
                            ),
                          ),
                        ),
                      ),

                    // Entrance door indicator
                    Positioned(
                      bottom: 2,
                      left: w * 0.38,
                      child: Column(
                        children: [
                          Container(
                            width: w * 0.24,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '🚪',
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<_Slot> _buildSlots(int count, double w, double h) {
    const gap = 6.0;

    List<_FracSlot> fracs;
    switch (count) {
      case 1:
        fracs = [const _FracSlot(0.05, 0.05, 0.90, 0.88)];
        break;
      case 2:
        fracs = const [
          _FracSlot(0.0, 0.0, 0.50, 1.0),
          _FracSlot(0.5, 0.0, 0.50, 1.0),
        ];
        break;
      case 3:
        fracs = const [
          _FracSlot(0.0, 0.0, 0.55, 0.62),
          _FracSlot(0.55, 0.0, 0.45, 0.62),
          _FracSlot(0.0, 0.62, 1.0, 0.38),
        ];
        break;
      case 4:
        fracs = const [
          _FracSlot(0.0, 0.0, 0.50, 0.50),
          _FracSlot(0.5, 0.0, 0.50, 0.50),
          _FracSlot(0.0, 0.5, 0.50, 0.50),
          _FracSlot(0.5, 0.5, 0.50, 0.50),
        ];
        break;
      case 5:
        fracs = const [
          _FracSlot(0.0, 0.0, 0.55, 0.55),
          _FracSlot(0.55, 0.0, 0.45, 0.55),
          _FracSlot(0.0, 0.55, 0.34, 0.45),
          _FracSlot(0.34, 0.55, 0.33, 0.45),
          _FracSlot(0.67, 0.55, 0.33, 0.45),
        ];
        break;
      case 6:
        fracs = const [
          _FracSlot(0.0, 0.0, 0.34, 0.50),
          _FracSlot(0.34, 0.0, 0.33, 0.50),
          _FracSlot(0.67, 0.0, 0.33, 0.50),
          _FracSlot(0.0, 0.5, 0.34, 0.50),
          _FracSlot(0.34, 0.5, 0.33, 0.50),
          _FracSlot(0.67, 0.5, 0.33, 0.50),
        ];
        break;
      default:
        // 2-column grid, max 8 shown
        final n = count.clamp(0, 8);
        final cols = 2;
        final rows = (n / cols).ceil();
        final rH = 1.0 / rows;
        fracs = List.generate(n, (i) {
          final row = i ~/ cols;
          final col = i % cols;
          final isLastOdd = n.isOdd && i == n - 1;
          return _FracSlot(
            isLastOdd ? 0.0 : col * (1.0 / cols),
            row * rH,
            isLastOdd ? 1.0 : (1.0 / cols),
            rH,
          );
        });
    }

    return fracs.map((f) => _Slot(
      left: f.l * w + gap,
      top: f.t * h + gap,
      width: f.w * w - gap * 2,
      height: f.h * h - gap * 2,
    )).toList();
  }
}

// ─── Floor Room Card ──────────────────────────────────────────────
class _FloorRoomCard extends StatefulWidget {
  final Room room;
  final List<Device> devices;

  const _FloorRoomCard({required this.room, required this.devices});

  @override
  State<_FloorRoomCard> createState() => _FloorRoomCardState();
}

class _FloorRoomCardState extends State<_FloorRoomCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tapCtrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _tapCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final devices = widget.devices;
    final onCount = devices.where((d) => d.isOn).length;
    final color = Color(room.colorValue);
    final isActive = onCount > 0;

    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _tapCtrl.forward(),
        onTapUp: (_) {
          _tapCtrl.reverse();
          Future.delayed(const Duration(milliseconds: 100), () {
            if (context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RoomDetailScreen(room: room)),
              );
            }
          });
        },
        onTapCancel: () => _tapCtrl.reverse(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.glassBackground,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isActive
                  ? [color.withOpacity(0.20), color.withOpacity(0.06)]
                  : [AppColors.glassBackground, AppColors.glassBackground],
            ),
            border: Border.all(
              color: isActive ? color.withOpacity(0.60) : AppColors.glassBorder,
              width: isActive ? 1.5 : 1.0,
            ),
            boxShadow: isActive
                ? [BoxShadow(color: color.withOpacity(0.22), blurRadius: 12, offset: const Offset(0, 3))]
                : [BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 6)],
          ),
          padding: const EdgeInsets.all(9),
          child: LayoutBuilder(
            builder: (_, constraints) {
              final compact = constraints.maxHeight < 80;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon + status badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(room.icon, style: TextStyle(fontSize: compact ? 16 : 20)),
                      const Spacer(),
                      if (isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: color.withOpacity(0.2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5, height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                  boxShadow: [BoxShadow(color: color, blurRadius: 3)],
                                ),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '$onCount',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  const Spacer(),

                  // Room name
                  Text(
                    room.name,
                    style: TextStyle(
                      fontSize: compact ? 10 : 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Device count
                  if (!compact) ...[
                    Text(
                      AppLocalizations.of(context)!.roomDeviceCount(devices.length),
                      style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
                    ),

                    // Mini device icons
                    if (devices.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          for (final d in devices.take(4))
                            Padding(
                              padding: const EdgeInsets.only(left: 2),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: d.isOn
                                      ? color.withOpacity(0.25)
                                      : AppColors.surface2,
                                ),
                                child: Center(
                                  child: Text(
                                    d.icon,
                                    style: const TextStyle(fontSize: 8),
                                  ),
                                ),
                              ),
                            ),
                          if (devices.length > 4)
                            Padding(
                              padding: const EdgeInsets.only(left: 2),
                              child: Container(
                                width: 16, height: 16,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: AppColors.surface2,
                                ),
                                child: Center(
                                  child: Text(
                                    '+${devices.length - 4}',
                                    style: const TextStyle(
                                      fontSize: 7,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─── House Wall Painter ──────────────────────────────────────────
class _HouseWallPainter extends CustomPainter {
  final Color wallColor;
  _HouseWallPainter({required this.wallColor});

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = wallColor.withOpacity(0.9)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // Outer house wall with slight roof shape (pentagon-ish top)
    final path = Path()
      ..moveTo(size.width * 0.5, 2) // roof peak
      ..lineTo(size.width - 8, size.height * 0.12)
      ..lineTo(size.width - 2, size.height * 0.12)
      ..lineTo(size.width - 2, size.height - 2)
      ..lineTo(2, size.height - 2)
      ..lineTo(2, size.height * 0.12)
      ..lineTo(8, size.height * 0.12)
      ..close();

    canvas.drawPath(path, outerPaint);

    // Interior grid lines (subtle room dividers)
    final innerPaint = Paint()
      ..color = wallColor.withOpacity(0.25)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Horizontal center divider
    canvas.drawLine(
      Offset(2, size.height * 0.5),
      Offset(size.width - 2, size.height * 0.5),
      innerPaint,
    );

    // Vertical center divider
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.12),
      Offset(size.width * 0.5, size.height - 2),
      innerPaint,
    );

    // Compass / north indicator (small N at top-left)
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'N ↑',
        style: TextStyle(
          color: wallColor.withOpacity(0.4),
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, const Offset(6, 6));
  }

  @override
  bool shouldRepaint(covariant _HouseWallPainter old) => old.wallColor != wallColor;
}

// ─── Empty State ─────────────────────────────────────────────────
class _EmptyFloorPlan extends StatelessWidget {
  final VoidCallback onManage;
  const _EmptyFloorPlan({required this.onManage});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withOpacity(0.07),
                border: Border.all(color: AppColors.accent.withOpacity(0.2)),
              ),
              child: const Center(child: Text('🏠', style: TextStyle(fontSize: 44))),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.floorPlanEmptyTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.floorPlanEmptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onManage,
              icon: const Icon(Icons.meeting_room_outlined, size: 18),
              label: Text(l10n.goToRooms, style: const TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────────
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9, height: 9,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _FracSlot {
  final double l, t, w, h;
  const _FracSlot(this.l, this.t, this.w, this.h);
}

class _Slot {
  final double left, top, width, height;
  const _Slot({required this.left, required this.top, required this.width, required this.height});
}
