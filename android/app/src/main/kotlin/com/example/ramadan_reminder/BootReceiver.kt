package com.example.ramadan_reminder

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Log.d("BootReceiver", "Boot received: ${intent.action}")
        
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON" ||
            intent.action == "com.htc.intent.action.QUICKBOOT_POWERON") {
            
            // Start a background service to reschedule notifications
            val serviceIntent = Intent(context, NotificationRescheduleService::class.java)
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
        }
    }
}

class NotificationRescheduleService : android.app.Service() {
    private lateinit var flutterEngine: FlutterEngine
    private lateinit var methodChannel: MethodChannel

    override fun onCreate() {
        super.onCreate()
        
        // Initialize Flutter engine
        flutterEngine = FlutterEngine(this)
        flutterEngine.dartExecutor.executeDartEntrypoint(
            io.flutter.embedding.engine.dart.DartExecutor.DartEntrypoint.createDefault()
        )
        
        // Setup method channel for communication with Flutter
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ramadan_reminder/notifications")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Call Flutter method to reschedule notifications
        methodChannel.invokeMethod("rescheduleNotifications", null, object : MethodChannel.Result {
            override fun success(result: Any?) {
                Log.d("NotificationRescheduleService", "Notifications rescheduled successfully")
                stopSelf()
            }

            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                Log.e("NotificationRescheduleService", "Failed to reschedule notifications: $errorMessage")
                stopSelf()
            }

            override fun notImplemented() {
                Log.e("NotificationRescheduleService", "Reschedule method not implemented")
                stopSelf()
            }
        })

        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): android.os.IBinder? {
        return null
    }

    override fun onDestroy() {
        super.onDestroy()
        flutterEngine.destroy()
    }
}
