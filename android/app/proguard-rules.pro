# ----------------------------------
# NUCLEAR OPTION: KEEP ALL FLUTTER
# ----------------------------------
-keep class io.flutter.** { *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep ALL plugin-related classes
-keep class * implements io.flutter.embedding.engine.plugins.FlutterPlugin { *; }
-keep class * implements io.flutter.plugin.common.MethodChannel$MethodCallHandler { *; }
-keep class * implements io.flutter.plugin.common.EventChannel$StreamHandler { *; }

# Keep the plugin registrant
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# ----------------------------------
# KEEP EVERYTHING IN YOUR APP
# ----------------------------------
-keep class com.alphasoftlabs.boomerang.** { *; }
-keepclassmembers class com.alphasoftlabs.boomerang.** { *; }

# ----------------------------------
# SPECIFIC PLUGINS
# ----------------------------------
# Path Provider
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class dev.flutter.pigeon.** { *; }

# Video Player
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class io.flutter.plugins.videoplayer.VideoPlayerPlugin { *; }

# Video Trimmer (uses video_player internally)
-keep class com.example.video_trimmer.** { *; }


# Hive
-keep class io.flutter.plugins.hive.** { *; }

# Gson
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# ----------------------------------
# REFLECTION
# ----------------------------------
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

-dontwarn com.google.android.play.core.**