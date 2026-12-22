import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_colors.dart';

/// Centralised runtime permission helpers.
///
/// Every public method follows the same contract:
///   - Returns `true`  → permission is granted, caller may proceed.
///   - Returns `false` → permission denied/restricted, caller should abort.
///
/// When permanently denied, the method shows a dialog offering to open
/// system app-settings so the user can grant it manually.
class PermissionService {
  PermissionService._();

  // ─── Public API ──────────────────────────────────────────────────

  /// Location permission required for WiFi network scanning (Android 6+).
  static Future<bool> ensureLocation(BuildContext context) =>
      _ensure(context, Permission.locationWhenInUse, _kLocationRationale);

  /// Microphone permission required for voice recognition.
  static Future<bool> ensureMicrophone(BuildContext context) =>
      _ensure(context, Permission.microphone, _kMicRationale);

  // ─── Core logic ──────────────────────────────────────────────────

  static Future<bool> _ensure(
    BuildContext context,
    Permission permission,
    _PermRationale rationale,
  ) async {
    var status = await permission.status;

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      if (context.mounted) await _showSettingsDialog(context, rationale);
      return false;
    }

    // First-time or previously denied — show rationale then request.
    if (status.isDenied) {
      if (context.mounted) {
        final shouldRequest =
            await _showRationaleDialog(context, rationale);
        if (!shouldRequest) return false;
      }
      status = await permission.request();
    }

    if (status.isGranted) return true;

    // User denied after seeing rationale.
    if (status.isPermanentlyDenied && context.mounted) {
      await _showSettingsDialog(context, rationale);
    }
    return false;
  }

  // ─── Dialogs ─────────────────────────────────────────────────────

  /// Returns true if the user wants to proceed with the permission request.
  static Future<bool> _showRationaleDialog(
    BuildContext context,
    _PermRationale r,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Text(r.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(r.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        content: Text(r.rationale,
            style: const TextStyle(
                fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ليس الآن',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('منح الإذن'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Shown when the permission is permanently denied — directs to Settings.
  static Future<void> _showSettingsDialog(
    BuildContext context,
    _PermRationale r,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Text(r.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Text('الإذن مرفوض',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        content: Text(
          '${r.deniedMessage}\n\nيرجى فتح إعدادات التطبيق ومنح الإذن يدوياً.',
          style: const TextStyle(
              fontSize: 14, color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('فتح الإعدادات'),
          ),
        ],
      ),
    );
  }
}

// ─── Rationale data ───────────────────────────────────────────────

class _PermRationale {
  final String icon;
  final String title;
  final String rationale;
  final String deniedMessage;
  const _PermRationale({
    required this.icon,
    required this.title,
    required this.rationale,
    required this.deniedMessage,
  });
}

const _kLocationRationale = _PermRationale(
  icon: '📡',
  title: 'إذن الموقع',
  rationale:
      'يحتاج التطبيق إلى إذن الموقع للبحث عن أجهزة Tasmota على شبكة WiFi المحلية.\n\n'
      'هذا متطلب من نظام Android للوصول إلى أسماء شبكات WiFi القريبة.\n\n'
      'لا يتم إرسال بيانات موقعك خارج الجهاز.',
  deniedMessage: 'لا يمكن البحث عن الأجهزة بدون إذن الموقع.',
);

const _kMicRationale = _PermRationale(
  icon: '🎤',
  title: 'إذن الميكروفون',
  rationale:
      'يحتاج المساعد الصوتي إيفا إلى إذن الميكروفون لسماع أوامرك الصوتية.\n\n'
      'يتم معالجة الصوت محلياً على جهازك فقط.',
  deniedMessage: 'لا يمكن تشغيل المساعد الصوتي بدون إذن الميكروفون.',
);
