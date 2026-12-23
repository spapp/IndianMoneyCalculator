# The ads library uses WorkManager, which creates its database and workers by
# class name. Without these rules the release shrinker drops their constructors
# and the app crashes as it opens. Debug builds aren't shrunk, so they hide it.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
-keep class * extends androidx.work.ListenableWorker {
    <init>(android.content.Context, androidx.work.WorkerParameters);
}
