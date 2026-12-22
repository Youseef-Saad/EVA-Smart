# ─────────────────────────────────────────────────────────────────
#  EVA Smart — ProGuard / R8 rules
#  Applied only to release builds (isMinifyEnabled = true).
#
#  Flutter's Gradle plugin adds rules for the engine automatically.
#  These rules cover app-specific Android host code and plugins.
# ─────────────────────────────────────────────────────────────────

# ── Flutter engine ───────────────────────────────────────────────
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }

# JNI entry points used by the engine
-keepclasseswithmembernames class * {
    native <methods>;
}

# ── Firebase ─────────────────────────────────────────────────────
# firebase_core, firebase_messaging ship their own consumer rules,
# but we add explicit keeps as a safety net.
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# ── flutter_local_notifications ──────────────────────────────────
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepattributes *Annotation*

# ── Porcupine (JNI wake-word engine) ─────────────────────────────
-keep class ai.picovoice.** { *; }
-keep class ai.picovoice.porcupine.** { *; }
-dontwarn ai.picovoice.**

# ── speech_to_text ───────────────────────────────────────────────
-keep class com.csdcorp.speech_to_text.** { *; }

# ── flutter_tts ──────────────────────────────────────────────────
-keep class com.tundralabs.fluttertts.** { *; }

# ── wifi_iot ─────────────────────────────────────────────────────
-keep class com.alternadom.wifiiot.** { *; }
-dontwarn com.alternadom.wifiiot.**

# ── permission_handler ───────────────────────────────────────────
-keep class com.baseflow.permissionhandler.** { *; }

# ── url_launcher ─────────────────────────────────────────────────
-keep class io.flutter.plugins.urllauncher.** { *; }

# ── network_info_plus ────────────────────────────────────────────
-keep class dev.fluttercommunity.plus.network_info.** { *; }

# ── audioplayers ─────────────────────────────────────────────────
-keep class xyz.luan.audioplayers.** { *; }

# ── General Android / Kotlin ─────────────────────────────────────
# Keep line numbers for crash reports (Crashlytics, logcat)
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Parcelable
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator CREATOR;
}

# Serializable
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Annotations used at runtime
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# ── Play Core (Flutter deferred components — not used in this app) ──
-dontwarn com.google.android.play.core.**

# ── Suppress noisy dontwarn ──────────────────────────────────────
-dontwarn sun.misc.**
-dontwarn java.lang.invoke.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**
