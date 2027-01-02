# Flutter engine & plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# PrimeBuild native MethodChannel activity
-keep class com.primebuild.constructioncalculator.MainActivity { *; }

# Google Mobile Ads / AdMob & Native Templates
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-keep class com.google.android.ads.nativetemplates.** { *; }
-dontwarn com.google.android.gms.ads.**

# AndroidX Room, WorkManager & Startup (transitive deps of Google Mobile Ads SDK)
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class androidx.work.** { *; }
-keep class androidx.startup.** { *; }
-keep class androidx.lifecycle.** { *; }
-keep class androidx.appcompat.widget.** { *; }

# Firebase Crashlytics readable stack traces with R8
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
-keep class com.google.firebase.crashlytics.** { *; }
