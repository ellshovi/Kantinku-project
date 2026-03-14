# Flutter related rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**

# Kotlin Standard Library
-keep class kotlin.** { *; }
-keepclassmembers class kotlin.** { *; }
-dontwarn kotlin.**
-dontwarn kotlinx.**
-keep class kotlinx.** { *; }
-keepclassmembers class kotlinx.** { *; }

# If using Firebase
# Firebase Analytics
-keep class com.google.firebase.analytics.** { *; }
-dontwarn com.google.firebase.analytics.**

# Firebase Auth
-keep class com.google.firebase.auth.** { *; }
-dontwarn com.google.firebase.auth.**

# Google Play Services Measurement API
-keep class com.google.android.gms.measurement.** { *; }
-dontwarn com.google.android.gms.measurement.**
-keep class com.google.android.gms.measurement.api.** { *; }
-dontwarn com.google.android.gms.measurement.api.**

# ReCAPTCHA
-keep class com.google.android.recaptcha.** { *; }
-dontwarn com.google.android.recaptcha.**

# General Firebase rules
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Firebase App Check with Play Integrity API
-keep class com.google.firebase.appcheck.** { *; }
-dontwarn com.google.firebase.appcheck.**

# Specific rule for Play Integrity
-keep class com.google.firebase.appcheck.playintegrity.** { *; }
-dontwarn com.google.firebase.appcheck.playintegrity.**

# If using specific libraries, add their rules as needed