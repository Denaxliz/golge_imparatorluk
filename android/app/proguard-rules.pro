# Flutter & audioplayers release R8/ProGuard koruması
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }

# Flutter isteğe bağlı Play Core deferred components uyarısını susturur
-dontwarn com.google.android.play.core.**

# audioplayers_android ses motoru sınıflarının R8 tarafından silinmesini önler
-keep class xyz.luan.audioplayers.** { *; }
-keepclassmembers class xyz.luan.audioplayers.** { *; }
-dontwarn xyz.luan.audioplayers.**

# google_mobile_ads / AdMob R8 koruması
-keep class io.flutter.plugins.googlemobileads.** { *; }
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
