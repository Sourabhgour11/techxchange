# OneSignal ProGuard Rules
-keep class com.onesignal.** { *; }
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.** { *; }

# Keep OneSignal notification classes
-keep class com.onesignal.notifications.** { *; }
-keep class com.onesignal.user.** { *; }

# Keep GMS classes
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.tasks.** { *; }

# Keep Firebase classes
-keep class com.google.firebase.messaging.** { *; }
