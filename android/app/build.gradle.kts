plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.unity_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        resValues = true
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Default base application ID
        applicationId = "com.peers.peersunity"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "default"

    productFlavors {
        create("peersGlobal") {
            dimension = "default"
            applicationId = "com.peers.peersunity"
            resValue("string", "app_name", "Peers Global Unity")
        }
        create("greenpreneur") {
            dimension = "default"
            applicationId = "com.unity.greenpreneur"
            resValue("string", "app_name", "Greenpreneur Unity")
        }
        create("fempreneur") {
            dimension = "default"
            applicationId = "com.unity.fempreneur"
            resValue("string", "app_name", "Fempreneur Unity")
        }
    }

    sourceSets {
        getByName("main") {
            res.srcDirs("src/main/res")
        }
        getByName("peersGlobal") {
            res.srcDirs("src/peersGlobal/res")
        }
        getByName("greenpreneur") {
            res.srcDirs("src/greenpreneur/res")
        }
        getByName("fempreneur") {
            res.srcDirs("src/fempreneur/res")
        }
    }

    buildTypes {
        release {
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
