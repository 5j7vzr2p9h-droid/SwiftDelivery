package com.swiftdelivery.driver

import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.content.IntentSender
import android.os.Build
import android.os.Bundle
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.common.api.ResolvableApiException
import com.google.android.gms.location.LocationRequest
import com.google.android.gms.location.LocationServices
import com.google.android.gms.location.LocationSettingsRequest
import com.google.android.gms.location.LocationSettingsStatusCodes
import com.google.android.gms.location.Priority
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private companion object {
        // Must match LocationServiceImpl's channel in Dart.
        const val LOCATION_SETTINGS_CHANNEL = "com.swiftdelivery.driver/location_settings"
        const val RESOLVE_LOCATION_SETTINGS_REQUEST = 0x10C5
        // Same as geolocator's request in LocationServiceImpl (accuracy high, every 3 seconds), so the settings
        // this turns on are the ones its stream checks.
        const val LOCATION_INTERVAL_MS = 3000L
    }

    private var pendingLocationSettings: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createOrderChannel()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_SETTINGS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "enable") enableLocation(result) else result.notImplemented()
            }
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

    // Google's dialog that turns on the device's location, or Google Location Accuracy which the high accuracy
    // needs. geolocator shows it only with the activity, which its foreground service never gets, so its stream
    // just fails. Answers true once the settings are met, false when the rider declines, and null when no dialog
    // can meet them (no Google Play services), for the settings to be opened instead.
    private fun enableLocation(result: MethodChannel.Result) {
        if (pendingLocationSettings != null) {
            result.error("pending", "The location settings dialog is already shown", null)
            return
        }

        val request = LocationSettingsRequest.Builder()
            .addLocationRequest(LocationRequest.Builder(Priority.PRIORITY_HIGH_ACCURACY, LOCATION_INTERVAL_MS).build())
            .build()
        LocationServices.getSettingsClient(this)
            .checkLocationSettings(request)
            .addOnSuccessListener { result.success(true) }
            .addOnFailureListener { error ->
                when {
                    error is ResolvableApiException -> try {
                        pendingLocationSettings = result
                        error.startResolutionForResult(this, RESOLVE_LOCATION_SETTINGS_REQUEST)
                    } catch (_: IntentSender.SendIntentException) {
                        pendingLocationSettings = null
                        result.success(null)
                    }
                    // Nothing on the device can meet them, and geolocator follows the rider anyway then.
                    error is ApiException && error.statusCode == LocationSettingsStatusCodes.SETTINGS_CHANGE_UNAVAILABLE ->
                        result.success(true)
                    else -> result.success(null)
                }
            }
    }

    @Deprecated("Needed by ResolvableApiException.startResolutionForResult")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == RESOLVE_LOCATION_SETTINGS_REQUEST) {
            pendingLocationSettings?.success(resultCode == Activity.RESULT_OK)
            pendingLocationSettings = null
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }
}
