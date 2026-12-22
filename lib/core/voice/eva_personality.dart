import 'dart:math';

/// Static personality responses for EVA, locale-aware (ar / en).
class EvaPersonality {
  static final _r = Random();

  // ─── Greetings (wake word detected) ─────────────────────────
  static const _greetAr = [
    'مرحباً! كيف أقدر أساعدك؟',
    'أهلاً وسهلاً! في خدمتك',
    'لبيك! ماذا تريد؟',
    'نعم؟ أنا سمّاعة',
    'هلا والله! قل أمرك',
  ];
  static const _greetEn = [
    'Hi there! How can I help?',
    'Hello! I\'m EVA, ready to assist',
    'I\'m listening!',
    'Hey! What can I do for you?',
    'Yes? Tell me what you need',
  ];

  /// Random greeting after wake word.
  static String greeting(String locale) =>
      _pick(locale == 'ar' ? _greetAr : _greetEn);

  // ─── Device done ─────────────────────────────────────────────
  static String deviceDone(String locale, String name, bool on) {
    final ar = on
        ? ['تم! {n} الآن شغّال ✓', 'حاضر، شغّلت {n} ✓', 'تم تشغيل {n}']
        : ['تم! أطفأت {n} ✓', 'حاضر، أوقفت {n} ✓', 'تم إيقاف {n}'];
    final en = on
        ? ['Done! {n} is now on ✓', 'Got it, {n} is on!', 'Turned on {n} ✓']
        : ['Done! {n} is off ✓', 'Got it, {n} is off!', 'Turned off {n} ✓'];
    return _pick(locale == 'ar' ? ar : en).replaceAll('{n}', name);
  }

  // ─── All devices done ─────────────────────────────────────────
  static String allDone(String locale, bool on) {
    final ar = on
        ? ['تم تشغيل الكل ✓', 'شغّلت كل الأجهزة', 'الكل شغّال الآن ✓']
        : ['تم إطفاء الكل ✓', 'أوقفت كل الأجهزة', 'الكل مطفي الآن ✓'];
    final en = on
        ? ['All devices turned on ✓', 'Everything is on!', 'Done! All on ✓']
        : ['All devices turned off ✓', 'Everything is off!', 'Done! All off ✓'];
    return _pick(locale == 'ar' ? ar : en);
  }

  // ─── Room done ────────────────────────────────────────────────
  static String roomDone(String locale, String roomName, bool on) {
    final ar = on
        ? ['تم تشغيل أجهزة {r} ✓', 'حاضر، شغّلت {r} ✓', 'تمّ! {r} شغّالة ✓']
        : ['تم إطفاء أجهزة {r} ✓', 'حاضر، أوقفت {r} ✓', 'تمّ! {r} مطفية ✓'];
    final en = on
        ? ['{r} devices turned on ✓', 'Done! {r} is active', 'All {r} devices on ✓']
        : ['{r} devices turned off ✓', 'Done! {r} deactivated', 'All {r} devices off ✓'];
    return _pick(locale == 'ar' ? ar : en).replaceAll('{r}', roomName);
  }

  // ─── Scene done ───────────────────────────────────────────────
  static String sceneDone(String locale, String sceneName) {
    final ar = [
      'تم تفعيل {s} ✓',
      'حاضر! {s} جاهز ✓',
      'تشغيل {s}... تم ✓',
    ];
    final en = [
      '"{s}" activated ✓',
      'Done! {s} mode is on',
      '{s} activated! ✓',
    ];
    return _pick(locale == 'ar' ? ar : en).replaceAll('{s}', sceneName);
  }

  // ─── Status response ──────────────────────────────────────────
  static String statusResponse(String locale, List<String> onNames) {
    if (onNames.isEmpty) {
      return locale == 'ar'
          ? 'كل الأجهزة مطفية الآن'
          : 'Everything is off right now';
    }
    final names = onNames.take(3).join(', ');
    final more = onNames.length > 3
        ? (locale == 'ar'
            ? ' و ${onNames.length - 3} آخر'
            : ' and ${onNames.length - 3} more')
        : '';
    return locale == 'ar'
        ? 'شغّال الآن: $names$more'
        : 'Currently on: $names$more';
  }

  // ─── Partial success ──────────────────────────────────────────
  static String partialSuccess(String locale, int done, int total) {
    return locale == 'ar'
        ? 'تم $done من $total أجهزة'
        : '$done of $total devices responded';
  }

  // ─── Errors ───────────────────────────────────────────────────
  static String notHeard(String locale) => locale == 'ar'
      ? _pick(['ما سمعت شيء، حاول مرة ثانية', 'ما في صوت واضح، قل شيء'])
      : _pick(["I didn't catch that, please try again", 'Nothing detected, try again']);

  static String notUnderstood(String locale) => locale == 'ar'
      ? _pick(['ما فهمت، قل: اشغل / اطفي + اسم الجهاز', 'حاول مرة ثانية'])
      : _pick(["I didn't understand. Try: turn on/off + device name", 'Please try again']);

  static String deviceNotFound(String locale) => locale == 'ar'
      ? _pick(['ما لقيت الجهاز المطلوب', 'ما عرفت أي جهاز تقصد'])
      : _pick(['Device not found', "I couldn't find that device"]);

  static String commandFailed(String locale) => locale == 'ar'
      ? _pick(['صار خطأ، تأكد من اتصال الجهاز', 'الجهاز ما رد على الأمر'])
      : _pick(['Command failed, check device connection', "Device didn't respond"]);

  static String _pick(List<String> list) => list[_r.nextInt(list.length)];
}
