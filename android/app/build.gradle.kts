import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.peers.peersunity"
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

    signingConfigs {
        create("peersRelease") {
            val keyFile = file(keystoreProperties.getProperty("peers.storeFile") ?: keystoreProperties.getProperty("storeFile") ?: "unity-app-key.jks")
            if (keyFile.exists()) {
                storeFile = keyFile
                storePassword = keystoreProperties.getProperty("peers.storePassword") ?: keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("peers.keyAlias") ?: keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("peers.keyPassword") ?: keystoreProperties.getProperty("keyPassword")
            }
        }

        create("greenpreneurRelease") {
            val keyFile = file(keystoreProperties.getProperty("greenpreneur.storeFile") ?: "upload-keystore.jks")
            if (keyFile.exists()) {
                storeFile = keyFile
                storePassword = keystoreProperties.getProperty("greenpreneur.storePassword")
                keyAlias = keystoreProperties.getProperty("greenpreneur.keyAlias")
                keyPassword = keystoreProperties.getProperty("greenpreneur.keyPassword")
            }
        }

        create("fempreneurRelease") {
            val keyFile = file(keystoreProperties.getProperty("fampreneur.storeFile") ?: keystoreProperties.getProperty("fempreneur.storeFile") ?: "fempreneur-app-key.jks")
            if (keyFile.exists()) {
                storeFile = keyFile
                storePassword = keystoreProperties.getProperty("fampreneur.storePassword") ?: keystoreProperties.getProperty("fempreneur.storePassword")
                keyAlias = keystoreProperties.getProperty("fampreneur.keyAlias") ?: keystoreProperties.getProperty("fempreneur.keyAlias")
                keyPassword = keystoreProperties.getProperty("fampreneur.keyPassword") ?: keystoreProperties.getProperty("fempreneur.keyPassword")
            }
        }
    }

    flavorDimensions += "default"

    productFlavors {
        create("peersGlobal") {
            dimension = "default"
            applicationId = "com.peers.peersunity"
            resValue("string", "app_name", "Peers Global Unity")
            val sc = signingConfigs.getByName("peersRelease")
            if (sc.storeFile?.exists() == true) {
                signingConfig = sc
            }
        }
        create("greenpreneur") {
            dimension = "default"
            applicationId = "com.unity.greenpreneur"
            resValue("string", "app_name", "Greenpreneur Unity")
            val sc = signingConfigs.getByName("greenpreneurRelease")
            if (sc.storeFile?.exists() == true) {
                signingConfig = sc
            }
        }
        create("fempreneur") {
            dimension = "default"
            applicationId = "com.unity.fempreneur"
            resValue("string", "app_name", "Fempreneur Unity")
            val sc = signingConfigs.getByName("fempreneurRelease")
            if (sc.storeFile?.exists() == true) {
                signingConfig = sc
            }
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
        getByName("debug") {
            applicationIdSuffix = ".dev"
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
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
    implementation("com.android.installreferrer:installreferrer:2.2")
}
