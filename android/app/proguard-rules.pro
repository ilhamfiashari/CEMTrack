# Flutter engine / embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase / Google Play services
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Google Sign-In (Credential Manager)
-keep class androidx.credentials.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }

# TFLite / LiteRT model runtime
-keep class org.tensorflow.lite.** { *; }
-keep class com.google.ai.edge.litert.** { *; }

# Flutter's deferred-components support references Play Core split-install
# classes that aren't on the classpath since this app doesn't use dynamic
# feature modules. Safe to silence per Flutter's own guidance.
-dontwarn com.google.android.play.core.**
