import '../../models/device.dart';
import '../../models/room.dart';
import '../../models/scene.dart';

// ─── Intent types ────────────────────────────────────────────────
sealed class VoiceIntent { const VoiceIntent(); }

class DeviceControlIntent extends VoiceIntent {
  final List<Device> targets;
  final bool turnOn;
  const DeviceControlIntent(this.targets, this.turnOn);
}

class RoomControlIntent extends VoiceIntent {
  final Room room;
  final List<Device> devices;
  final bool turnOn;
  const RoomControlIntent(this.room, this.devices, this.turnOn);
}

class SceneActivateIntent extends VoiceIntent {
  final Scene scene;
  const SceneActivateIntent(this.scene);
}

class ScheduleIntent extends VoiceIntent {
  final List<Device> targets;
  final bool turnOn;
  final Duration delay;
  const ScheduleIntent(this.targets, this.turnOn, this.delay);
}

class CancelScheduleIntent extends VoiceIntent {
  final List<Device> targets;
  const CancelScheduleIntent(this.targets);
}

class StatusQueryIntent extends VoiceIntent {
  const StatusQueryIntent();
}

class NotHeardIntent extends VoiceIntent {
  const NotHeardIntent();
}

class UnrecognizedIntent extends VoiceIntent {
  const UnrecognizedIntent();
}

// ─── Matcher ─────────────────────────────────────────────────────
class VoiceMatcher {
  // Room-type alias groups (raw strings; _normalize() applied at compare time).
  // A room is matched when both the command text AND the stored room name
  // contain keywords from the same group.
  static const Map<String, List<String>> _roomAliases = {
    'balcony': [
      'balcony', 'balachony', 'balkony', 'balconey', 'balconi',
      'balakony', 'balakon', 'balacon', 'balcone', 'balchony',
      'balconee', 'balkoney', 'balconny', 'balcoany', 'balcooney',
      'balconie', 'blacony', 'blackony', 'belcony', 'bolcony',
      'balkonee', 'balkona', 'balkoona', 'balkuna', 'el balkona',
      'البلكونة', 'البلكونه', 'بلكونة', 'بلكونه',
      'الشرفة', 'الشرفه', 'شرفة', 'شرفه',
    ],
    'bedroom': [
      'bedroom', 'bed room', 'bedrooom', 'bedroon', 'beadroom',
      'the bedroom', 'my bedroom',
      'غرفة النوم', 'غرفه النوم', 'غرفه نوم',
      'الأوضة', 'الاوضة', 'الأوضه', 'الاوضه',
      'أوضة', 'اوضة', 'أوضه', 'اوضه',
    ],
    'living': [
      'living room', 'living', 'salon', 'lounge', 'hall',
      'sitting room', 'livng room', 'livingroom', 'lving room',
      'leaving room',
      'الصالة', 'الصاله', 'صالة', 'صاله',
      'السالة', 'الساله', 'سالة', 'ساله',
    ],
    'kitchen': [
      'kitchen', 'kichen', 'kitchin', 'kicthen', 'kithen',
      'المطبخ', 'مطبخ',
    ],
  };

