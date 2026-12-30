# Keep rules must stay narrow. Blanket "-keep class some.sdk.** { *; }"
# rules are what dropped Play Console obfuscation to 18% (threshold is 25%).
# Library AARs already ship their own consumer rules for Firebase, AdMob,
# Flutter, Pangle, and Vungle.

-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# WorkManager's generated Room database was stripped and crashed startup.
-keep class androidx.work.impl.WorkDatabase { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# TikTok Business SDK reflects into its own classes and Play Billing.
-keep class com.tiktok.** { *; }
-keep class com.android.billingclient.api.** { *; }
-dontwarn com.tiktok.**
