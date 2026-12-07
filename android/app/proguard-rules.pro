-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }
-keep class com.dexterous.** { *; }
-dontwarn com.dexterous.**
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken

-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**
-keepattributes SourceFile,LineNumberTable

# Audio plugins (just_audio / audio_session)
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**
-keep class com.ryanheise.audio_session.** { *; }
-dontwarn com.ryanheise.audio_session.**

# WorkManager + Room: WorkDatabase_Impl is instantiated via reflection
# (Class.forName); stripped/renamed by R8 without these. AdMob SDK pulls in
# androidx.work, so this affects every app with google_mobile_ads.
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keepclasseswithmembernames class * { @androidx.room.* <methods>; }
-dontwarn androidx.work.**
-dontwarn androidx.room.**
