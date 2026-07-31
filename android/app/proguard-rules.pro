# WorkManager / Room — google_mobile_ads worker’ları (dar keep; paket geneli YOK)
-keep class * extends androidx.work.Worker
-keep class * extends androidx.work.ListenableWorker
-keep class androidx.work.impl.WorkDatabase
-keep class androidx.work.impl.WorkDatabase_Impl
-keep class * extends androidx.room.RoomDatabase
-dontwarn androidx.work.impl.**
-dontwarn androidx.room.**

# Application Configuration.Provider (manifest android:name)
-keep class com.falcibaba.falci_baba.FalciBabaApplication { *; }
-keep class * implements androidx.startup.Initializer

# Daha iyi karartma / optimizasyon (Play skorları)
-repackageclasses
-allowaccessmodification

# Flutter deferred components (play-core opsiyonel)
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
