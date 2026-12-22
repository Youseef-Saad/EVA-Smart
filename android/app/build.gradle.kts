import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// ─── Signing helpers ──────────────────────────────────────────────
// Priority order:
//   1. android/key.properties (local dev)
//   2. Environment variables   (CI/CD)
//   3. Debug signing           (unsigned PR builds — cannot be published)

val keystorePropertiesFile = rootProject.file("android/key.properties")
val keystoreProperties = Properties()
val hasKeystoreFile = keystorePropertiesFile.exists()

if (hasKeystoreFile) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

fun signingProp(propName: String, envName: String): String? =
    if (hasKeystoreFile) keystoreProperties.getProperty(propName)
    else System.getenv(envName)

val releaseStoreFile   = signingProp("storeFile",    "KEYSTORE_PATH")
val releaseStorePass   = signingProp("storePassword", "STORE_PASSWORD")
val releaseKeyAlias    = signingProp("keyAlias",      "KEY_ALIAS")
val releaseKeyPass     = signingProp("keyPassword",   "KEY_PASSWORD")

val hasReleaseSigning  = listOf(releaseStoreFile, releaseStorePass,
                                 releaseKeyAlias, releaseKeyPass)
                              .all { !it.isNullOrBlank() }

// ─── Android config ───────────────────────────────────────────────
android {
    namespace  = "com.eva_smart"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                storeFile    = file(releaseStoreFile!!)
                storePassword = releaseStorePass
                keyAlias     = releaseKeyAlias
                keyPassword  = releaseKeyPass
            }
        }
    }

    defaultConfig {
        applicationId = "com.eva_smart"
        minSdk        = flutter.minSdkVersion
        targetSdk     = 36
        versionCode   = flutter.versionCode
        versionName   = flutter.versionName
    }

    buildTypes {
        debug {
            // Keep debug builds unsigned (default behaviour)
            applicationIdSuffix = ".debug"
            isDebuggable = true
        }
        release {
            signingConfig = if (hasReleaseSigning)
                signingConfigs.getByName("release")
            else {
                println("⚠️  Release signing not configured — falling back to debug signing.")
                println("   Provide android/key.properties or set KEYSTORE_PATH / KEY_ALIAS /")
                println("   KEY_PASSWORD / STORE_PASSWORD environment variables.")
                signingConfigs.getByName("debug")
            }

            isMinifyEnabled    = true
            isShrinkResources  = true

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    // Strip unused native ABIs to reduce APK size
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
