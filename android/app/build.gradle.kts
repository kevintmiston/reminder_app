plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.reminder_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8

        // PERBAIKAN: Gunakan syntax Kotlin (pakai 'is' dan '=')
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.reminder_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // PERBAIKAN: Gunakan syntax Kotlin (pakai '=')
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
            
            // TAMBAHKAN DUA BARIS INI:
            isMinifyEnabled = false
            isShrinkResources = false
            
            // Jika menggunakan ProGuard rules (opsional, jika false di atas tidak mempan)
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // PERBAIKAN: Gunakan tanda kurung () dan kutip dua ""
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}