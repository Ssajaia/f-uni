# Flutter-specific ProGuard rules
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.ssajaia.f_uni.** { *; }

# file_picker
-keep class com.mr.flutter.plugin.filepicker.** { *; }

# Keep JSON-related classes
-keepattributes *Annotation*
-keepattributes Signature
