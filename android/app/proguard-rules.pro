# google_mobile_ads / WorkManager release crash
# Failed to create an instance of androidx.work.impl.WorkDatabase
-keep class androidx.work.impl.** { *; }
-keep class androidx.work.** { *; }
-keep class * extends androidx.work.Worker { *; }
-keep class * extends androidx.work.ListenableWorker { *; }
-keep class androidx.work.impl.WorkDatabase { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-dontwarn androidx.work.impl.**
-dontwarn androidx.room.**

-keep class androidx.startup.** { *; }
-keep class * implements androidx.startup.Initializer { *; }
