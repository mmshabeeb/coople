# Flutter & deferred / JNI keep rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# LiveKit / WebRTC
-keep class org.webrtc.** { *; }
-keep class livekit.** { *; }
-dontwarn org.webrtc.**

# MLKit / Mobile Scanner
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.**

# Play Core optional splits
-dontwarn com.google.android.play.core.**
