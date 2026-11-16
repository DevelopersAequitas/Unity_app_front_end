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

val keystorePropertiesFile = if (rootProject.file("key.properties").exists()) {
    rootProject.file("key.properties")
} else {
    file("key.properties")
}
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

fun resolveKeyFile(path: String?): java.io.File? {
    if (path.isNullOrBlank()) return null
    val localFile = file(path)
    if (localFile.exists()) return localFile
    val rootFile = rootProject.file(path)
    if (rootFile.exists()) return rootFile
    return localFile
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
            val keyPath = keystoreProperties.getProperty("peers.storeFile")
                ?: keystoreProperties.getProperty("storeFile")
                ?: "unity-app-key.jks"
            val keyFile = resolveKeyFile(keyPath)
            val sPass = keystoreProperties.getProperty("peers.storePassword") ?: keystoreProperties.getProperty("storePassword")
            val kAlias = keystoreProperties.getProperty("peers.keyAlias") ?: keystoreProperties.getProperty("keyAlias")
            val kPass = keystoreProperties.getProperty("peers.keyPassword") ?: keystoreProperties.getProperty("keyPassword")
            if (keyFile != null && keyFile.exists() && !sPass.isNullOrEmpty() && !kAlias.isNullOrEmpty() && !kPass.isNullOrEmpty()) {
                storeFile = keyFile
                storePassword = sPass
                keyAlias = kAlias
                keyPassword = kPass
            }
        }
    }

    flavorDimensions += "default"

    productFlavors {
        create("dev") {
            dimension = "default"
            applicationId = "com.peers.peersunity.dev"
            resValue("string", "app_name", "Peers Global Unity Dev")
            val sc = signingConfigs.getByName("peersRelease")
            if (sc.storeFile?.exists() == true && !sc.storePassword.isNullOrEmpty() && !sc.keyAlias.isNullOrEmpty()) {
                signingConfig = sc
            }
        }
        create("prod") {
            dimension = "default"
            applicationId = "com.peers.peersunity"
            resValue("string", "app_name", "Peers Global Unity")
            val sc = signingConfigs.getByName("peersRelease")
            if (sc.storeFile?.exists() == true && !sc.storePassword.isNullOrEmpty() && !sc.keyAlias.isNullOrEmpty()) {
                signingConfig = sc
            } else {
                logger.warn("WARNING: peersRelease signingConfig is incomplete! Resulting bundle will be UNSIGNED.")
            }
        }
    }

    sourceSets {
        getByName("main") {
            res.srcDirs("src/main/res")
        }
    }

    buildTypes {
        getByName("debug") {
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