  /// Full intent parser — returns a typed VoiceIntent.
  static VoiceIntent parse(
    String text,
    List<Device> devices,
    List<Room> rooms,
    List<Scene> scenes,
  ) {
    if (text.trim().isEmpty) return const NotHeardIntent();

    final normalized = _normalize(text);

    // 1. Status query
    if (_isStatusQuery(normalized)) return const StatusQueryIntent();

    // 2. Scene match (before action extraction so scene keywords win)
    final sceneMatch = _matchScene(normalized, scenes);
    if (sceneMatch != null) return SceneActivateIntent(sceneMatch);

    // 3. "Good night" → turn off all devices (fallback when no sleep scene)
    if (_isGoodnightCommand(normalized)) {
      return DeviceControlIntent(devices, false);
    }

    // 4. Cancel schedule: "الغي الجدولة" / "cancel schedule"
    if (_isCancelScheduleCommand(normalized)) {
      final roomMatch = _matchRoom(normalized, rooms, devices);
      if (roomMatch != null) return CancelScheduleIntent(roomMatch.$2);
      final matched = findDevices(text, devices);
      if (matched.isNotEmpty && matched.length < devices.length) {
        return CancelScheduleIntent(matched);
      }
      return CancelScheduleIntent(devices); // cancel all
    }

    // 5. Schedule: command contains a time delay ("بعد ساعة" / "after 1 hour")
    final delay = _extractDelay(normalized);
    if (delay != null) {
      final schedAction = extractAction(text);
      if (schedAction != null) {
        final allKeywords = ['الكل', 'كلهم', 'كلها', 'all', 'everything',
                             'كل حاجه', 'كل حاجة', 'كل شيء', 'كل شي'];
        if (_containsAny(normalized, allKeywords)) {
          return ScheduleIntent(devices, schedAction, delay);
        }
        final roomMatch = _matchRoom(normalized, rooms, devices);
        if (roomMatch != null) {
          return ScheduleIntent(roomMatch.$2, schedAction, delay);
        }
        final matched = findDevices(text, devices);
        if (matched.isNotEmpty) {
          return ScheduleIntent(matched, schedAction, delay);
        }
      }
      // delay found but no action/targets — fall through
    }

    // 6. Extract action verb
    final action = extractAction(text);
    if (action == null) return const UnrecognizedIntent();

    // 7. "Turn off all" / "اطفي كل حاجة"
    if (_containsAny(normalized, [
      'الكل', 'كلهم', 'كلها', 'جميع',
      'كل حاجه', 'كل حاجة', 'كل شيء', 'كل شي',
      'all', 'everything',
    ])) {
      return DeviceControlIntent(devices, action);
    }

    // 8. Room control
    final roomMatch = _matchRoom(normalized, rooms, devices);
    if (roomMatch != null) {
      return RoomControlIntent(roomMatch.$1, roomMatch.$2, action);
    }

    // 9. Specific device matching
    final matched = findDevices(text, devices);
    if (matched.isEmpty) return const UnrecognizedIntent();
    return DeviceControlIntent(matched, action);
  }

  // ─── Cancel schedule detection ───────────────────────────────
  static bool _isCancelScheduleCommand(String normalized) =>
      _containsAny(normalized, ['الغي', 'الغاء', 'الغ', 'cancel']) &&
      _containsAny(normalized, ['جدوله', 'جدولة', 'schedule']);

  // ─── Good night detection ────────────────────────────────────
  static bool _isGoodnightCommand(String normalized) =>
      _containsAny(normalized, [
        'تصبح على خير', 'تصبحوا على خير', 'تصبح بخير',
        'good night', 'goodnight',
        'وقت النوم', 'وقت نوم',
      ]);

  // ─── Status query detection ──────────────────────────────────
  static bool _isStatusQuery(String normalized) =>
      _containsAny(normalized, [
        'ماهو شغال', 'ما هو شغال', 'ايه شغال', 'ايش شغال',
        'ماهي شغاله', 'what is on', "what's on", 'whats on',
        'status', 'what are on',
      ]);

