# ==============================================================================
# Flutter / Android Proguard & R8 Release Rules
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Flutter Engine & Platform Channels
# ------------------------------------------------------------------------------
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# Google Play Core & Dynamic Features (Deferred Components)
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# Keep all native JNI methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Custom Flutter Activity & Application
-keep class com.peers.peersunity.** { *; }

# Keep annotations
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod
-keepattributes JavascriptInterface

# Keep all classes annotated with @Keep or @androidx.annotation.Keep
-keep @androidx.annotation.Keep class * { *; }
-keep @android.support.annotation.Keep class * { *; }
-keepclassmembers class * {
    @androidx.annotation.Keep *;
    @android.support.annotation.Keep *;
}

# ------------------------------------------------------------------------------
# 2. Firebase & Google Play Services (FCM, Core, Messaging)
# ------------------------------------------------------------------------------
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**
-keep class com.google.android.gms.tasks.** { *; }
-keep class com.google.android.datatransport.** { *; }
-dontwarn com.google.android.datatransport.**

# Firebase Messaging service & receiver
-keep class io.flutter.plugins.firebase.messaging.** { *; }
-keep class io.flutter.plugins.firebase.core.** { *; }

# ------------------------------------------------------------------------------
# 3. Google Maps Android SDK
# ------------------------------------------------------------------------------
-keep class com.google.android.gms.maps.** { *; }
-dontwarn com.google.android.gms.maps.**
-keep class com.google.maps.android.** { *; }
-dontwarn com.google.maps.android.**
-keep class io.flutter.plugins.googlemaps.** { *; }

# ------------------------------------------------------------------------------
# 4. Flutter Local Notifications
# ------------------------------------------------------------------------------
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**
-keep class androidx.core.app.NotificationCompat** { *; }

# ------------------------------------------------------------------------------
# 5. Image Cropper (UCrop) & Image Picker
# ------------------------------------------------------------------------------
-keep class com.yalantis.ucrop.** { *; }
-dontwarn com.yalantis.ucrop.**
-keep class io.flutter.plugins.imagepicker.** { *; }

# ------------------------------------------------------------------------------
# 6. Video Player, Chewie & Video Compress
# ------------------------------------------------------------------------------
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class androidx.media3.** { *; }
-dontwarn androidx.media3.**
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn com.google.android.exoplayer2.**
-keep class com.videocompress.** { *; }
-dontwarn com.videocompress.**

# ------------------------------------------------------------------------------
# 7. Mobile Scanner / ML Kit / QR Scanning
# ------------------------------------------------------------------------------
-keep class dev.steenbakker.mobile_scanner.** { *; }
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
-keep class com.google.android.gms.vision.** { *; }
-dontwarn com.google.android.gms.vision.**
-keep class com.google.zxing.** { *; }
-dontwarn com.google.zxing.**

# ------------------------------------------------------------------------------
# 8. Geolocator & Permissions & Location Services
# ------------------------------------------------------------------------------
-keep class com.baseflow.geolocator.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }

# ------------------------------------------------------------------------------
# 9. Flutter Contacts & SMS Autofill
# ------------------------------------------------------------------------------
-keep class flutter.contacts.** { *; }
-dontwarn flutter.contacts.**
-keep class com.jaakrecovo.sms_autofill.** { *; }
-dontwarn com.jaakrecovo.sms_autofill.**

# ------------------------------------------------------------------------------
# 10. App Links & Deep Linking & URL Launcher
# ------------------------------------------------------------------------------
-keep class com.llfbandit.app_links.** { *; }
-keep class io.flutter.plugins.urllauncher.** { *; }
-keep class io.flutter.plugins.share.** { *; }

# ------------------------------------------------------------------------------
# 11. Audio Recording
# ------------------------------------------------------------------------------
-keep class com.llfbandit.record.** { *; }
-dontwarn com.llfbandit.record.**

# ------------------------------------------------------------------------------
# 12. Plus Plugins (Connectivity, Device Info, Package Info)
# ------------------------------------------------------------------------------
-keep class dev.fluttercommunity.plus.** { *; }

# ------------------------------------------------------------------------------
# 13. Networking, OkHttp, Retrofit, Coroutines & Serialization
# ------------------------------------------------------------------------------
-keep class okhttp3.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class retrofit2.** { *; }
-dontwarn retrofit2.**
-keep class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**
-keep class kotlinx.serialization.** { *; }
-dontwarn kotlinx.serialization.**
-keep class kotlinx.parcelize.** { *; }
-dontwarn kotlinx.parcelize.**

# ------------------------------------------------------------------------------
# 14. Zoho SDKs & Logging Bindings
# ------------------------------------------------------------------------------
-keep class com.zoho.** { *; }
-dontwarn com.zoho.**
-dontwarn org.slf4j.impl.StaticLoggerBinder
-dontwarn org.slf4j.**

# ------------------------------------------------------------------------------
# 15. Razorpay Payment Gateway & Checkout SDK
# ------------------------------------------------------------------------------
-keepattributes *Annotation*
-keepattributes JavascriptInterface
-dontwarn com.razorpay.**
-keep class com.razorpay.** { *; }
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepclasseswithmembers class * {
    public <init>(android.app.Activity, com.razorpay.PaymentResultListener);
}
-keepclasseswithmembers class * {
    public <init>(android.app.Activity, com.razorpay.PaymentResultWithDataListener);
}
-keep class com.razorpay.PaymentResultListener { *; }
-keep class com.razorpay.PaymentResultWithDataListener { *; }
-keep class com.razorpay.ExternalWalletListener { *; }
-keep class com.razorpay.CheckoutActivity { *; }
-keep class com.razorpay.BaseCheckoutActivity { *; }
-keep class com.razorpay.BaseCheckoutOtpelfActivity { *; }
-keep class com.razorpay.CheckoutPresenterImpl { *; }
-keep class com.razorpay.RzpInternalCallback { *; }
-keep class com.razorpay.AnalyticsUtil { *; }
-keep class com.razorpay.Lumberjack { *; }

# ------------------------------------------------------------------------------
# 16. General Suppression for safe release builds
# ------------------------------------------------------------------------------
-dontwarn sun.misc.Unsafe
-dontwarn java.lang.invoke.**
-dontnote **