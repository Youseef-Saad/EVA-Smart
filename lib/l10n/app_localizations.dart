import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EVA Smart'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get navVoice;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get navRooms;

  /// No description provided for @navScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get navScenes;

  /// No description provided for @navSchedules.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedules;

  /// No description provided for @notifClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get notifClearAll;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notifEmpty;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @deviceOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get deviceOn;

  /// No description provided for @deviceOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get deviceOff;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello 👋'**
  String get greeting;

  /// No description provided for @floorPlanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Floor Plan'**
  String get floorPlanTooltip;

  /// No description provided for @manageRoomsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manage Rooms'**
  String get manageRoomsTooltip;

  /// No description provided for @allRoomsFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allRoomsFilter;

  /// No description provided for @unassignedFilter.
  ///
  /// In en, this message translates to:
  /// **'📦 No Room'**
  String get unassignedFilter;

  /// No description provided for @quickScenes.
  ///
  /// In en, this message translates to:
  /// **'QUICK SCENES'**
  String get quickScenes;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All →'**
  String get viewAll;

  /// No description provided for @networkConnected.
  ///
  /// In en, this message translates to:
  /// **'Network connected'**
  String get networkConnected;

  /// No description provided for @onlineCount.
  ///
  /// In en, this message translates to:
  /// **'{count} On'**
  String onlineCount(int count);

  /// No description provided for @deviceTotalCount.
  ///
  /// In en, this message translates to:
  /// **'/ {count} devices'**
  String deviceTotalCount(int count);

  /// No description provided for @devicesSection.
  ///
  /// In en, this message translates to:
  /// **'DEVICES'**
  String get devicesSection;

  /// No description provided for @noDevicesYet.
  ///
  /// In en, this message translates to:
  /// **'No devices yet'**
  String get noDevicesYet;

  /// No description provided for @addDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to pair your devices'**
  String get addDeviceHint;

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add Device'**
  String get addDevice;

  /// No description provided for @allDevicesAssigned.
  ///
  /// In en, this message translates to:
  /// **'All devices are assigned to rooms'**
  String get allDevicesAssigned;

  /// No description provided for @noDevicesInFilter.
  ///
  /// In en, this message translates to:
  /// **'No devices match this filter'**
  String get noDevicesInFilter;

  /// No description provided for @noDevicesInRoom.
  ///
  /// In en, this message translates to:
  /// **'No devices in {roomName}'**
  String noDevicesInRoom(String roomName);

  /// No description provided for @executingShort.
  ///
  /// In en, this message translates to:
  /// **'Running...'**
  String get executingShort;

  /// No description provided for @tapToRun.
  ///
  /// In en, this message translates to:
  /// **'Tap to run'**
  String get tapToRun;

  /// No description provided for @nothingToExecute.
  ///
  /// In en, this message translates to:
  /// **'Nothing to execute'**
  String get nothingToExecute;

  /// No description provided for @scenePartialResult.
  ///
  /// In en, this message translates to:
  /// **'{success} ok · {failed} failed'**
  String scenePartialResult(int success, int failed);

  /// No description provided for @sceneExecuted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" executed ✓'**
  String sceneExecuted(String name);

  /// No description provided for @roomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get roomsTitle;

  /// No description provided for @roomsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{rooms} rooms · {devices} devices'**
  String roomsSubtitle(int rooms, int devices);

  /// No description provided for @addRoom.
  ///
  /// In en, this message translates to:
  /// **'New Room'**
  String get addRoom;

  /// No description provided for @editRoom.
  ///
  /// In en, this message translates to:
  /// **'Edit Room'**
  String get editRoom;

  /// No description provided for @deleteRoom.
  ///
  /// In en, this message translates to:
  /// **'Delete Room'**
  String get deleteRoom;

  /// No description provided for @openRoom.
  ///
  /// In en, this message translates to:
  /// **'Open Room'**
  String get openRoom;

  /// No description provided for @confirmDeleteRoom.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String confirmDeleteRoom(String name);

  /// No description provided for @willUnassignDevices.
  ///
  /// In en, this message translates to:
  /// **'Will unassign {count} device(s)'**
  String willUnassignDevices(int count);

  /// No description provided for @turnAllOff.
  ///
  /// In en, this message translates to:
  /// **'Turn All Off'**
  String get turnAllOff;

  /// No description provided for @turnOffAll.
  ///
  /// In en, this message translates to:
  /// **'Turn Off All ({count} on)'**
  String turnOffAll(int count);

  /// No description provided for @roomDeviceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} devices'**
  String roomDeviceCount(int count);

  /// No description provided for @onCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} on'**
  String onCountBadge(int count);

  /// No description provided for @devicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{devices} devices · {on} on'**
  String devicesSubtitle(int devices, int on);

  /// No description provided for @noRoom.
  ///
  /// In en, this message translates to:
  /// **'No Room'**
  String get noRoom;

  /// No description provided for @unassignedSection.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedSection;

  /// No description provided for @dragHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press a device and drop it on a room'**
  String get dragHint;

  /// No description provided for @dragToAssign.
  ///
  /// In en, this message translates to:
  /// **'Drag to assign room'**
  String get dragToAssign;

  /// No description provided for @assignRoom.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get assignRoom;

  /// No description provided for @moveToAnotherRoom.
  ///
  /// In en, this message translates to:
  /// **'Move to Another Room'**
  String get moveToAnotherRoom;

  /// No description provided for @removeFromRoom.
  ///
  /// In en, this message translates to:
  /// **'Remove from Room'**
  String get removeFromRoom;

  /// No description provided for @moveDeviceTo.
  ///
  /// In en, this message translates to:
  /// **'Move \"{name}\" to'**
  String moveDeviceTo(String name);

  /// No description provided for @deviceMovedTo.
  ///
  /// In en, this message translates to:
  /// **'\"{device}\" moved to {room}'**
  String deviceMovedTo(String device, String room);

  /// No description provided for @allDevicesTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'All devices in {room} turned off'**
  String allDevicesTurnedOff(String room);

  /// No description provided for @noRoomsYet.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet'**
  String get noRoomsYet;

  /// No description provided for @addRoomHint.
  ///
  /// In en, this message translates to:
  /// **'Add a room to organize your devices'**
  String get addRoomHint;

  /// No description provided for @noDevicesInThisRoom.
  ///
  /// In en, this message translates to:
  /// **'No devices in this room'**
  String get noDevicesInThisRoom;

  /// No description provided for @roomNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Room Name'**
  String get roomNameLabel;

  /// No description provided for @roomNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bedroom'**
  String get roomNameHint;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @createRoom.
  ///
  /// In en, this message translates to:
  /// **'Create Room'**
  String get createRoom;

  /// No description provided for @scenesTitle.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get scenesTitle;

  /// No description provided for @scenesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{custom} custom · {builtin} ready'**
  String scenesSubtitle(int custom, int builtin);

  /// No description provided for @addScene.
  ///
  /// In en, this message translates to:
  /// **'New Scene'**
  String get addScene;

  /// No description provided for @editScene.
  ///
  /// In en, this message translates to:
  /// **'Edit Scene'**
  String get editScene;

  /// No description provided for @deleteScene.
  ///
  /// In en, this message translates to:
  /// **'Delete Scene'**
  String get deleteScene;

  /// No description provided for @confirmDeleteScene.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String confirmDeleteScene(String name);

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone'**
  String get cannotUndo;

  /// No description provided for @runScene.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get runScene;

  /// No description provided for @runningScene.
  ///
  /// In en, this message translates to:
  /// **'Running...'**
  String get runningScene;

  /// No description provided for @builtInBadge.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get builtInBadge;

  /// No description provided for @builtInSection.
  ///
  /// In en, this message translates to:
  /// **'Ready Scenes'**
  String get builtInSection;

  /// No description provided for @noScenesYet.
  ///
  /// In en, this message translates to:
  /// **'No scenes yet'**
  String get noScenesYet;

  /// No description provided for @addSceneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create a custom scene'**
  String get addSceneHint;

  /// No description provided for @scenesDeviceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} devices'**
  String scenesDeviceCount(int count);

  /// No description provided for @sceneSleepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off all devices'**
  String get sceneSleepSubtitle;

  /// No description provided for @sceneMorningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Activate bedroom & kitchen'**
  String get sceneMorningSubtitle;

  /// No description provided for @sceneCinemaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dim the lights'**
  String get sceneCinemaSubtitle;

  /// No description provided for @sceneLeavingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn everything off'**
  String get sceneLeavingSubtitle;

  /// No description provided for @sceneAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automated scene'**
  String get sceneAutoSubtitle;

  /// No description provided for @sceneNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Scene Name'**
  String get sceneNameLabel;

  /// No description provided for @sceneNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Relaxation Time'**
  String get sceneNameHint;

  /// No description provided for @deviceActionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Device Actions'**
  String get deviceActionsLabel;

  /// No description provided for @deviceActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what happens to each device when the scene runs'**
  String get deviceActionsHint;

  /// No description provided for @devicesSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} devices selected'**
  String devicesSelectedCount(int count);

  /// No description provided for @noDevicesAdded.
  ///
  /// In en, this message translates to:
  /// **'No devices added'**
  String get noDevicesAdded;

  /// No description provided for @scenePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get scenePreviewLabel;

  /// No description provided for @sceneNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a scene name'**
  String get sceneNameRequired;

  /// No description provided for @saveScene.
  ///
  /// In en, this message translates to:
  /// **'Save Scene'**
  String get saveScene;

  /// No description provided for @actionOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get actionOff;

  /// No description provided for @actionOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get actionOn;

  /// No description provided for @floorPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Floor Plan'**
  String get floorPlanTitle;

  /// No description provided for @floorPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add rooms to view the floor plan'**
  String get floorPlanEmpty;

  /// No description provided for @floorPlanEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Rooms to Display'**
  String get floorPlanEmptyTitle;

  /// No description provided for @floorPlanEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add rooms from the Rooms screen\nto see your floor plan here'**
  String get floorPlanEmptySubtitle;

  /// No description provided for @goToRooms.
  ///
  /// In en, this message translates to:
  /// **'Manage Rooms'**
  String get goToRooms;

  /// No description provided for @liveIndicator.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveIndicator;

  /// No description provided for @devicesOnLegend.
  ///
  /// In en, this message translates to:
  /// **'Devices On'**
  String get devicesOnLegend;

  /// No description provided for @devicesOffLegend.
  ///
  /// In en, this message translates to:
  /// **'Devices Off'**
  String get devicesOffLegend;

  /// No description provided for @pinchZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch · Zoom · Pan'**
  String get pinchZoomHint;

  /// No description provided for @floorPlanHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{rooms} rooms · {on} on / {total} devices'**
  String floorPlanHeaderSubtitle(int rooms, int on, int total);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @generalSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// No description provided for @autoRefreshLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-refresh device status'**
  String get autoRefreshLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @arabicOption.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabicOption;

  /// No description provided for @englishOption.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishOption;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'EVA Smart v1.0\n\nDeveloped with EVA Team for Graduation project.'**
  String get aboutText;

  /// No description provided for @aboutDevText.
  ///
  /// In en, this message translates to:
  /// **'Developed with EVA Team for Graduation project.'**
  String get aboutDevText;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn On'**
  String get turnOn;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Off'**
  String get turnOff;

  /// No description provided for @renameDevice.
  ///
  /// In en, this message translates to:
  /// **'Rename Device'**
  String get renameDevice;

  /// No description provided for @deleteDevice.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteDevice;

  /// No description provided for @favoritesSection.
  ///
  /// In en, this message translates to:
  /// **'FAVORITES'**
  String get favoritesSection;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavorites;

  /// No description provided for @addFavoritesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap ★ on a device card to add here'**
  String get addFavoritesHint;

  /// No description provided for @totalDevicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalDevicesLabel;

  /// No description provided for @onlineDevicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineDevicesLabel;

  /// No description provided for @offlineDevicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineDevicesLabel;

  /// No description provided for @lastSeenLabel.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeenLabel;

  /// No description provided for @neverSeen.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get neverSeen;

  /// No description provided for @refreshLabel.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshLabel;

  /// No description provided for @recentActivitySection.
  ///
  /// In en, this message translates to:
  /// **'RECENT ACTIVITY'**
  String get recentActivitySection;

  /// No description provided for @noRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get noRecentActivity;

  /// No description provided for @viewGridTooltip.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get viewGridTooltip;

  /// No description provided for @viewListTooltip.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewListTooltip;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @refreshedMessage.
  ///
  /// In en, this message translates to:
  /// **'Devices refreshed'**
  String get refreshedMessage;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice Assistant'**
  String get voiceTitle;

  /// No description provided for @voiceReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Say \"Hi EVA\" to wake up'**
  String get voiceReadyHint;

  /// No description provided for @voiceTapHint.
  ///
  /// In en, this message translates to:
  /// **'or tap to speak'**
  String get voiceTapHint;

  /// No description provided for @voiceListeningHint.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak now'**
  String get voiceListeningHint;

  /// No description provided for @voiceProcessingHint.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get voiceProcessingHint;

  /// No description provided for @voiceSpeakingHint.
  ///
  /// In en, this message translates to:
  /// **'EVA is speaking'**
  String get voiceSpeakingHint;

  /// No description provided for @voiceStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get voiceStatusReady;

  /// No description provided for @voiceStatusListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get voiceStatusListening;

  /// No description provided for @voiceStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get voiceStatusProcessing;

  /// No description provided for @voiceStatusSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get voiceStatusSpeaking;

  /// No description provided for @voiceYouLabel.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get voiceYouLabel;

  /// No description provided for @voiceEvaLabel.
  ///
  /// In en, this message translates to:
  /// **'EVA'**
  String get voiceEvaLabel;

  /// No description provided for @voiceNoMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone unavailable'**
  String get voiceNoMic;

  /// No description provided for @voiceSuggestTurnOnAll.
  ///
  /// In en, this message translates to:
  /// **'Turn on all'**
  String get voiceSuggestTurnOnAll;

  /// No description provided for @voiceSuggestTurnOffAll.
  ///
  /// In en, this message translates to:
  /// **'Turn off all'**
  String get voiceSuggestTurnOffAll;

  /// No description provided for @voiceSuggestWhatsOn.
  ///
  /// In en, this message translates to:
  /// **'What\'s on?'**
  String get voiceSuggestWhatsOn;

  /// No description provided for @voiceSuggestSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep mode'**
  String get voiceSuggestSleep;

  /// No description provided for @voiceSuggestCinema.
  ///
  /// In en, this message translates to:
  /// **'Cinema'**
  String get voiceSuggestCinema;

  /// No description provided for @voiceSuggestMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get voiceSuggestMorning;

  /// No description provided for @profileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSection;

  /// No description provided for @userNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get userNameLabel;

  /// No description provided for @userNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmad'**
  String get userNameHint;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editProfile;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @darkModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkModeLabel;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @notificationsToggle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get notificationsToggle;

  /// No description provided for @fcmTokenSection.
  ///
  /// In en, this message translates to:
  /// **'Push Token'**
  String get fcmTokenSection;

  /// No description provided for @fcmTokenCopied.
  ///
  /// In en, this message translates to:
  /// **'Token copied'**
  String get fcmTokenCopied;

  /// No description provided for @firebaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Add google-services.json to enable push notifications'**
  String get firebaseNotConfigured;

  /// No description provided for @dangerSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dangerSection;

  /// No description provided for @resetAppData.
  ///
  /// In en, this message translates to:
  /// **'Reset App Data'**
  String get resetAppData;

  /// No description provided for @resetAppConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset all app data?'**
  String get resetAppConfirm;

  /// No description provided for @resetAppWarning.
  ///
  /// In en, this message translates to:
  /// **'This will delete all devices, rooms, scenes, and logs.'**
  String get resetAppWarning;

  /// No description provided for @resetConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetConfirmButton;

  /// No description provided for @resetSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'App data cleared'**
  String get resetSuccessMessage;

  /// No description provided for @schedulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Automations'**
  String get schedulesTitle;

  /// No description provided for @schedulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{active} active · {total} total'**
  String schedulesSubtitle(int active, int total);

  /// No description provided for @schedulesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Automations'**
  String get schedulesTooltip;

  /// No description provided for @noSchedulesYet.
  ///
  /// In en, this message translates to:
  /// **'No automations yet'**
  String get noSchedulesYet;

  /// No description provided for @noSchedulesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to schedule devices, scenes, or rooms'**
  String get noSchedulesHint;

  /// No description provided for @noActiveSchedules.
  ///
  /// In en, this message translates to:
  /// **'No active automations'**
  String get noActiveSchedules;

  /// No description provided for @addSchedule.
  ///
  /// In en, this message translates to:
  /// **'New Automation'**
  String get addSchedule;

  /// No description provided for @createSchedule.
  ///
  /// In en, this message translates to:
  /// **'Create Automation'**
  String get createSchedule;

  /// No description provided for @editSchedule.
  ///
  /// In en, this message translates to:
  /// **'Edit Automation'**
  String get editSchedule;

  /// No description provided for @deleteSchedule.
  ///
  /// In en, this message translates to:
  /// **'Delete Automation'**
  String get deleteSchedule;

  /// No description provided for @confirmDeleteSchedule.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String confirmDeleteSchedule(String name);

  /// No description provided for @scheduleEnabled.
  ///
  /// In en, this message translates to:
  /// **'Automation enabled'**
  String get scheduleEnabled;

  /// No description provided for @scheduleDisabled.
  ///
  /// In en, this message translates to:
  /// **'Automation disabled'**
  String get scheduleDisabled;

  /// No description provided for @scheduleActiveTab.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get scheduleActiveTab;

  /// No description provided for @scheduleAllTab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scheduleAllTab;

  /// No description provided for @scheduleNextRunLabel.
  ///
  /// In en, this message translates to:
  /// **'Next run'**
  String get scheduleNextRunLabel;

  /// No description provided for @scheduleLastRunLabel.
  ///
  /// In en, this message translates to:
  /// **'Last run'**
  String get scheduleLastRunLabel;

  /// No description provided for @scheduleNeverRan.
  ///
  /// In en, this message translates to:
  /// **'Never ran'**
  String get scheduleNeverRan;

  /// No description provided for @scheduleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get scheduleNameLabel;

  /// No description provided for @scheduleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Night lights off'**
  String get scheduleNameHint;

  /// No description provided for @scheduleNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get scheduleNameRequired;

  /// No description provided for @scheduleTargetTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get scheduleTargetTypeLabel;

  /// No description provided for @scheduleTypeDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get scheduleTypeDevice;

  /// No description provided for @scheduleTypeScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get scheduleTypeScene;

  /// No description provided for @scheduleTypeRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get scheduleTypeRoom;

  /// No description provided for @scheduleTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Select target'**
  String get scheduleTargetLabel;

  /// No description provided for @scheduleNoTargets.
  ///
  /// In en, this message translates to:
  /// **'No items available'**
  String get scheduleNoTargets;

  /// No description provided for @scheduleActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get scheduleActionLabel;

  /// No description provided for @scheduleActionOn.
  ///
  /// In en, this message translates to:
  /// **'Turn On'**
  String get scheduleActionOn;

  /// No description provided for @scheduleActionOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Off'**
  String get scheduleActionOff;

  /// No description provided for @scheduleRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get scheduleRepeatLabel;

  /// No description provided for @scheduleRepeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get scheduleRepeatOnce;

  /// No description provided for @scheduleRepeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get scheduleRepeatDaily;

  /// No description provided for @scheduleRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get scheduleRepeatWeekly;

  /// No description provided for @scheduleRepeatCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get scheduleRepeatCountdown;

  /// No description provided for @scheduleTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get scheduleTimeLabel;

  /// No description provided for @scheduleDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scheduleDateLabel;

  /// No description provided for @scheduleWeekdaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get scheduleWeekdaysLabel;

  /// No description provided for @scheduleCountdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Turn off after'**
  String get scheduleCountdownLabel;

  /// No description provided for @scheduleCountdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String scheduleCountdownMinutes(int n);

  /// No description provided for @scheduleSunTriggerLabel.
  ///
  /// In en, this message translates to:
  /// **'Use sun-based time'**
  String get scheduleSunTriggerLabel;

  /// No description provided for @scheduleSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get scheduleSunrise;

  /// No description provided for @scheduleSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get scheduleSunset;

  /// No description provided for @scheduleSunOffsetLabel.
  ///
  /// In en, this message translates to:
  /// **'Offset (minutes)'**
  String get scheduleSunOffsetLabel;

  /// No description provided for @scheduleTimeModeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed time'**
  String get scheduleTimeModeFixed;

  /// No description provided for @scheduleTimeSun.
  ///
  /// In en, this message translates to:
  /// **'Sun event'**
  String get scheduleTimeSun;

  /// No description provided for @scheduleCreated.
  ///
  /// In en, this message translates to:
  /// **'Automation created'**
  String get scheduleCreated;

  /// No description provided for @scheduleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Automation updated'**
  String get scheduleUpdated;

  /// No description provided for @saveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveSchedule;

  /// No description provided for @scheduleCountdownActive.
  ///
  /// In en, this message translates to:
  /// **'Active · {m}m left'**
  String scheduleCountdownActive(int m);

  /// No description provided for @scheduleRepeatDesc.
  ///
  /// In en, this message translates to:
  /// **'{repeat} · {time}'**
  String scheduleRepeatDesc(String repeat, String time);

  /// No description provided for @tapForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap for details'**
  String get tapForDetails;

  /// No description provided for @tapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open'**
  String get tapToOpen;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @errorLabel.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorLabel;

  /// No description provided for @pairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Device'**
  String get pairingTitle;

  /// No description provided for @pairingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your smart devices and take full control'**
  String get pairingSubtitle;

  /// No description provided for @pairingFirstTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'First Time Setup'**
  String get pairingFirstTimeTitle;

  /// No description provided for @pairingFirstTimeSub.
  ///
  /// In en, this message translates to:
  /// **'Connect EVA Smart to WiFi for the first time'**
  String get pairingFirstTimeSub;

  /// No description provided for @pairingAddDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Device'**
  String get pairingAddDeviceTitle;

  /// No description provided for @pairingAddDeviceSub.
  ///
  /// In en, this message translates to:
  /// **'Auto-discover Tasmota devices on your network'**
  String get pairingAddDeviceSub;

  /// No description provided for @pairingSameWifiHint.
  ///
  /// In en, this message translates to:
  /// **'All devices must be on the same WiFi network'**
  String get pairingSameWifiHint;

  /// No description provided for @pairingScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Searching for Devices'**
  String get pairingScanTitle;

  /// No description provided for @pairingScanSub.
  ///
  /// In en, this message translates to:
  /// **'Scanning your local network for Tasmota devices'**
  String get pairingScanSub;

  /// No description provided for @pairingScanInProgress.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get pairingScanInProgress;

  /// No description provided for @pairingScanScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned {scanned} of {total}'**
  String pairingScanScanned(int scanned, int total);

  /// No description provided for @pairingManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual Entry'**
  String get pairingManualEntry;

  /// No description provided for @pairingNoDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'No Devices Found'**
  String get pairingNoDeviceTitle;

  /// No description provided for @pairingNoDeviceSub.
  ///
  /// In en, this message translates to:
  /// **'Make sure the device is on and broadcasting tasmota-XXXX'**
  String get pairingNoDeviceSub;

  /// No description provided for @pairingScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get pairingScanAgain;

  /// No description provided for @pairingSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Device'**
  String get pairingSelectTitle;

  /// No description provided for @pairingSelectSub.
  ///
  /// In en, this message translates to:
  /// **'Found {count} device(s)'**
  String pairingSelectSub(int count);

  /// No description provided for @pairingTapToConnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to connect'**
  String get pairingTapToConnect;

  /// No description provided for @pairingConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get pairingConnecting;

  /// No description provided for @pairingConnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Device'**
  String get pairingConnectingTitle;

  /// No description provided for @pairingConfiguring.
  ///
  /// In en, this message translates to:
  /// **'Configuring...'**
  String get pairingConfiguring;

  /// No description provided for @pairingConfiguringTitle.
  ///
  /// In en, this message translates to:
  /// **'Configuring Device'**
  String get pairingConfiguringTitle;

  /// No description provided for @pairingManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual Connection'**
  String get pairingManualTitle;

  /// No description provided for @pairingManualSub.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect failed\nConnect to {ssid} from WiFi settings'**
  String pairingManualSub(String ssid);

  /// No description provided for @pairingStep1.
  ///
  /// In en, this message translates to:
  /// **'Open WiFi Settings'**
  String get pairingStep1;

  /// No description provided for @pairingStep2.
  ///
  /// In en, this message translates to:
  /// **'Connect to {ssid}'**
  String pairingStep2(String ssid);

  /// No description provided for @pairingStep3.
  ///
  /// In en, this message translates to:
  /// **'Password: empty (no password required)'**
  String get pairingStep3;

  /// No description provided for @pairingStep4.
  ///
  /// In en, this message translates to:
  /// **'Return to the app and tap Confirm'**
  String get pairingStep4;

  /// No description provided for @pairingOpenWifi.
  ///
  /// In en, this message translates to:
  /// **'Open WiFi Settings'**
  String get pairingOpenWifi;

  /// No description provided for @pairingConfirmedBtn.
  ///
  /// In en, this message translates to:
  /// **'Connected ✓ Confirm'**
  String get pairingConfirmedBtn;

  /// No description provided for @pairingEnterInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Details'**
  String get pairingEnterInfoTitle;

  /// No description provided for @pairingEnterInfoSub.
  ///
  /// In en, this message translates to:
  /// **'Enter device information to complete pairing'**
  String get pairingEnterInfoSub;

  /// No description provided for @pairingDeviceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Device Name'**
  String get pairingDeviceNameLabel;

  /// No description provided for @pairingDeviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Living Room Light'**
  String get pairingDeviceNameHint;

  /// No description provided for @pairingSsidLabel.
  ///
  /// In en, this message translates to:
  /// **'Network Name (SSID)'**
  String get pairingSsidLabel;

  /// No description provided for @pairingSsidHint.
  ///
  /// In en, this message translates to:
  /// **'Your WiFi network name'**
  String get pairingSsidHint;

  /// No description provided for @pairingPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Network Password'**
  String get pairingPasswordLabel;

  /// No description provided for @pairingPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'WiFi password'**
  String get pairingPasswordHint;

  /// No description provided for @pairingRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get pairingRoomLabel;

  /// No description provided for @pairingIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get pairingIconLabel;

  /// No description provided for @pairingConfigureBtn.
  ///
  /// In en, this message translates to:
  /// **'Connect Device'**
  String get pairingConfigureBtn;

  /// No description provided for @pairingSsidRequired.
  ///
  /// In en, this message translates to:
  /// **'Network name is required!'**
  String get pairingSsidRequired;

  /// No description provided for @pairingDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Paired Successfully! 🎉'**
  String get pairingDoneTitle;

  /// No description provided for @pairingDoneSub.
  ///
  /// In en, this message translates to:
  /// **'{name} has been added to your smart home'**
  String pairingDoneSub(String name);

  /// No description provided for @pairingDeviceWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Device will appear on the dashboard once connected'**
  String get pairingDeviceWillAppear;

  /// No description provided for @pairingAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add Another Device'**
  String get pairingAddAnother;

  /// No description provided for @pairingGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get pairingGoHome;

  /// No description provided for @pairingAddScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Device'**
  String get pairingAddScreenTitle;

  /// No description provided for @pairingDiscoveredDevices.
  ///
  /// In en, this message translates to:
  /// **'Discovered Devices'**
  String get pairingDiscoveredDevices;

  /// No description provided for @pairingNoDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get pairingNoDevicesFound;

  /// No description provided for @pairingNoDevicesFoundSub.
  ///
  /// In en, this message translates to:
  /// **'Make sure the device is on the same WiFi network'**
  String get pairingNoDevicesFoundSub;

  /// No description provided for @pairingDeviceKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Device Key'**
  String get pairingDeviceKeyLabel;

  /// No description provided for @pairingDeviceKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Key from initial setup'**
  String get pairingDeviceKeyHint;

  /// No description provided for @pairingAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Device ✓'**
  String get pairingAddBtn;

  /// No description provided for @pairingConnectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get pairingConnectedBadge;

  /// No description provided for @pairingSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get pairingSelectHint;

  /// No description provided for @pairingAddSuccess.
  ///
  /// In en, this message translates to:
  /// **'Device added successfully! 🎉'**
  String get pairingAddSuccess;

  /// No description provided for @pairingManualDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to Network Manually'**
  String get pairingManualDialogTitle;

  /// No description provided for @pairingManualDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect failed\nManually connect to network:'**
  String get pairingManualDialogBody;

  /// No description provided for @pairingManualDialogReturn.
  ///
  /// In en, this message translates to:
  /// **'Then return to the app and tap Continue'**
  String get pairingManualDialogReturn;

  /// No description provided for @pairingOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get pairingOpenSettings;

  /// No description provided for @pairingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pairingContinue;

  /// No description provided for @pairingWifiRequired.
  ///
  /// In en, this message translates to:
  /// **'You must connect to \"{ssid}\" first'**
  String pairingWifiRequired(String ssid);

  /// No description provided for @pairingRoomLiving.
  ///
  /// In en, this message translates to:
  /// **'Living Room'**
  String get pairingRoomLiving;

  /// No description provided for @pairingRoomBedroom.
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get pairingRoomBedroom;

  /// No description provided for @pairingRoomKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get pairingRoomKitchen;

  /// No description provided for @pairingRoomBathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get pairingRoomBathroom;

  /// No description provided for @pairingRoomKids.
  ///
  /// In en, this message translates to:
  /// **'Kids Room'**
  String get pairingRoomKids;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Command Log'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet.'**
  String get historyEmpty;

  /// No description provided for @historyViaVoice.
  ///
  /// In en, this message translates to:
  /// **'{action} via Voice'**
  String historyViaVoice(String action);

  /// No description provided for @historyManually.
  ///
  /// In en, this message translates to:
  /// **'{action} manually'**
  String historyManually(String action);

  /// No description provided for @statsDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get statsDevices;

  /// No description provided for @statsScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get statsScenes;

  /// No description provided for @statsSchedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get statsSchedules;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'SMART HOME ECOSYSTEM'**
  String get splashTagline;

  /// No description provided for @scheduleToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get scheduleToday;

  /// No description provided for @scheduleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get scheduleTomorrow;

  /// No description provided for @scheduleAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get scheduleAm;

  /// No description provided for @schedulePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get schedulePm;

  /// No description provided for @scheduleMinuteAbbr.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get scheduleMinuteAbbr;

  /// No description provided for @scheduleMinuteUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get scheduleMinuteUnit;

  /// No description provided for @scheduleEnableToggle.
  ///
  /// In en, this message translates to:
  /// **'Enable Automation'**
  String get scheduleEnableToggle;

  /// No description provided for @scheduleSelectWeekday.
  ///
  /// In en, this message translates to:
  /// **'Select at least one day'**
  String get scheduleSelectWeekday;

  /// No description provided for @scheduleCountdownRange.
  ///
  /// In en, this message translates to:
  /// **'1 min — 4 hours'**
  String get scheduleCountdownRange;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get greetingEvening;

  /// No description provided for @dashboardConnected.
  ///
  /// In en, this message translates to:
  /// **'HOME · CONNECTED'**
  String get dashboardConnected;

  /// No description provided for @view3D.
  ///
  /// In en, this message translates to:
  /// **'3D'**
  String get view3D;

  /// No description provided for @roomStatusOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get roomStatusOff;

  /// No description provided for @noDevicesConnected.
  ///
  /// In en, this message translates to:
  /// **'No devices connected'**
  String get noDevicesConnected;

  /// No description provided for @devicesActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{active}/{total} active'**
  String devicesActiveCount(int active, int total);

  /// No description provided for @camerasSection.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get camerasSection;

  /// No description provided for @camerasSubtitleAr.
  ///
  /// In en, this message translates to:
  /// **'الكاميرات المباشرة'**
  String get camerasSubtitleAr;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @onlineLabel.
  ///
  /// In en, this message translates to:
  /// **'ONLINE'**
  String get onlineLabel;

  /// No description provided for @homeCalm.
  ///
  /// In en, this message translates to:
  /// **'The home is calm.'**
  String get homeCalm;

  /// No description provided for @devicesWorkingNow.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get devicesWorkingNow;

  /// No description provided for @allSystemsNominal.
  ///
  /// In en, this message translates to:
  /// **'All systems nominal.'**
  String get allSystemsNominal;

  /// No description provided for @talkToEva.
  ///
  /// In en, this message translates to:
  /// **'Talk to EVA'**
  String get talkToEva;

  /// No description provided for @metricInside.
  ///
  /// In en, this message translates to:
  /// **'INSIDE'**
  String get metricInside;

  /// No description provided for @metricOutside.
  ///
  /// In en, this message translates to:
  /// **'OUTSIDE'**
  String get metricOutside;

  /// No description provided for @metricAir.
  ///
  /// In en, this message translates to:
  /// **'AIR'**
  String get metricAir;

  /// No description provided for @metricAirExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get metricAirExcellent;

  /// No description provided for @sceneTapActivate.
  ///
  /// In en, this message translates to:
  /// **'Tap to activate'**
  String get sceneTapActivate;

  /// No description provided for @sceneOnTapDeactivate.
  ///
  /// In en, this message translates to:
  /// **'ON · Tap to deactivate'**
  String get sceneOnTapDeactivate;

  /// No description provided for @devicePlural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{device} other{devices}}'**
  String devicePlural(int count);

  /// No description provided for @cameraNoSignal.
  ///
  /// In en, this message translates to:
  /// **'NO SIGNAL'**
  String get cameraNoSignal;

  /// No description provided for @cameraTapToConnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to connect'**
  String get cameraTapToConnect;

  /// No description provided for @cameraFrontDoor.
  ///
  /// In en, this message translates to:
  /// **'Front Door'**
  String get cameraFrontDoor;

  /// No description provided for @cameraLivingRoom.
  ///
  /// In en, this message translates to:
  /// **'Living Room'**
  String get cameraLivingRoom;

  /// No description provided for @cameraGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get cameraGarage;

  /// No description provided for @cameraGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get cameraGarden;

  /// No description provided for @sceneSleepName.
  ///
  /// In en, this message translates to:
  /// **'Sleep Mode'**
  String get sceneSleepName;

  /// No description provided for @sceneMorningName.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get sceneMorningName;

  /// No description provided for @sceneCinemaName.
  ///
  /// In en, this message translates to:
  /// **'Cinema Mode'**
  String get sceneCinemaName;

  /// No description provided for @sceneLeavingName.
  ///
  /// In en, this message translates to:
  /// **'Leave Home'**
  String get sceneLeavingName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