  // ─── Delay extraction ────────────────────────────────────────
  /// Extracts a Duration from normalized text. Returns null if no delay found.
  /// Text must already be normalized via _normalize().
  static Duration? _extractDelay(String normalized) {
    // Require a time-marker word to avoid false positives.
    if (!_containsAny(normalized, ['بعد', 'after '])) return null;

    // Half hour — must be checked BEFORE generic hour checks.
    if (_containsAny(normalized, [
      'نص ساعه', 'نص ساعة',
      'half an hour', 'half hour', 'half-hour',
    ])) { return const Duration(minutes: 30); }

    // Two hours — must be checked BEFORE generic hour checks.
    if (_containsAny(normalized, [
      'ساعتين', 'two hours', '2 hours',
    ])) { return const Duration(hours: 2); }

    // X hours with Arabic digit: "بعد 3 ساعات" / "بعد 2 ساعه"
    final hoursAr = RegExp(r'(\d+)\s*ساع').firstMatch(normalized);
    if (hoursAr != null) {
      final h = int.tryParse(hoursAr.group(1)!);
      if (h != null && h > 0) { return Duration(hours: h); }
    }

    // X hours with English: "after 3 hours"
    final hoursEn = RegExp(r'after\s+(\d+)\s+hours?').firstMatch(normalized);
    if (hoursEn != null) {
      final h = int.tryParse(hoursEn.group(1)!);
      if (h != null && h > 0) { return Duration(hours: h); }
    }

    // One hour (no leading digit)
    if (_containsAny(normalized, [
      'ساعه', '1 hour', 'one hour', 'an hour',
    ])) { return const Duration(hours: 1); }

    // X minutes: "بعد 45 دقيقه" / "بعد 3د" / "بعد 3 د"
    final minsAr = RegExp(r'(\d+)\s*(?:دقيق|د\b)').firstMatch(normalized);
    if (minsAr != null) {
      final m = int.tryParse(minsAr.group(1)!);
      if (m != null && m > 0) { return Duration(minutes: m); }
    }

    // X minutes with English: "after 30 minutes" / "after 30 min"
    final minsEn = RegExp(r'after\s+(\d+)\s+min').firstMatch(normalized);
    if (minsEn != null) {
      final m = int.tryParse(minsEn.group(1)!);
      if (m != null && m > 0) { return Duration(minutes: m); }
    }

    // One minute (no leading digit): "بعد دقيقة" / "after a minute"
    // Checked AFTER the digit-based minute regexes so "30 دقيقة" never lands here.
    if (_containsAny(normalized, [
      'دقيقه', 'after a minute', 'after one minute', 'a minute', 'one minute',
    ])) { return const Duration(minutes: 1); }

    // X seconds with Arabic digit: "بعد 30 ثانية" / "بعد 30 ث"
    // Regex r'(\d+)\s*ث' matches both the full word and the ث abbreviation.
    final secsAr = RegExp(r'(\d+)\s*ث').firstMatch(normalized);
    if (secsAr != null) {
      final s = int.tryParse(secsAr.group(1)!);
      if (s != null && s > 0) { return Duration(seconds: s); }
    }

    // X seconds with English: "after 30 seconds" / "after 30 sec"
    final secsEn = RegExp(r'after\s+(\d+)\s+sec').firstMatch(normalized);
    if (secsEn != null) {
      final s = int.tryParse(secsEn.group(1)!);
      if (s != null && s > 0) { return Duration(seconds: s); }
    }

    return null;
  }

  // ─── Scene matching ──────────────────────────────────────────
  static Scene? _matchScene(String text, List<Scene> scenes) {
    Scene? best;
    int bestScore = 0;

    for (final scene in scenes) {
      int score = 0;
      final name = _normalize(scene.name);

      if (text.contains(name)) score += 10;
      for (final word in name.split(' ')) {
        if (word.length > 2 && text.contains(word)) score += 4;
      }

      final mode = scene.deviceActions['__mode__'];
      if (mode == 'sleep' &&
          _containsAny(text, [
            'نوم', 'النوم', 'sleep', 'نوّم',
            'تصبح على خير', 'تصبحوا على خير', 'تصبح بخير',
            'good night', 'goodnight',
          ])) { score += 6; }
      if (mode == 'cinema' &&
          _containsAny(text, ['سينما', 'السينما', 'cinema', 'فيلم'])) { score += 6; }
      if (mode == 'morning' &&
          _containsAny(text, ['صباح', 'الصباح', 'صبح', 'morning'])) { score += 6; }
      if (mode == 'leaving' &&
          _containsAny(text, [
            'مغادره', 'خروج', 'طالع', 'leaving', 'leave',
          ])) { score += 6; }

      if (score > bestScore) {
        bestScore = score;
        best = scene;
      }
    }

    return bestScore >= 4 ? best : null;
  }

  // ─── Room matching ───────────────────────────────────────────
  static (Room, List<Device>)? _matchRoom(
      String text, List<Room> rooms, List<Device> devices) {
    Room? bestRoom;
    int bestScore = 0;

    for (final room in rooms) {
      final name = _normalize(room.name);
      int score = 0;

      if (text.contains(name)) score += 10;
      for (final word in name.split(' ')) {
        if (word.length > 2 && text.contains(word)) score += 5;
      }

      score += _roomAliasScore(text, name);

      if (score > bestScore) {
        bestScore = score;
        bestRoom = room;
      }
    }

    if (bestRoom == null || bestScore < 5) return null;
    final roomDevices =
        devices.where((d) => bestRoom!.deviceIds.contains(d.id)).toList();
    if (roomDevices.isEmpty) return null;
    return (bestRoom, roomDevices);
  }

