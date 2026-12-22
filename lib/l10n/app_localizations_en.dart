// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EVA Smart';

  @override
  String get navHome => 'Home';

  @override
  String get navAdd => 'Add';

  @override
  String get navVoice => 'Voice';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get navRooms => 'Rooms';

  @override
  String get navScenes => 'Scenes';

  @override
  String get navSchedules => 'Schedule';

  @override
  String get notifClearAll => 'Clear All';

  @override
  String get notifEmpty => 'No notifications yet';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get rename => 'Rename';

  @override
  String get close => 'Close';

  @override
  String get deviceOn => 'On';

  @override
  String get deviceOff => 'Off';

  @override
  String get greeting => 'Hello 👋';

  @override
  String get floorPlanTooltip => 'Floor Plan';

  @override
  String get manageRoomsTooltip => 'Manage Rooms';

  @override
  String get allRoomsFilter => 'All';

  @override
  String get unassignedFilter => '📦 No Room';

  @override
  String get quickScenes => 'QUICK SCENES';

  @override
  String get viewAll => 'View All →';

  @override
  String get networkConnected => 'Network connected';

  @override
  String onlineCount(int count) {
    return '$count On';
  }

  @override
  String deviceTotalCount(int count) {
    return '/ $count devices';
  }

  @override
  String get devicesSection => 'DEVICES';

  @override
  String get noDevicesYet => 'No devices yet';

  @override
  String get addDeviceHint => 'Tap Add to pair your devices';

  @override
  String get addDevice => 'Add Device';

  @override
  String get allDevicesAssigned => 'All devices are assigned to rooms';

  @override
  String get noDevicesInFilter => 'No devices match this filter';

  @override
  String noDevicesInRoom(String roomName) {
    return 'No devices in $roomName';
  }

  @override
  String get executingShort => 'Running...';

  @override
  String get tapToRun => 'Tap to run';

  @override
  String get nothingToExecute => 'Nothing to execute';

  @override
  String scenePartialResult(int success, int failed) {
    return '$success ok · $failed failed';
  }

  @override
  String sceneExecuted(String name) {
    return '\"$name\" executed ✓';
  }

  @override
  String get roomsTitle => 'Rooms';

  @override
  String roomsSubtitle(int rooms, int devices) {
    return '$rooms rooms · $devices devices';
  }

  @override
  String get addRoom => 'New Room';

  @override
  String get editRoom => 'Edit Room';

  @override
  String get deleteRoom => 'Delete Room';

  @override
  String get openRoom => 'Open Room';

  @override
  String confirmDeleteRoom(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String willUnassignDevices(int count) {
    return 'Will unassign $count device(s)';
  }

  @override
  String get turnAllOff => 'Turn All Off';

  @override
  String turnOffAll(int count) {
    return 'Turn Off All ($count on)';
  }

  @override
  String roomDeviceCount(int count) {
    return '$count devices';
  }

  @override
  String onCountBadge(int count) {
    return '$count on';
  }

  @override
  String devicesSubtitle(int devices, int on) {
    return '$devices devices · $on on';
  }

  @override
  String get noRoom => 'No Room';

  @override
  String get unassignedSection => 'Unassigned';

  @override
  String get dragHint => 'Long-press a device and drop it on a room';

  @override
  String get dragToAssign => 'Drag to assign room';

  @override
  String get assignRoom => 'Assign';

  @override
  String get moveToAnotherRoom => 'Move to Another Room';

  @override
  String get removeFromRoom => 'Remove from Room';

  @override
  String moveDeviceTo(String name) {
    return 'Move \"$name\" to';
  }

  @override
  String deviceMovedTo(String device, String room) {
    return '\"$device\" moved to $room';
  }

  @override
  String allDevicesTurnedOff(String room) {
    return 'All devices in $room turned off';
  }

  @override
  String get noRoomsYet => 'No rooms yet';

  @override
  String get addRoomHint => 'Add a room to organize your devices';

  @override
  String get noDevicesInThisRoom => 'No devices in this room';

  @override
  String get roomNameLabel => 'Room Name';

  @override
  String get roomNameHint => 'e.g. Bedroom';

  @override
  String get iconLabel => 'Icon';

  @override
  String get colorLabel => 'Color';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get createRoom => 'Create Room';

  @override
  String get scenesTitle => 'Scenes';

  @override
  String scenesSubtitle(int custom, int builtin) {
    return '$custom custom · $builtin ready';
  }

  @override
  String get addScene => 'New Scene';

  @override
  String get editScene => 'Edit Scene';

  @override
  String get deleteScene => 'Delete Scene';

  @override
  String confirmDeleteScene(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get cannotUndo => 'This action cannot be undone';

  @override
  String get runScene => 'Run';

  @override
  String get runningScene => 'Running...';

  @override
  String get builtInBadge => 'Ready';

  @override
  String get builtInSection => 'Ready Scenes';

  @override
  String get noScenesYet => 'No scenes yet';

  @override
  String get addSceneHint => 'Tap + to create a custom scene';

  @override
  String scenesDeviceCount(int count) {
    return '$count devices';
  }

  @override
  String get sceneSleepSubtitle => 'Turn off all devices';

  @override
  String get sceneMorningSubtitle => 'Activate bedroom & kitchen';

  @override
  String get sceneCinemaSubtitle => 'Dim the lights';

  @override
  String get sceneLeavingSubtitle => 'Turn everything off';

  @override
  String get sceneAutoSubtitle => 'Automated scene';

  @override
  String get sceneNameLabel => 'Scene Name';

  @override
  String get sceneNameHint => 'e.g. Relaxation Time';

  @override
  String get deviceActionsLabel => 'Device Actions';

  @override
  String get deviceActionsHint =>
      'Choose what happens to each device when the scene runs';

  @override
  String devicesSelectedCount(int count) {
    return '$count devices selected';
  }

  @override
  String get noDevicesAdded => 'No devices added';

  @override
  String get scenePreviewLabel => 'Preview';

  @override
  String get sceneNameRequired => 'Please enter a scene name';

  @override
  String get saveScene => 'Save Scene';

  @override
  String get actionOff => 'Off';

  @override
  String get actionOn => 'On';

  @override
  String get floorPlanTitle => 'Floor Plan';

  @override
  String get floorPlanEmpty => 'Add rooms to view the floor plan';

  @override
  String get floorPlanEmptyTitle => 'No Rooms to Display';

  @override
  String get floorPlanEmptySubtitle =>
      'Add rooms from the Rooms screen\nto see your floor plan here';

  @override
  String get goToRooms => 'Manage Rooms';

  @override
  String get liveIndicator => 'Live';

  @override
  String get devicesOnLegend => 'Devices On';

  @override
  String get devicesOffLegend => 'Devices Off';

  @override
  String get pinchZoomHint => 'Pinch · Zoom · Pan';

  @override
  String floorPlanHeaderSubtitle(int rooms, int on, int total) {
    return '$rooms rooms · $on on / $total devices';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get generalSection => 'General';

  @override
  String get autoRefreshLabel => 'Auto-refresh device status';

  @override
  String get languageLabel => 'Language';

  @override
  String get arabicOption => 'العربية';

  @override
  String get englishOption => 'English';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutText =>
      'EVA Smart v1.0\n\nDeveloped with EVA Team for Graduation project.';

  @override
  String get aboutDevText => 'Developed with EVA Team for Graduation project.';

  @override
  String get turnOn => 'Turn On';

  @override
  String get turnOff => 'Turn Off';

  @override
  String get renameDevice => 'Rename Device';

  @override
  String get deleteDevice => 'Delete';

  @override
  String get favoritesSection => 'FAVORITES';

  @override
  String get noFavorites => 'No favorites yet';

  @override
  String get addFavoritesHint => 'Tap ★ on a device card to add here';

  @override
  String get totalDevicesLabel => 'Total';

  @override
  String get onlineDevicesLabel => 'Online';

  @override
  String get offlineDevicesLabel => 'Offline';

  @override
  String get lastSeenLabel => 'Last seen';

  @override
  String get neverSeen => 'Never';

  @override
  String get refreshLabel => 'Refresh';

  @override
  String get recentActivitySection => 'RECENT ACTIVITY';

  @override
  String get noRecentActivity => 'No activity yet';

  @override
  String get viewGridTooltip => 'Grid';

  @override
  String get viewListTooltip => 'List';

  @override
  String get addedToFavorites => 'Added to favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get refreshedMessage => 'Devices refreshed';

  @override
  String get voiceTitle => 'Voice Assistant';

  @override
  String get voiceReadyHint => 'Say \"Hi EVA\" to wake up';

  @override
  String get voiceTapHint => 'or tap to speak';

  @override
  String get voiceListeningHint => 'Listening… speak now';

  @override
  String get voiceProcessingHint => 'Processing…';

  @override
  String get voiceSpeakingHint => 'EVA is speaking';

  @override
  String get voiceStatusReady => 'Ready';

  @override
  String get voiceStatusListening => 'Listening';

  @override
  String get voiceStatusProcessing => 'Processing';

  @override
  String get voiceStatusSpeaking => 'Speaking';

  @override
  String get voiceYouLabel => 'YOU';

  @override
  String get voiceEvaLabel => 'EVA';

  @override
  String get voiceNoMic => 'Microphone unavailable';

  @override
  String get voiceSuggestTurnOnAll => 'Turn on all';

  @override
  String get voiceSuggestTurnOffAll => 'Turn off all';

  @override
  String get voiceSuggestWhatsOn => 'What\'s on?';

  @override
  String get voiceSuggestSleep => 'Sleep mode';

  @override
  String get voiceSuggestCinema => 'Cinema';

  @override
  String get voiceSuggestMorning => 'Good morning';

  @override
  String get profileSection => 'Profile';

  @override
  String get userNameLabel => 'Your Name';

  @override
  String get userNameHint => 'e.g. Ahmad';

  @override
  String get editProfile => 'Edit name';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get darkModeLabel => 'Dark Mode';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notificationsToggle => 'Enable Notifications';

  @override
  String get fcmTokenSection => 'Push Token';

  @override
  String get fcmTokenCopied => 'Token copied';

  @override
  String get firebaseNotConfigured =>
      'Add google-services.json to enable push notifications';

  @override
  String get dangerSection => 'Data';

  @override
  String get resetAppData => 'Reset App Data';

  @override
  String get resetAppConfirm => 'Reset all app data?';

  @override
  String get resetAppWarning =>
      'This will delete all devices, rooms, scenes, and logs.';

  @override
  String get resetConfirmButton => 'Reset';

  @override
  String get resetSuccessMessage => 'App data cleared';

  @override
  String get schedulesTitle => 'Automations';

  @override
  String schedulesSubtitle(int active, int total) {
    return '$active active · $total total';
  }

  @override
  String get schedulesTooltip => 'Automations';

  @override
  String get noSchedulesYet => 'No automations yet';

  @override
  String get noSchedulesHint => 'Tap + to schedule devices, scenes, or rooms';

  @override
  String get noActiveSchedules => 'No active automations';

  @override
  String get addSchedule => 'New Automation';

  @override
  String get createSchedule => 'Create Automation';

  @override
  String get editSchedule => 'Edit Automation';

  @override
  String get deleteSchedule => 'Delete Automation';

  @override
  String confirmDeleteSchedule(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get scheduleEnabled => 'Automation enabled';

  @override
  String get scheduleDisabled => 'Automation disabled';

  @override
  String get scheduleActiveTab => 'Active';

  @override
  String get scheduleAllTab => 'All';

  @override
  String get scheduleNextRunLabel => 'Next run';

  @override
  String get scheduleLastRunLabel => 'Last run';

  @override
  String get scheduleNeverRan => 'Never ran';

  @override
  String get scheduleNameLabel => 'Name';

  @override
  String get scheduleNameHint => 'e.g. Night lights off';

  @override
  String get scheduleNameRequired => 'Enter a name';

  @override
  String get scheduleTargetTypeLabel => 'Controls';

  @override
  String get scheduleTypeDevice => 'Device';

  @override
  String get scheduleTypeScene => 'Scene';

  @override
  String get scheduleTypeRoom => 'Room';

  @override
  String get scheduleTargetLabel => 'Select target';

  @override
  String get scheduleNoTargets => 'No items available';

  @override
  String get scheduleActionLabel => 'Action';

  @override
  String get scheduleActionOn => 'Turn On';

  @override
  String get scheduleActionOff => 'Turn Off';

  @override
  String get scheduleRepeatLabel => 'Repeat';

  @override
  String get scheduleRepeatOnce => 'Once';

  @override
  String get scheduleRepeatDaily => 'Daily';

  @override
  String get scheduleRepeatWeekly => 'Weekly';

  @override
  String get scheduleRepeatCountdown => 'Countdown';

  @override
  String get scheduleTimeLabel => 'Time';

  @override
  String get scheduleDateLabel => 'Date';

  @override
  String get scheduleWeekdaysLabel => 'Days';

  @override
  String get scheduleCountdownLabel => 'Turn off after';

  @override
  String scheduleCountdownMinutes(int n) {
    return '$n min';
  }

  @override
  String get scheduleSunTriggerLabel => 'Use sun-based time';

  @override
  String get scheduleSunrise => 'Sunrise';

  @override
  String get scheduleSunset => 'Sunset';

  @override
  String get scheduleSunOffsetLabel => 'Offset (minutes)';

  @override
  String get scheduleTimeModeFixed => 'Fixed time';

  @override
  String get scheduleTimeSun => 'Sun event';

  @override
  String get scheduleCreated => 'Automation created';

  @override
  String get scheduleUpdated => 'Automation updated';

  @override
  String get saveSchedule => 'Save';

  @override
  String scheduleCountdownActive(int m) {
    return 'Active · ${m}m left';
  }

  @override
  String scheduleRepeatDesc(String repeat, String time) {
    return '$repeat · $time';
  }

  @override
  String get tapForDetails => 'Tap for details';

  @override
  String get tapToOpen => 'Tap to open';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get errorLabel => 'Error';

  @override
  String get pairingTitle => 'Add Device';

  @override
  String get pairingSubtitle => 'Add your smart devices and take full control';

  @override
  String get pairingFirstTimeTitle => 'First Time Setup';

  @override
  String get pairingFirstTimeSub =>
      'Connect EVA Smart to WiFi for the first time';

  @override
  String get pairingAddDeviceTitle => 'Add Device';

  @override
  String get pairingAddDeviceSub =>
      'Auto-discover Tasmota devices on your network';

  @override
  String get pairingSameWifiHint =>
      'All devices must be on the same WiFi network';

  @override
  String get pairingScanTitle => 'Searching for Devices';

  @override
  String get pairingScanSub =>
      'Scanning your local network for Tasmota devices';

  @override
  String get pairingScanInProgress => 'Scanning...';

  @override
  String pairingScanScanned(int scanned, int total) {
    return 'Scanned $scanned of $total';
  }

  @override
  String get pairingManualEntry => 'Manual Entry';

  @override
  String get pairingNoDeviceTitle => 'No Devices Found';

  @override
  String get pairingNoDeviceSub =>
      'Make sure the device is on and broadcasting tasmota-XXXX';

  @override
  String get pairingScanAgain => 'Scan Again';

  @override
  String get pairingSelectTitle => 'Select Device';

  @override
  String pairingSelectSub(int count) {
    return 'Found $count device(s)';
  }

  @override
  String get pairingTapToConnect => 'Tap to connect';

  @override
  String get pairingConnecting => 'Connecting...';

  @override
  String get pairingConnectingTitle => 'Connecting to Device';

  @override
  String get pairingConfiguring => 'Configuring...';

  @override
  String get pairingConfiguringTitle => 'Configuring Device';

  @override
  String get pairingManualTitle => 'Manual Connection';

  @override
  String pairingManualSub(String ssid) {
    return 'Auto-connect failed\nConnect to $ssid from WiFi settings';
  }

  @override
  String get pairingStep1 => 'Open WiFi Settings';

  @override
  String pairingStep2(String ssid) {
    return 'Connect to $ssid';
  }

  @override
  String get pairingStep3 => 'Password: empty (no password required)';

  @override
  String get pairingStep4 => 'Return to the app and tap Confirm';

  @override
  String get pairingOpenWifi => 'Open WiFi Settings';

  @override
  String get pairingConfirmedBtn => 'Connected ✓ Confirm';

  @override
  String get pairingEnterInfoTitle => 'Device Details';

  @override
  String get pairingEnterInfoSub =>
      'Enter device information to complete pairing';

  @override
  String get pairingDeviceNameLabel => 'Device Name';

  @override
  String get pairingDeviceNameHint => 'e.g. Living Room Light';

  @override
  String get pairingSsidLabel => 'Network Name (SSID)';

  @override
  String get pairingSsidHint => 'Your WiFi network name';

  @override
  String get pairingPasswordLabel => 'Network Password';

  @override
  String get pairingPasswordHint => 'WiFi password';

  @override
  String get pairingRoomLabel => 'Room';

  @override
  String get pairingIconLabel => 'Icon';

  @override
  String get pairingConfigureBtn => 'Connect Device';

  @override
  String get pairingSsidRequired => 'Network name is required!';

  @override
  String get pairingDoneTitle => 'Paired Successfully! 🎉';

  @override
  String pairingDoneSub(String name) {
    return '$name has been added to your smart home';
  }

  @override
  String get pairingDeviceWillAppear =>
      'Device will appear on the dashboard once connected';

  @override
  String get pairingAddAnother => 'Add Another Device';

  @override
  String get pairingGoHome => 'Go to Home';

  @override
  String get pairingAddScreenTitle => 'Add Device';

  @override
  String get pairingDiscoveredDevices => 'Discovered Devices';

  @override
  String get pairingNoDevicesFound => 'No devices found';

  @override
  String get pairingNoDevicesFoundSub =>
      'Make sure the device is on the same WiFi network';

  @override
  String get pairingDeviceKeyLabel => 'Device Key';

  @override
  String get pairingDeviceKeyHint => 'Key from initial setup';

  @override
  String get pairingAddBtn => 'Add Device ✓';

  @override
  String get pairingConnectedBadge => 'Connected';

  @override
  String get pairingSelectHint => 'Select';

  @override
  String get pairingAddSuccess => 'Device added successfully! 🎉';

  @override
  String get pairingManualDialogTitle => 'Connect to Network Manually';

  @override
  String get pairingManualDialogBody =>
      'Auto-connect failed\nManually connect to network:';

  @override
  String get pairingManualDialogReturn =>
      'Then return to the app and tap Continue';

  @override
  String get pairingOpenSettings => 'Open Settings';

  @override
  String get pairingContinue => 'Continue';

  @override
  String pairingWifiRequired(String ssid) {
    return 'You must connect to \"$ssid\" first';
  }

  @override
  String get pairingRoomLiving => 'Living Room';

  @override
  String get pairingRoomBedroom => 'Bedroom';

  @override
  String get pairingRoomKitchen => 'Kitchen';

  @override
  String get pairingRoomBathroom => 'Bathroom';

  @override
  String get pairingRoomKids => 'Kids Room';

  @override
  String get historyTitle => 'Command Log';

  @override
  String get historyEmpty => 'No records yet.';

  @override
  String historyViaVoice(String action) {
    return '$action via Voice';
  }

  @override
  String historyManually(String action) {
    return '$action manually';
  }

  @override
  String get statsDevices => 'Devices';

  @override
  String get statsScenes => 'Scenes';

  @override
  String get statsSchedules => 'Schedules';

  @override
  String get splashTagline => 'SMART HOME ECOSYSTEM';

  @override
  String get scheduleToday => 'Today';

  @override
  String get scheduleTomorrow => 'Tomorrow';

  @override
  String get scheduleAm => 'AM';

  @override
  String get schedulePm => 'PM';

  @override
  String get scheduleMinuteAbbr => 'min';

  @override
  String get scheduleMinuteUnit => 'min';

  @override
  String get scheduleEnableToggle => 'Enable Automation';

  @override
  String get scheduleSelectWeekday => 'Select at least one day';

  @override
  String get scheduleCountdownRange => '1 min — 4 hours';

  @override
  String get greetingMorning => 'Good morning,';

  @override
  String get greetingAfternoon => 'Good afternoon,';

  @override
  String get greetingEvening => 'Good evening,';

  @override
  String get dashboardConnected => 'HOME · CONNECTED';

  @override
  String get view3D => '3D';

  @override
  String get roomStatusOff => 'OFF';

  @override
  String get noDevicesConnected => 'No devices connected';

  @override
  String devicesActiveCount(int active, int total) {
    return '$active/$total active';
  }

  @override
  String get camerasSection => 'Cameras';

  @override
  String get camerasSubtitleAr => 'الكاميرات المباشرة';

  @override
  String get newLabel => 'New';

  @override
  String get onlineLabel => 'ONLINE';

  @override
  String get homeCalm => 'The home is calm.';

  @override
  String get devicesWorkingNow => 'active';

  @override
  String get allSystemsNominal => 'All systems nominal.';

  @override
  String get talkToEva => 'Talk to EVA';

  @override
  String get metricInside => 'INSIDE';

  @override
  String get metricOutside => 'OUTSIDE';

  @override
  String get metricAir => 'AIR';

  @override
  String get metricAirExcellent => 'Excellent';

  @override
  String get sceneTapActivate => 'Tap to activate';

  @override
  String get sceneOnTapDeactivate => 'ON · Tap to deactivate';

  @override
  String devicePlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'devices',
      one: 'device',
    );
    return '$_temp0';
  }

  @override
  String get cameraNoSignal => 'NO SIGNAL';

  @override
  String get cameraTapToConnect => 'Tap to connect';

  @override
  String get cameraFrontDoor => 'Front Door';

  @override
  String get cameraLivingRoom => 'Living Room';

  @override
  String get cameraGarage => 'Garage';

  @override
  String get cameraGarden => 'Garden';

  @override
  String get sceneSleepName => 'Sleep Mode';

  @override
  String get sceneMorningName => 'Good Morning';

  @override
  String get sceneCinemaName => 'Cinema Mode';

  @override
  String get sceneLeavingName => 'Leave Home';
}
