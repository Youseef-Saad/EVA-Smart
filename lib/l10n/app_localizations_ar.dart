// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'EVA Smart';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAdd => 'إضافة';

  @override
  String get navVoice => 'صوت';

  @override
  String get navHistory => 'السجل';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navRooms => 'الغرف';

  @override
  String get navScenes => 'المشاهد';

  @override
  String get navSchedules => 'الجدولة';

  @override
  String get notifClearAll => 'مسح الكل';

  @override
  String get notifEmpty => 'لا توجد إشعارات';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get add => 'إضافة';

  @override
  String get rename => 'تعديل الاسم';

  @override
  String get close => 'إغلاق';

  @override
  String get deviceOn => 'شغّال';

  @override
  String get deviceOff => 'مطفي';

  @override
  String get greeting => 'مرحباً 👋';

  @override
  String get floorPlanTooltip => 'مخطط المنزل';

  @override
  String get manageRoomsTooltip => 'إدارة الغرف';

  @override
  String get allRoomsFilter => 'الكل';

  @override
  String get unassignedFilter => '📦 بدون غرفة';

  @override
  String get quickScenes => 'المشاهد السريعة';

  @override
  String get viewAll => 'عرض الكل ←';

  @override
  String get networkConnected => 'الشبكة متصلة';

  @override
  String onlineCount(int count) {
    return '$count شغّال';
  }

  @override
  String deviceTotalCount(int count) {
    return '/ $count جهاز';
  }

  @override
  String get devicesSection => 'الأجهزة';

  @override
  String get noDevicesYet => 'لا توجد أجهزة بعد';

  @override
  String get addDeviceHint => 'اضغط على إضافة لبدء ربط أجهزتك';

  @override
  String get addDevice => 'إضافة جهاز';

  @override
  String get allDevicesAssigned => 'جميع الأجهزة مخصصة لغرف';

  @override
  String get noDevicesInFilter => 'لا توجد أجهزة في هذا التصفية';

  @override
  String noDevicesInRoom(String roomName) {
    return 'لا توجد أجهزة في $roomName';
  }

  @override
  String get executingShort => 'جاري...';

  @override
  String get tapToRun => 'اضغط للتشغيل';

  @override
  String get nothingToExecute => 'لا يوجد شيء لتنفيذه';

  @override
  String scenePartialResult(int success, int failed) {
    return '$success نجح · $failed فشل';
  }

  @override
  String sceneExecuted(String name) {
    return 'تم تنفيذ \"$name\" ✓';
  }

  @override
  String get roomsTitle => 'الغرف';

  @override
  String roomsSubtitle(int rooms, int devices) {
    return '$rooms غرفة · $devices جهاز';
  }

  @override
  String get addRoom => 'غرفة جديدة';

  @override
  String get editRoom => 'تعديل الغرفة';

  @override
  String get deleteRoom => 'حذف الغرفة';

  @override
  String get openRoom => 'فتح الغرفة';

  @override
  String confirmDeleteRoom(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String willUnassignDevices(int count) {
    return 'سيتم إلغاء تخصيص $count جهاز';
  }

  @override
  String get turnAllOff => 'إطفاء الكل';

  @override
  String turnOffAll(int count) {
    return 'إيقاف الكل ($count شغّال)';
  }

  @override
  String roomDeviceCount(int count) {
    return '$count جهاز';
  }

  @override
  String onCountBadge(int count) {
    return '$count شغّال';
  }

  @override
  String devicesSubtitle(int devices, int on) {
    return '$devices جهاز · $on شغّال';
  }

  @override
  String get noRoom => 'بدون غرفة';

  @override
  String get unassignedSection => 'بدون غرفة';

  @override
  String get dragHint => 'اسحب الجهاز وأفلته فوق الغرفة المطلوبة';

  @override
  String get dragToAssign => 'اسحب لتعيين غرفة';

  @override
  String get assignRoom => 'تعيين';

  @override
  String get moveToAnotherRoom => 'نقل إلى غرفة أخرى';

  @override
  String get removeFromRoom => 'إزالة من الغرفة';

  @override
  String moveDeviceTo(String name) {
    return 'نقل \"$name\" إلى';
  }

  @override
  String deviceMovedTo(String device, String room) {
    return 'تم نقل \"$device\" إلى $room';
  }

  @override
  String allDevicesTurnedOff(String room) {
    return 'تم إيقاف جميع أجهزة $room';
  }

  @override
  String get noRoomsYet => 'لا توجد غرف بعد';

  @override
  String get addRoomHint => 'أضف غرفة لتنظيم أجهزتك';

  @override
  String get noDevicesInThisRoom => 'لا توجد أجهزة في هذه الغرفة';

  @override
  String get roomNameLabel => 'اسم الغرفة';

  @override
  String get roomNameHint => 'مثال: غرفة النوم';

  @override
  String get iconLabel => 'الأيقونة';

  @override
  String get colorLabel => 'اللون';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get createRoom => 'إنشاء الغرفة';

  @override
  String get scenesTitle => 'المشاهد';

  @override
  String scenesSubtitle(int custom, int builtin) {
    return '$custom مشهد مخصص · $builtin جاهز';
  }

  @override
  String get addScene => 'مشهد جديد';

  @override
  String get editScene => 'تعديل المشهد';

  @override
  String get deleteScene => 'حذف المشهد';

  @override
  String confirmDeleteScene(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String get cannotUndo => 'لا يمكن التراجع عن هذا الإجراء';

  @override
  String get runScene => 'تشغيل';

  @override
  String get runningScene => 'جاري التنفيذ...';

  @override
  String get builtInBadge => 'جاهز';

  @override
  String get builtInSection => 'مشاهد جاهزة';

  @override
  String get noScenesYet => 'لا توجد مشاهد';

  @override
  String get addSceneHint => 'اضغط + لإنشاء مشهد مخصص';

  @override
  String scenesDeviceCount(int count) {
    return '$count جهاز';
  }

  @override
  String get sceneSleepSubtitle => 'إيقاف جميع الأجهزة';

  @override
  String get sceneMorningSubtitle => 'تشغيل النوم والمطبخ';

  @override
  String get sceneCinemaSubtitle => 'إيقاف الإضاءة';

  @override
  String get sceneLeavingSubtitle => 'إيقاف كل شيء';

  @override
  String get sceneAutoSubtitle => 'مشهد تلقائي';

  @override
  String get sceneNameLabel => 'اسم المشهد';

  @override
  String get sceneNameHint => 'مثال: وقت الاسترخاء';

  @override
  String get deviceActionsLabel => 'إجراءات الأجهزة';

  @override
  String get deviceActionsHint => 'اختر ما يحدث لكل جهاز عند تشغيل المشهد';

  @override
  String devicesSelectedCount(int count) {
    return '$count جهاز مُختار';
  }

  @override
  String get noDevicesAdded => 'لا توجد أجهزة مضافة';

  @override
  String get scenePreviewLabel => 'معاينة';

  @override
  String get sceneNameRequired => 'يرجى إدخال اسم للمشهد';

  @override
  String get saveScene => 'حفظ المشهد';

  @override
  String get actionOff => 'إطفاء';

  @override
  String get actionOn => 'تشغيل';

  @override
  String get floorPlanTitle => 'مخطط المنزل';

  @override
  String get floorPlanEmpty => 'أضف غرف من شاشة الغرف لعرض المخطط';

  @override
  String get floorPlanEmptyTitle => 'لا توجد غرف لعرضها';

  @override
  String get floorPlanEmptySubtitle =>
      'أضف غرف من شاشة الغرف\nلرؤية مخطط منزلك هنا';

  @override
  String get goToRooms => 'إدارة الغرف';

  @override
  String get liveIndicator => 'مباشر';

  @override
  String get devicesOnLegend => 'أجهزة شغّالة';

  @override
  String get devicesOffLegend => 'أجهزة مطفية';

  @override
  String get pinchZoomHint => 'قرّب · بعّد · اسحب';

  @override
  String floorPlanHeaderSubtitle(int rooms, int on, int total) {
    return '$rooms غرفة · $on شغّال من $total جهاز';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get generalSection => 'خيارات عامة';

  @override
  String get autoRefreshLabel => 'تحديث تلقائي للحالة';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get arabicOption => 'العربية';

  @override
  String get englishOption => 'English';

  @override
  String get aboutSection => 'حول';

  @override
  String get aboutText =>
      'EVA Smart v1.0\n\nتم التطوير مع فريق EVA كمشروع تخرج.';

  @override
  String get aboutDevText => 'تم التطوير مع فريق EVA كمشروع تخرج.';

  @override
  String get turnOn => 'تشغيل';

  @override
  String get turnOff => 'إيقاف';

  @override
  String get renameDevice => 'تعديل الاسم';

  @override
  String get deleteDevice => 'حذف';

  @override
  String get favoritesSection => 'المفضلة';

  @override
  String get noFavorites => 'لا توجد مفضلة بعد';

  @override
  String get addFavoritesHint => 'اضغط ★ على بطاقة الجهاز للإضافة';

  @override
  String get totalDevicesLabel => 'الإجمالي';

  @override
  String get onlineDevicesLabel => 'متصلة';

  @override
  String get offlineDevicesLabel => 'غير متصلة';

  @override
  String get lastSeenLabel => 'آخر ظهور';

  @override
  String get neverSeen => 'لم يُرَ قط';

  @override
  String get refreshLabel => 'تحديث';

  @override
  String get recentActivitySection => 'النشاط الأخير';

  @override
  String get noRecentActivity => 'لا يوجد نشاط حديث';

  @override
  String get viewGridTooltip => 'شبكة';

  @override
  String get viewListTooltip => 'قائمة';

  @override
  String get addedToFavorites => 'تمت الإضافة للمفضلة';

  @override
  String get removedFromFavorites => 'تمت الإزالة من المفضلة';

  @override
  String get refreshedMessage => 'تم تحديث الأجهزة';

  @override
  String get voiceTitle => 'المساعد الصوتي';

  @override
  String get voiceReadyHint => 'قل \"هاي إيفا\" للتفعيل';

  @override
  String get voiceTapHint => 'أو اضغط للتحدث';

  @override
  String get voiceListeningHint => 'أستمع… تكلم الآن';

  @override
  String get voiceProcessingHint => 'جاري المعالجة…';

  @override
  String get voiceSpeakingHint => 'إيفا تتكلم';

  @override
  String get voiceStatusReady => 'جاهز';

  @override
  String get voiceStatusListening => 'يستمع';

  @override
  String get voiceStatusProcessing => 'يعالج';

  @override
  String get voiceStatusSpeaking => 'يتكلم';

  @override
  String get voiceYouLabel => 'أنت';

  @override
  String get voiceEvaLabel => 'إيفا';

  @override
  String get voiceNoMic => 'الميكروفون غير متاح';

  @override
  String get voiceSuggestTurnOnAll => 'اشغل الكل';

  @override
  String get voiceSuggestTurnOffAll => 'اطفي الكل';

  @override
  String get voiceSuggestWhatsOn => 'ماهو شغال؟';

  @override
  String get voiceSuggestSleep => 'وضع النوم';

  @override
  String get voiceSuggestCinema => 'وضع السينما';

  @override
  String get voiceSuggestMorning => 'صباح الخير';

  @override
  String get profileSection => 'الملف الشخصي';

  @override
  String get userNameLabel => 'اسمك';

  @override
  String get userNameHint => 'مثال: أحمد';

  @override
  String get editProfile => 'تعديل الاسم';

  @override
  String get appearanceSection => 'المظهر';

  @override
  String get darkModeLabel => 'الوضع الداكن';

  @override
  String get notificationsSection => 'الإشعارات';

  @override
  String get notificationsToggle => 'تفعيل الإشعارات';

  @override
  String get fcmTokenSection => 'رمز الإشعارات';

  @override
  String get fcmTokenCopied => 'تم نسخ الرمز';

  @override
  String get firebaseNotConfigured =>
      'أضف google-services.json لتفعيل الإشعارات';

  @override
  String get dangerSection => 'البيانات';

  @override
  String get resetAppData => 'إعادة تعيين التطبيق';

  @override
  String get resetAppConfirm => 'إعادة تعيين جميع بيانات التطبيق؟';

  @override
  String get resetAppWarning =>
      'سيتم حذف جميع الأجهزة والغرف والمشاهد والسجلات.';

  @override
  String get resetConfirmButton => 'إعادة تعيين';

  @override
  String get resetSuccessMessage => 'تم مسح بيانات التطبيق';

  @override
  String get schedulesTitle => 'الجدولة';

  @override
  String schedulesSubtitle(int active, int total) {
    return '$active نشطة · $total إجمالي';
  }

  @override
  String get schedulesTooltip => 'الجدولة';

  @override
  String get noSchedulesYet => 'لا توجد جدولة بعد';

  @override
  String get noSchedulesHint => 'اضغط + لجدولة أجهزة أو مشاهد أو غرف';

  @override
  String get noActiveSchedules => 'لا توجد جدولة نشطة';

  @override
  String get addSchedule => 'جدولة جديدة';

  @override
  String get createSchedule => 'إنشاء جدولة';

  @override
  String get editSchedule => 'تعديل الجدولة';

  @override
  String get deleteSchedule => 'حذف الجدولة';

  @override
  String confirmDeleteSchedule(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String get scheduleEnabled => 'تم تفعيل الجدولة';

  @override
  String get scheduleDisabled => 'تم تعطيل الجدولة';

  @override
  String get scheduleActiveTab => 'نشطة';

  @override
  String get scheduleAllTab => 'الكل';

  @override
  String get scheduleNextRunLabel => 'التشغيل القادم';

  @override
  String get scheduleLastRunLabel => 'آخر تشغيل';

  @override
  String get scheduleNeverRan => 'لم تُنفَّذ بعد';

  @override
  String get scheduleNameLabel => 'الاسم';

  @override
  String get scheduleNameHint => 'مثال: إطفاء الأضواء ليلاً';

  @override
  String get scheduleNameRequired => 'أدخل اسماً للجدولة';

  @override
  String get scheduleTargetTypeLabel => 'يتحكم بـ';

  @override
  String get scheduleTypeDevice => 'جهاز';

  @override
  String get scheduleTypeScene => 'مشهد';

  @override
  String get scheduleTypeRoom => 'غرفة';

  @override
  String get scheduleTargetLabel => 'اختر الهدف';

  @override
  String get scheduleNoTargets => 'لا توجد عناصر';

  @override
  String get scheduleActionLabel => 'الإجراء';

  @override
  String get scheduleActionOn => 'تشغيل';

  @override
  String get scheduleActionOff => 'إيقاف';

  @override
  String get scheduleRepeatLabel => 'التكرار';

  @override
  String get scheduleRepeatOnce => 'مرة واحدة';

  @override
  String get scheduleRepeatDaily => 'يومياً';

  @override
  String get scheduleRepeatWeekly => 'أسبوعياً';

  @override
  String get scheduleRepeatCountdown => 'عدّ تنازلي';

  @override
  String get scheduleTimeLabel => 'الوقت';

  @override
  String get scheduleDateLabel => 'التاريخ';

  @override
  String get scheduleWeekdaysLabel => 'الأيام';

  @override
  String get scheduleCountdownLabel => 'إيقاف بعد';

  @override
  String scheduleCountdownMinutes(int n) {
    return '$n دقيقة';
  }

  @override
  String get scheduleSunTriggerLabel => 'استخدام وقت الشمس';

  @override
  String get scheduleSunrise => 'شروق الشمس';

  @override
  String get scheduleSunset => 'غروب الشمس';

  @override
  String get scheduleSunOffsetLabel => 'الإزاحة (دقائق)';

  @override
  String get scheduleTimeModeFixed => 'وقت محدد';

  @override
  String get scheduleTimeSun => 'حدث شمسي';

  @override
  String get scheduleCreated => 'تم إنشاء الجدولة';

  @override
  String get scheduleUpdated => 'تم تحديث الجدولة';

  @override
  String get saveSchedule => 'حفظ';

  @override
  String scheduleCountdownActive(int m) {
    return 'نشط · متبقي $m دقيقة';
  }

  @override
  String scheduleRepeatDesc(String repeat, String time) {
    return '$repeat · $time';
  }

  @override
  String get tapForDetails => 'اضغط للتفاصيل';

  @override
  String get tapToOpen => 'اضغط للفتح';

  @override
  String get addToFavorites => 'أضف إلى المفضلة';

  @override
  String get removeFromFavorites => 'أزل من المفضلة';

  @override
  String get errorLabel => 'خطأ';

  @override
  String get pairingTitle => 'إضافة جهاز';

  @override
  String get pairingSubtitle => 'أضف أجهزتك الذكية واستمتع بتحكم كامل';

  @override
  String get pairingFirstTimeTitle => 'الإعداد لأول مرة';

  @override
  String get pairingFirstTimeSub => 'وصّل جهاز EVA Smart بالـ WiFi لأول مرة';

  @override
  String get pairingAddDeviceTitle => 'إضافة جهاز';

  @override
  String get pairingAddDeviceSub => 'بحث تلقائي عن أجهزة Tasmota على الشبكة';

  @override
  String get pairingSameWifiHint => 'جميع الأجهزة يجب أن تكون على نفس الـ WiFi';

  @override
  String get pairingScanTitle => 'البحث عن الأجهزة';

  @override
  String get pairingScanSub => 'جاري مسح الشبكة المحلية بحثاً عن أجهزة Tasmota';

  @override
  String get pairingScanInProgress => 'جاري المسح...';

  @override
  String pairingScanScanned(int scanned, int total) {
    return 'تم فحص $scanned من $total';
  }

  @override
  String get pairingManualEntry => 'إدخال يدوي';

  @override
  String get pairingNoDeviceTitle => 'لم يتم العثور على أجهزة';

  @override
  String get pairingNoDeviceSub =>
      'تأكد أن الجهاز شغال وهيطلع شبكة tasmota-XXXX';

  @override
  String get pairingScanAgain => 'مسح مرة أخرى';

  @override
  String get pairingSelectTitle => 'اختر الجهاز';

  @override
  String pairingSelectSub(int count) {
    return 'تم العثور على $count جهاز';
  }

  @override
  String get pairingTapToConnect => 'اضغط للاتصال';

  @override
  String get pairingConnecting => 'جاري الاتصال...';

  @override
  String get pairingConnectingTitle => 'الاتصال بالجهاز';

  @override
  String get pairingConfiguring => 'جاري الإعداد...';

  @override
  String get pairingConfiguringTitle => 'إعداد الجهاز';

  @override
  String get pairingManualTitle => 'اتصل يدوياً';

  @override
  String pairingManualSub(String ssid) {
    return 'الاتصال التلقائي فشل\nاتصل بـ $ssid من إعدادات الـ WiFi';
  }

  @override
  String get pairingStep1 => 'افتح إعدادات الـ WiFi';

  @override
  String pairingStep2(String ssid) {
    return 'اتصل بـ $ssid';
  }

  @override
  String get pairingStep3 => 'الباسورد: فاضي (بدون باسورد)';

  @override
  String get pairingStep4 => 'ارجع للـ app واضغط تأكيد';

  @override
  String get pairingOpenWifi => 'فتح WiFi Settings';

  @override
  String get pairingConfirmedBtn => 'متصلت ✓ تأكيد';

  @override
  String get pairingEnterInfoTitle => 'تفاصيل الجهاز';

  @override
  String get pairingEnterInfoSub => 'أدخل معلومات الجهاز لإكمال الربط';

  @override
  String get pairingDeviceNameLabel => 'اسم الجهاز';

  @override
  String get pairingDeviceNameHint => 'مثال: مصباح الصالة';

  @override
  String get pairingSsidLabel => 'اسم الشبكة (SSID)';

  @override
  String get pairingSsidHint => 'اسم الـ WiFi بتاعك';

  @override
  String get pairingPasswordLabel => 'باسورد الشبكة';

  @override
  String get pairingPasswordHint => 'باسورد الـ WiFi';

  @override
  String get pairingRoomLabel => 'الغرفة';

  @override
  String get pairingIconLabel => 'الأيقونة';

  @override
  String get pairingConfigureBtn => 'ربط الجهاز';

  @override
  String get pairingSsidRequired => 'اسم الشبكة مطلوب!';

  @override
  String get pairingDoneTitle => 'تم الربط بنجاح! 🎉';

  @override
  String pairingDoneSub(String name) {
    return 'تم إضافة $name إلى منزلك الذكي';
  }

  @override
  String get pairingDeviceWillAppear => 'الجهاز هيظهر في الرئيسية بعد ما يتصل';

  @override
  String get pairingAddAnother => 'إضافة جهاز آخر';

  @override
  String get pairingGoHome => 'الذهاب للرئيسية';

  @override
  String get pairingAddScreenTitle => 'إضافة جهاز';

  @override
  String get pairingDiscoveredDevices => 'الأجهزة المكتشفة';

  @override
  String get pairingNoDevicesFound => 'لم يتم العثور على أجهزة';

  @override
  String get pairingNoDevicesFoundSub => 'تأكد إن الجهاز متصل بنفس الـ WiFi';

  @override
  String get pairingDeviceKeyLabel => 'Device Key';

  @override
  String get pairingDeviceKeyHint => 'الـ key من وقت الإعداد الأول';

  @override
  String get pairingAddBtn => 'إضافة الجهاز ✓';

  @override
  String get pairingConnectedBadge => 'متصل';

  @override
  String get pairingSelectHint => 'اختر';

  @override
  String get pairingAddSuccess => 'تم إضافة الجهاز بنجاح! 🎉';

  @override
  String get pairingManualDialogTitle => 'اتصل بالشبكة يدوياً';

  @override
  String get pairingManualDialogBody =>
      'الاتصال التلقائي فشل\nاتصل يدوياً بشبكة:';

  @override
  String get pairingManualDialogReturn => 'ثم ارجع للـ app واضغط متابعة';

  @override
  String get pairingOpenSettings => 'فتح الإعدادات';

  @override
  String get pairingContinue => 'متابعة';

  @override
  String pairingWifiRequired(String ssid) {
    return 'يجب الاتصال بشبكة \"$ssid\" أولاً';
  }

  @override
  String get pairingRoomLiving => 'الصالة';

  @override
  String get pairingRoomBedroom => 'غرفة النوم';

  @override
  String get pairingRoomKitchen => 'المطبخ';

  @override
  String get pairingRoomBathroom => 'الحمام';

  @override
  String get pairingRoomKids => 'غرفة الأطفال';

  @override
  String get historyTitle => 'سجل الأوامر';

  @override
  String get historyEmpty => 'لا يوجد سجلات حتى الآن.';

  @override
  String historyViaVoice(String action) {
    return '$action عبر الصوت';
  }

  @override
  String historyManually(String action) {
    return '$action يدوياً';
  }

  @override
  String get statsDevices => 'أجهزة';

  @override
  String get statsScenes => 'مشاهد';

  @override
  String get statsSchedules => 'جداول';

  @override
  String get splashTagline => 'نظام المنزل الذكي';

  @override
  String get scheduleToday => 'اليوم';

  @override
  String get scheduleTomorrow => 'غداً';

  @override
  String get scheduleAm => 'ص';

  @override
  String get schedulePm => 'م';

  @override
  String get scheduleMinuteAbbr => 'د';

  @override
  String get scheduleMinuteUnit => 'دقيقة';

  @override
  String get scheduleEnableToggle => 'تفعيل الجدولة';

  @override
  String get scheduleSelectWeekday => 'اختر يوماً واحداً على الأقل';

  @override
  String get scheduleCountdownRange => '1 دقيقة — 4 ساعات';

  @override
  String get greetingMorning => 'صباح الخير،';

  @override
  String get greetingAfternoon => 'طاب يومك،';

  @override
  String get greetingEvening => 'مساء الخير،';

  @override
  String get dashboardConnected => 'المنزل · متصل';

  @override
  String get view3D => 'ثلاثي';

  @override
  String get roomStatusOff => 'مغلق';

  @override
  String get noDevicesConnected => 'لا توجد أجهزة';

  @override
  String devicesActiveCount(int active, int total) {
    return '$active/$total نشط';
  }

  @override
  String get camerasSection => 'الكاميرات';

  @override
  String get camerasSubtitleAr => 'الكاميرات المباشرة';

  @override
  String get newLabel => 'جديد';

  @override
  String get onlineLabel => 'متصلة';

  @override
  String get homeCalm => 'المنزل هادئ';

  @override
  String get devicesWorkingNow => 'تعمل الآن';

  @override
  String get allSystemsNominal => 'جميع الأنظمة سليمة.';

  @override
  String get talkToEva => 'تحدث إلى إيفا';

  @override
  String get metricInside => 'الداخل';

  @override
  String get metricOutside => 'الخارج';

  @override
  String get metricAir => 'الهواء';

  @override
  String get metricAirExcellent => 'ممتاز';

  @override
  String get sceneTapActivate => 'اضغط للتفعيل';

  @override
  String get sceneOnTapDeactivate => 'نشط · اضغط لإيقاف';

  @override
  String devicePlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جهازاً',
      many: 'جهازاً',
      few: 'أجهزة',
      two: 'جهازان',
      one: 'جهاز',
    );
    return '$_temp0';
  }

  @override
  String get cameraNoSignal => 'لا إشارة';

  @override
  String get cameraTapToConnect => 'اضغط للاتصال';

  @override
  String get cameraFrontDoor => 'الباب الأمامي';

  @override
  String get cameraLivingRoom => 'الصالة';

  @override
  String get cameraGarage => 'الجراج';

  @override
  String get cameraGarden => 'الحديقة';

  @override
  String get sceneSleepName => 'وضع النوم';

  @override
  String get sceneMorningName => 'صباح الخير';

  @override
  String get sceneCinemaName => 'وضع السينما';

  @override
  String get sceneLeavingName => 'مغادرة المنزل';
}
