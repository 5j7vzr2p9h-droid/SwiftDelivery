package com.swiftdelivery.driver

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createOrderChannel()
    }

    // Android 8+ drops a notification whose channel does not exist, and the server names the channel it sends to
    // (DriverApp__Firebase__AndroidChannelId). This id must match that value and the manifest default below.
    private fun createOrderChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "driver_orders",
            "طلبات جديدة",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "تم تعيين طلب لك"
            enableVibration(true)
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }
}
