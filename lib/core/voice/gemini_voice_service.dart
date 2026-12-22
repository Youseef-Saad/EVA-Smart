import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/device.dart';
import '../../models/room.dart';
import '../../models/scene.dart';

// ─── Result model ─────────────────────────────────────────────────
enum GeminiIntentType {
  deviceControl,
  roomControl,
  sceneActivate,
  statusQuery,
  notHeard,
  unrecognized,
}

class GeminiResult {
  final String transcript;
  final GeminiIntentType intent;
  final List<String> targetIds;
  final bool turnOn;

  const GeminiResult({
    required this.transcript,
    required this.intent,
    this.targetIds = const [],
    this.turnOn = false,
  });
}

// ─── Service ──────────────────────────────────────────────────────
class GeminiVoiceService {
  static const _apiKey =
      'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
  static const _model = 'gemini-1.5-flash-latest';
  static const _url =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  static Future<GeminiResult> parseAudio({
    required List<int> audioBytes,
    required String mimeType,
    required List<Device> devices,
    required List<Room> rooms,
    required List<Scene> scenes,
    required String locale,
  }) async {
    final deviceJson = devices
        .map((d) => {'id': d.id, 'name': d.name, 'room': d.room, 'isOn': d.isOn})
        .toList();
    final roomJson = rooms.map((r) => {'id': r.id, 'name': r.name}).toList();
    final sceneJson = scenes.map((s) => {'id': s.id, 'name': s.name}).toList();

    final prompt = '''
You are EVA, a smart home voice assistant. Language: $locale.

Smart home state:
Devices: ${jsonEncode(deviceJson)}
Rooms: ${jsonEncode(roomJson)}
Scenes: ${jsonEncode(sceneJson)}

Listen to the audio and return ONLY valid JSON — no markdown, no explanation:
{
  "transcript": "exact words the user said",
  "intent": "device_control|room_control|scene_activate|status_query|not_heard|unrecognized",
  "target_ids": ["id1"],
  "turn_on": true
}

Intent rules:
- not_heard: no speech detected or completely inaudible
- unrecognized: speech detected but no smart home action
- device_control: control specific devices → target_ids = device ids
- room_control: control all devices in a room → target_ids = [room id]
- scene_activate: activate a scene → target_ids = [scene id]
- status_query: user asks about device states → target_ids = []

Match device/room/scene names in both Arabic and English.
''';

    debugPrint('[GEM] Sending ${audioBytes.length} bytes (${mimeType}) to Gemini…');

    final response = await http
        .post(
          Uri.parse('$_url?key=$_apiKey'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'inline_data': {
                      'mime_type': mimeType,
                      'data': base64Encode(audioBytes),
                    }
                  },
                  {'text': prompt},
                ],
              }
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'temperature': 0.1,
              'maxOutputTokens': 256,
            },
          }),
        )
        .timeout(const Duration(seconds: 15));

    debugPrint('[GEM] Response status: ${response.statusCode}');

    if (response.statusCode != 200) {
      debugPrint('[GEM] Error body: ${response.body}');
      throw Exception('Gemini ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final rawText =
        body['candidates'][0]['content']['parts'][0]['text'] as String;

    debugPrint('[GEM] Raw response: $rawText');

    final Map<String, dynamic> parsed = jsonDecode(rawText);

    return GeminiResult(
      transcript: (parsed['transcript'] as String? ?? '').trim(),
      intent: _parseIntent(parsed['intent'] as String? ?? ''),
      targetIds: List<String>.from(parsed['target_ids'] as List? ?? []),
      turnOn: parsed['turn_on'] as bool? ?? false,
    );
  }

  /// Sends plain text transcript to Gemini for intent parsing.
  /// Much faster and cheaper than audio — use after STT gives you the transcript.
  static Future<GeminiResult> parseText({
    required String transcript,
    required List<Device> devices,
    required List<Room> rooms,
    required List<Scene> scenes,
    required String locale,
  }) async {
    if (transcript.trim().isEmpty) {
      return const GeminiResult(
        transcript: '',
        intent: GeminiIntentType.notHeard,
      );
    }

    final deviceJson = devices
        .map((d) => {'id': d.id, 'name': d.name, 'room': d.room, 'isOn': d.isOn})
        .toList();
    final roomJson = rooms.map((r) => {'id': r.id, 'name': r.name}).toList();
    final sceneJson = scenes.map((s) => {'id': s.id, 'name': s.name}).toList();

    final prompt = '''
You are EVA, a smart home assistant. Language: $locale.

Smart home state:
Devices: ${jsonEncode(deviceJson)}
Rooms: ${jsonEncode(roomJson)}
Scenes: ${jsonEncode(sceneJson)}

User said: "$transcript"

Determine the intent. Return ONLY valid JSON — no markdown, no explanation:
{
  "intent": "device_control|room_control|scene_activate|status_query|unrecognized",
  "target_ids": ["id1"],
  "turn_on": true
}

Rules:
- device_control: control specific devices → target_ids = device ids
- room_control: control all devices in a room → target_ids = [room id]
- scene_activate: activate a scene → target_ids = [scene id]
- status_query: user asks about device states → target_ids = []
- unrecognized: no smart home action
Match device/room/scene names in both Arabic and English. Be fuzzy — match approximate names.
''';

    debugPrint('[GEM] Parsing text: "$transcript"');

    final response = await http
        .post(
          Uri.parse('$_url?key=$_apiKey'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt}
                ],
              }
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'temperature': 0.1,
              'maxOutputTokens': 128,
            },
          }),
        )
        .timeout(const Duration(seconds: 8));

    debugPrint('[GEM] Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      debugPrint('[GEM] Error: ${response.body}');
      throw Exception('Gemini ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final rawText =
        body['candidates'][0]['content']['parts'][0]['text'] as String;
    debugPrint('[GEM] Response: $rawText');

    final Map<String, dynamic> parsed = jsonDecode(rawText);

    return GeminiResult(
      transcript: transcript,
      intent: _parseIntent(parsed['intent'] as String? ?? ''),
      targetIds: List<String>.from(parsed['target_ids'] as List? ?? []),
      turnOn: parsed['turn_on'] as bool? ?? false,
    );
  }

  static GeminiIntentType _parseIntent(String s) => switch (s) {
        'device_control' => GeminiIntentType.deviceControl,
        'room_control' => GeminiIntentType.roomControl,
        'scene_activate' => GeminiIntentType.sceneActivate,
        'status_query' => GeminiIntentType.statusQuery,
        'not_heard' => GeminiIntentType.notHeard,
        _ => GeminiIntentType.unrecognized,
      };
}