  /// Bonus score when command text and room name share a synonym group.
  static int _roomAliasScore(String textNorm, String roomNameNorm) {
    for (final keywords in _roomAliases.values) {
      final roomMatches =
          keywords.any((k) => roomNameNorm.contains(_normalize(k)));
      if (!roomMatches) continue;
      final textMatches =
          keywords.any((k) => textNorm.contains(_normalize(k)));
      if (textMatches) return 8;
    }
    return 0;
  }

  // ─── Device matching ─────────────────────────────────────────
  static List<Device> findDevices(String text, List<Device> devices) {
    final normalized = _normalize(text);
    if (_containsAny(normalized, [
      'الكل', 'كلهم', 'كلها', 'all', 'everything',
      'كل حاجه', 'كل حاجة', 'كل شيء', 'كل شي',
    ])) {
      return devices;
    }
    final matched = <Device>[];
    for (final device in devices) {
      if (_matchScore(normalized, device) > 0) matched.add(device);
    }
    matched.sort((a, b) =>
        _matchScore(normalized, b).compareTo(_matchScore(normalized, a)));
    return matched;
  }

  static int _matchScore(String text, Device device) {
    int score = 0;
    final deviceName = _normalize(device.name);
    final deviceRoom = _normalize(device.room);

    if (text.contains(deviceName)) score += 10;
    for (final word in deviceName.split(' ')) {
      if (word.length > 2 && text.contains(word)) score += 5;
    }
    if (text.contains(deviceRoom)) score += 4;
    for (final word in deviceRoom.split(' ')) {
      if (word.length > 2 && text.contains(word)) score += 2;
    }
    score += _matchDeviceType(text, device.icon);
    return score;
  }

  // Keywords are raw strings; _normalize() applied at compare time.
  static int _matchDeviceType(String text, String icon) {
    final typeMap = <String, List<String>>{
      '💡': [
        'نور', 'النور', 'لمبة', 'لمبه', 'إضاءة', 'اضاءة', 'ضوء', 'الضوء',
        'الأضواء', 'الاضواء', 'أضواء',
        'light', 'lights', 'lamp', 'bulb',
      ],
      '🌀': [
        'مروحة', 'المروحة', 'مروحه', 'المروحه',
        'fan', 'ceiling fan', 'ventilator',
      ],
      '💨': [
        'مروحة', 'المروحة', 'fan',
      ],
      '🔌': [
        'فيشة', 'بريزة', 'فيشه', 'بريزه',
        'plug', 'socket', 'outlet',
      ],
      '❄️': [
        'تكييف', 'التكييف', 'مكيف', 'المكيف', 'تبريد',
        'ac', 'air conditioner', 'air',
      ],
      '🚿': ['سخان', 'ماء', 'heater', 'water'],
      '📺': [
        'تلفزيون', 'تلفاز', 'شاشة', 'شاشه',
        'tv', 'television',
      ],
      '🔒': ['باب', 'قفل', 'door', 'lock'],
      '🌡️': [
        'ترموستات', 'حرارة', 'حراره',
        'thermostat', 'temperature',
      ],
    };
    for (final kw in (typeMap[icon] ?? [])) {
      if (text.contains(_normalize(kw))) return 3;
    }
    return 0;
  }

  /// Extracts ON/OFF action from text. Returns null if no action found.
  static bool? extractAction(String text) {
    final normalized = _normalize(text);
    // OFF must be checked BEFORE ON — 'on' is a substring of 'one', 'off', etc.
    if (_containsAny(normalized, [
      'اطفي', 'اطفئ', 'اغلق', 'غلق', 'وقف', 'اوقف', 'قفل',
      'turn off', 'switch off', 'disable', 'off',
    ])) { return false; }
    if (_containsAny(normalized, [
      'اشغل', 'شغّل', 'شغل', 'افتح', 'فتح', 'وصّل', 'وصل',
      'turn on', 'switch on', 'enable', 'on',
    ])) { return true; }
    return null;
  }

  static String _normalize(String text) => text
      .toLowerCase()
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();

  static bool _containsAny(String text, List<String> keywords) =>
      keywords.any((k) => text.contains(k));
}
