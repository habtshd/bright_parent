# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Suppress Flutter engine Play Core deferred components warnings
-dontwarn com.google.android.play.core.**

# Flutter Secure Storage (Android Keystore integration)
-keep class androidx.security.crypto.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }

# Video Player & ExoPlayer
-keep class androidx.media3.** { *; }
-keep class com.google.android.exoplayer2.** { *; }
-keep class io.flutter.plugins.videoplayer.** { *; }

# Flutter TTS (Text-to-Speech)
-keep class android.speech.tts.** { *; }
-keep class com.tundralabs.fluttertts.** { *; }

# Local Auth & Biometrics
-keep class androidx.biometric.** { *; }
-keep class io.flutter.plugins.localauth.** { *; }

# Firebase Core & Firebase Messaging
-keep class com.google.firebase.** { *; }
-keep class io.flutter.plugins.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep standard JNI platform channel classes
-keepclasseswithmembernames class * {
    native <methods>;
}
