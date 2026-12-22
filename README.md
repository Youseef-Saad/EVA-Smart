# EVA Smart — Graduation Project

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat&logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-API%2021+-3DDC84?style=flat&logo=android&logoColor=white)
![Tasmota](https://img.shields.io/badge/Tasmota-Firmware-1FA3EC?style=flat&logo=esphome&logoColor=white)
![Hive](https://img.shields.io/badge/Hive-Local%20DB-F6A623?style=flat)
![Riverpod](https://img.shields.io/badge/Riverpod-State%20Management-00B4D8?style=flat)

![EVA Smart app](screenshots/image.png)

EVA Smart is a Flutter-based smart home automation app built as a graduation project. It lets you control relay-based devices (lights, fans, appliances) over your local Wi-Fi network using ESP8266 modules flashed with Tasmota firmware. No cloud dependency, everything runs locally on your router.

## Highlights

- Custom Tasmota Rules layer that translates Power commands into serial bytes for a UART-controlled relay board, including checksum calculation and debug-log suppression.
- Fully offline voice pipeline: Porcupine wake word, Vosk speech recognition, and a bilingual Arabic/English intent matcher with a room-alias system that absorbs recognition errors.
- Device pairing wizard that configures a fresh ESP-01 end to end over its own access point, then rediscovers it on the home network by MAC address.
- Local-first architecture: Hive persistence and Riverpod state management, with no backend and no cloud dependency.

## Screenshots

<table>
  <tr>
    <td align="center" width="33%"><img src="screenshots/dashboard.png" width="230"><br><sub>Dashboard</sub></td>
    <td align="center" width="33%"><img src="screenshots/voice.png" width="230"><br><sub>Voice Assistant</sub></td>
    <td align="center" width="33%"><img src="screenshots/devices.png" width="230"><br><sub>Devices</sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="screenshots/schedule.png" width="230"><br><sub>Automations</sub></td>
    <td align="center" width="33%"><img src="screenshots/scenes.png" width="230"><br><sub>Scenes</sub></td>
    <td align="center" width="33%"></td>
  </tr>
</table>
## Results

Validated on a physical house prototype:

- All 6 project objectives achieved (100%).
- Bilingual voice assistant reached 94% average recognition accuracy across Arabic and English commands using the "Hi EVA" wake word.
- The local architecture measured consistently lower latency than cloud-based assistants across device toggling, scene activation and voice commands.

## Documentation

- [Project poster (PDF)](docs/EVA_Poster.pdf)
- [Full documentation (PDF)](docs/EVA_Smart_Doc.pdf)

## Architecture

```mermaid
flowchart TD
    UI[Flutter UI] --> RP[Riverpod State]
    RP --> HV[Hive Local DB]
    RP --> API[EvaApi]
    API -->|HTTP cm?cmnd=| ESP[ESP8266 with Tasmota]
    ESP -->|UART serial| RELAY[LC-Tech 4CH Relay Board]
    RELAY --> DEV[Lights, Fans, Appliances]
```

### State Management — Riverpod

All global state is managed via `StateNotifierProvider` pairs defined in `lib/shared/providers.dart`.

| Provider | State | Persisted in |
|---|---|---|
| `devicesProvider` | `DeviceListState` | Hive box `devices` |
| `roomsProvider` | `List<Room>` | Hive box `rooms` |
| `scenesProvider` | `ScenesState` | Hive box `scenes` |
| `schedulesProvider` | `List<Schedule>` | Hive box `schedules` |
| `logsProvider` | `List<CommandLog>` | Hive box `logs` |
| `localeProvider` | `Locale` | Hive prefs (`locale`) |
| `themeModeProvider` | `ThemeMode` | Hive prefs (`theme_mode`) |
| `userNameProvider` | `String` | Hive prefs (`user_name`) |
| `notificationsEnabledProvider` | `bool` | Hive prefs |

### Local Database — Hive

All data is stored locally using Hive. No backend or database server needed.

| Model | typeId |
|---|---|
| `Device` | 0 |
| `CommandLog` | 1 |
| `Room` | 2 |
| `Scene` | 3 |
| `Schedule` | 4 |

### Networking

- `EvaApi` sends HTTP GET requests to Tasmota's `/cm?cmnd=` endpoint
- Auto-refresh every 30 seconds to sync device states
- Subnet scan with concurrency of 30 parallel requests to discover devices on the network

---

## Hardware

### Components

| Component | Description |
|---|---|
| **ESP8266 ESP-01** | Wi-Fi microcontroller flashed with Tasmota |
| **LC-Tech 4CH Relay Board** | 4-channel relay board that interfaces with the ESP-01 via UART serial |
| **5V Power Supply** | Powers the relay board and ESP module |
| **Home appliances** | Connected through relay channels (lights, fans, etc.) |

### Why LC-Tech 4CH + Tasmota?

The LC-Tech 4CH relay board is a cheap widely-available relay board but it has a catch — the relays are not controlled by GPIO pins directly. Instead they communicate over UART serial (TX/RX). This means you cannot just use standard Tasmota GPIO assignments. You need custom Rules to intercept Power commands and translate them into serial bytes sent over TX.

### Tasmota Template

```json
{"NAME":"LC-Tech_4CH","GPIO":[52,255,17,255,0,0,0,0,21,22,23,24,0],"FLAG":0,"BASE":18}
```

This template maps the ESP-01 GPIO pins correctly so Tasmota recognizes the serial TX/RX lines and the virtual power channels.

### Tasmota Rules (the important part)

Because the relay board is serial-controlled, Tasmota's built-in power switching does not physically trigger the relays by itself. We use `Rule1` to intercept every Power state change event and send the correct serial byte sequence to the relay board:

```
Rule1
  on System#Boot do Backlog Baudrate 115200; SerialSend5 0 endon
  on Power1#State=1 do SerialSend5 A00101A2 endon
  on Power1#State=0 do SerialSend5 A00100A1 endon
  on Power2#State=1 do SerialSend5 A00201A3 endon
  on Power2#State=0 do SerialSend5 A00200A2 endon
  on Power3#State=1 do SerialSend5 A00301A4 endon
  on Power3#State=0 do SerialSend5 A00300A3 endon
  on Power4#State=1 do SerialSend5 A00401A5 endon
  on Power4#State=0 do SerialSend5 A00400A4 endon
```

**Serial byte format explanation:**

| Byte | Meaning |
|---|---|
| `A0` | Start byte (fixed) |
| `01` / `02` / `03` / `04` | Channel number |
| `01` / `00` | Command: ON / OFF |
| Checksum | Sum of the 3 preceding bytes |

Example — turn ON channel 1: `A0 01 01 A2`
→ checksum = 0xA0 + 0x01 + 0x01 = 0xA2 ✓

Example — turn OFF channel 2: `A0 02 00 A2`
→ checksum = 0xA0 + 0x02 + 0x00 = 0xA2 ✓

### Why SerialLog 0?

Tasmota outputs debug logs over the TX line by default. Since the relay board also uses TX for commands, these debug logs corrupt the serial communication. We disable serial logging with `SerialLog 0` so the TX line is used only for relay commands.

### Device Key

Each physical ESP8266 device can control up to 4 channels. In the app, each channel is saved as a separate `Device` with a `deviceKey` in the format `{MAC}_ch{N}` (e.g. `AABBCCDDEEFF_ch2`). The `EvaApi` extracts the channel number from this key and sends `Power2 On` / `Power2 Off` to the right channel.

---

## Features

- **Device control** — toggle individual relay channels ON/OFF with real-time status feedback
- **Rooms** — organize devices by room, view room-level status at a glance
- **Scenes** — create scenes that control multiple devices in one tap (Cinema, Good Night, Morning, etc.)
- **Scheduled automation** — schedule any device to turn on or off after a delay (seconds, minutes, hours)
- **Voice assistant (EVA)** — Arabic + English voice control with offline wake word detection ("Hi EVA") via Porcupine
- **Offline speech recognition** — uses Vosk for on-device STT, no internet required for voice commands
- **3D floor plan** — interactive visual floor plan with room cards that reflect live device states
- **Auto-discovery** — subnet scan to find Tasmota devices on the network automatically
- **Push notifications** — Firebase Cloud Messaging for remote alerts
- **Command history** — full log of every command sent with timestamps
- **Dark glass UI** — glass morphism design with deep navy color palette
- **Arabic-first** — full RTL layout support with Arabic and English localization
- **Device statistics** — quick summary card on the home screen showing active device count

---

## Pairing Flow

When you add a new device for the first time:

1. **Scan** — the app scans nearby Wi-Fi networks for SSIDs starting with `EVA-Smart-` or `tasmota-`
2. **Connect** — the app connects your phone to the device's hotspot (AP mode) using `wifi_iot`
3. **Discover** — the app pings `192.168.4.1` (Tasmota's default AP IP) to confirm it's a Tasmota device
4. **Configure (all sent to AP before restart)**:
   - Send Tasmota Template → `192.168.4.1`
   - Send `Module 0` → `192.168.4.1`
   - Send `SerialLog 0` → `192.168.4.1`
   - Send `Rule1 {rules}` → `192.168.4.1`
   - Send `Rule1 1` (activate rules) → `192.168.4.1`
   - Send `Backlog SSID1 ... Password1 ... Restart 1` → `192.168.4.1` ← last command, triggers reboot
5. **Reconnect** — phone disconnects from device AP, user manually reconnects to home Wi-Fi
6. **Find device on router** — the app scans the subnet to find what IP the device got from the router
7. **Get MAC** — fetches `Status 5` from the discovered IP to get the device MAC address
8. **Save channels** — each channel is saved as a `Device` with `deviceKey = {MAC}_ch{N}`
9. **Auto-link to Room** — the device is automatically added to the matching Room's `deviceIds` so it shows up in the floor plan immediately

> All configuration (template, rules, serial settings) is sent **before** the WiFi config + restart. This ensures the rules are in place even if the app fails to find the device IP after rebooting.

---

## Voice Assistant

EVA's voice pipeline runs completely offline:

```
Wake word ("Hi EVA")
    ↓ Porcupine (.ppn model, on-device)
Start recording
    ↓ Vosk (on-device STT, no internet)
Transcribed text
    ↓ VoiceMatcher.parse()
VoiceIntent
    ↓ Execute command
EVA speaks response
    ↓ flutter_tts
```

### Intent Types

| Intent | Example command |
|---|---|
| `DeviceControlIntent` | "turn off led one", "اطفي النور" |
| `RoomControlIntent` | "turn on bedroom", "شغّل الصالة" |
| `SceneActivateIntent` | "cinema mode", "تصبح على خير" |
| `ScheduleIntent` | "turn on fan after 30 minutes", "شغّل التكييف بعد ساعة" |
| `CancelScheduleIntent` | "cancel schedule" |
| `StatusQueryIntent` | "what's on?", "ما هو شغال" |

### Room Alias System

The matcher has a built-in alias map so it handles speech recognition typos. For example "balcony", "balachony", "balkony", "البلكونة", "الشرفة" all resolve to the same room type.

### OFF before ON — important fix

`extractAction()` checks for OFF keywords **before** ON. The reason: the word `"on"` is a substring of `"one"`, so `"turn off led one".contains('on')` would return `true` and incorrectly interpret the command as ON. Checking OFF first avoids this.

---

## Device Control

All control goes through `EvaApi` which sends simple HTTP GET requests:

```
# Turn on channel 2
GET http://{ip}/cm?cmnd=Power2%20On

# Turn off channel 2
GET http://{ip}/cm?cmnd=Power2%20Off

# Get single channel status
GET http://{ip}/cm?cmnd=Power2

# Get all channels at once
GET http://{ip}/cm?cmnd=Power0
```

The `deviceKey` field on each device stores `{MAC}_ch{N}`. The channel number is extracted at runtime:

```dart
// deviceKey = "AABBCCDDEEFF_ch2"
int ch = channelFromKey(deviceKey);  // → 2
String cmd = on ? 'Power2 On' : 'Power2 Off';
```

Tasmota's JSON response is parsed case-insensitively to handle differences across firmware versions — both `{"POWER":"ON"}` (single relay) and `{"POWER2":"ON"}` (multi-channel) are supported.

Error handling covers: device offline (SocketException), timeout (TimeoutException), and unexpected response format.

---

## Project Structure

```
lib/
├── main.dart
├── features/
│   ├── dashboard/          # Home screen + DeviceCard widget
│   ├── rooms/              # RoomsScreen + RoomDetailScreen
│   ├── scenes/             # ScenesScreen + CreateSceneScreen
│   ├── schedules/          # SchedulesScreen + CreateScheduleScreen
│   ├── voice/              # VoiceScreen (EVA assistant UI)
│   ├── settings/           # SettingsScreen
│   ├── pairing/            # Device pairing wizard
│   ├── history/            # Command log screen
│   └── splash/             # Splash / loading screen
├── screens/
│   └── floor_plan_screen.dart
├── widgets/
│   ├── app_background.dart       # Gradient blob backdrop (required for glass blur)
│   ├── glass_box.dart            # Header/nav glass container
│   ├── glass_card.dart           # Tinted glass card
│   ├── eva_orb.dart              # 3D animated sphere widget
│   ├── device_statistics_card.dart
│   └── quick_actions_bar.dart
├── core/
│   ├── constants/          # AppColors, AppTheme
│   ├── database/           # HiveService
│   ├── network/            # EvaApi, NetworkScanner
│   ├── notifications/      # NotificationService (Firebase + local)
│   ├── services/           # SchedulerService, PermissionService
│   └── voice/              # VoiceMatcher, EvaPersonality
├── models/                 # Hive models + generated .g.dart adapters
├── shared/
│   └── providers.dart      # All Riverpod providers
└── l10n/
    ├── app_en.arb
    ├── app_ar.arb
    └── app_localizations.dart  (generated)
```

---

## Setup & Installation

### Prerequisites

- Flutter SDK `^3.9.2`
- Android device or emulator (API 21+)
- ESP8266 ESP-01 with LC-Tech 4CH relay board
- Tasmota firmware flashed on the ESP8266

### Run the app

```bash
# Install dependencies
flutter pub get

# Regenerate Hive adapters (only needed if you change a model)
dart run build_runner build --delete-conflicting-outputs

# Run on device
flutter run

# Build release APK
flutter build apk --release
```

### Firebase

The app uses Firebase for push notifications. The committed `google-services.json` is a placeholder. Replace it with your own Firebase project config if you want notifications to work.

### Tasmota hardware setup

1. Flash Tasmota on your ESP8266 using [Tasmota Web Installer](https://tasmota.github.io/install/)
2. Power on the LC-Tech 4CH board — the ESP will broadcast a `tasmota-XXXX` hotspot
3. Open EVA Smart → Add Device → the pairing wizard handles everything automatically

---

## Team

**Sinai University — Faculty of Information Technology & Computer Science**
Graduation Project — Academic Year 2025/2026

| Name | Role |
|---|---|
| Youseef Saad Osman | Flutter Developer / Project Lead |
| Ahmed A F | Hardware & Firmware Integration |
| Ahmed M A | Backend & Networking |
| Khaled M M | UI/UX Design |
| Anas M S | Testing & Documentation |

**Supervisor:** Dr. R M

---

