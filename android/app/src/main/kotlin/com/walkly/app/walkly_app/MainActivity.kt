package com.walkly.app.walkly_app

import android.Manifest
import android.annotation.SuppressLint
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val controlChannel = "walkly/native"
    private val streamChannel = "walkly/step_stream"
    private val activityPermCode = 5101
    private val notifPermCode = 5102

    private var eventSink: EventChannel.EventSink? = null
    private var receiverRegistered = false

    private val stepReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action != WalklyStepService.BROADCAST_UPDATE) return
            val delta = intent.getIntExtra(WalklyStepService.EXTRA_DELTA, 0)
            val paused = intent.getBooleanExtra(WalklyStepService.EXTRA_PAUSED, false)

            // Clear buffered background steps once delivered live to Flutter
            if (delta > 0 && eventSink != null) {
                val prefs = getSharedPreferences(WalklyStepService.PREFS_NAME, Context.MODE_PRIVATE)
                val cur = prefs.getInt(WalklyStepService.KEY_BG_STEPS, 0)
                prefs.edit().putInt(WalklyStepService.KEY_BG_STEPS, (cur - delta).coerceAtLeast(0)).apply()
            }

            eventSink?.success(
                mapOf(
                    "delta" to delta,
                    "paused" to paused
                )
            )
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        WalklyStepService.ensureChannels(this)

        val prefs = getSharedPreferences(WalklyStepService.PREFS_NAME, Context.MODE_PRIVATE)
        val sm = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        val hasHardwareSensor = sm?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) != null ||
            sm?.getDefaultSensor(Sensor.TYPE_STEP_DETECTOR) != null

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, controlChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPermissions" -> {
                        result.success(
                            mapOf(
                                "physicalActivity" to hasActivityPermission(),
                                "batteryUnrestricted" to isBatteryUnrestricted(),
                                "notifications" to hasNotificationPermission(),
                                "hasHardwareSensor" to hasHardwareSensor,
                                "serviceRunning" to WalklyStepService.isRunning,
                                "isPaused" to prefs.getBoolean(WalklyStepService.KEY_PAUSED, false)
                            )
                        )
                    }
                    "requestPhysicalActivity" -> {
                        if (hasActivityPermission()) {
                            startOrSyncService()
                            result.success(true)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
                                activityPermCode
                            )
                            result.success(false)
                        } else {
                            startOrSyncService()
                            result.success(true)
                        }
                    }
                    "requestNotifications" -> {
                        if (hasNotificationPermission()) {
                            startOrSyncService()
                            result.success(true)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                notifPermCode
                            )
                            result.success(false)
                        } else {
                            startOrSyncService()
                            result.success(true)
                        }
                    }
                    "requestBatteryUnrestricted" -> {
                        requestIgnoreBatteryOptimizations()
                        result.success(isBatteryUnrestricted())
                    }
                    "startTrackingService" -> {
                        val steps = call.argument<Int>("steps") ?: 0
                        val goal = call.argument<Int>("goal") ?: 10000
                        val weightKg = call.argument<Int>("weightKg") ?: 65
                        val heightCm = call.argument<Int>("heightCm") ?: 172
                        val paused = call.argument<Boolean>("paused") ?: false
                        startOrSyncService(
                            steps = steps,
                            goal = goal,
                            weightKg = weightKg,
                            heightCm = heightCm,
                            paused = paused
                        )
                        result.success(true)
                    }
                    "syncNotification" -> {
                        val steps = call.argument<Int>("steps") ?: 0
                        val goal = call.argument<Int>("goal") ?: 10000
                        val weightKg = call.argument<Int>("weightKg") ?: 65
                        val heightCm = call.argument<Int>("heightCm") ?: 172
                        val paused = call.argument<Boolean>("paused") ?: false
                        startOrSyncService(
                            steps = steps,
                            goal = goal,
                            weightKg = weightKg,
                            heightCm = heightCm,
                            paused = paused
                        )
                        result.success(true)
                    }
                    "setTrackingPaused" -> {
                        val paused = call.argument<Boolean>("paused") ?: false
                        prefs.edit().putBoolean(WalklyStepService.KEY_PAUSED, paused).apply()
                        val intent = Intent(this, WalklyStepService::class.java).apply {
                            action = WalklyStepService.ACTION_SET_PAUSED
                            putExtra(WalklyStepService.EXTRA_PAUSED, paused)
                        }
                        launchServiceSafely(intent)
                        result.success(true)
                    }
                    "sendWalkReminder" -> {
                        val steps = call.argument<Int>("steps") ?: 0
                        val goal = call.argument<Int>("goal") ?: 10000
                        WalklyStepService.showDailyReminder(this, steps, goal)
                        result.success(true)
                    }
                    "consumeBackgroundSteps" -> {
                        val today = WalklyStepService.todayDateKey()
                        val bgDate = prefs.getString(WalklyStepService.KEY_BG_DATE, null)
                        val pending = if (bgDate == today) {
                            prefs.getInt(WalklyStepService.KEY_BG_STEPS, 0)
                        } else {
                            0
                        }
                        prefs.edit()
                            .putInt(WalklyStepService.KEY_BG_STEPS, 0)
                            .putString(WalklyStepService.KEY_BG_DATE, today)
                            .apply()
                        result.success(pending)
                    }
                    "saveState" -> {
                        val json = call.argument<String>("json") ?: "{}"
                        prefs.edit().putString("state_json_v2", json).apply()
                        result.success(true)
                    }
                    "loadState" -> {
                        result.success(prefs.getString("state_json_v2", null))
                    }
                    "exitApp" -> {
                        // Close UI activity cleanly while WalklyStepService continues tracking in background
                        finish()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, streamChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    registerUpdateReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                    unregisterUpdateReceiver()
                }
            })
    }

    private fun startOrSyncService(
        steps: Int? = null,
        goal: Int? = null,
        weightKg: Int? = null,
        heightCm: Int? = null,
        paused: Boolean? = null
    ) {
        val intent = Intent(this, WalklyStepService::class.java).apply {
            action = WalklyStepService.ACTION_SYNC
            if (steps != null) putExtra(WalklyStepService.EXTRA_STEPS, steps)
            if (goal != null) putExtra(WalklyStepService.EXTRA_GOAL, goal)
            if (weightKg != null) putExtra(WalklyStepService.EXTRA_WEIGHT, weightKg)
            if (heightCm != null) putExtra(WalklyStepService.EXTRA_HEIGHT, heightCm)
            if (paused != null) putExtra(WalklyStepService.EXTRA_PAUSED, paused)
        }
        launchServiceSafely(intent)
    }

    private fun launchServiceSafely(intent: Intent) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && hasActivityPermission()) {
                ContextCompat.startForegroundService(this, intent)
            } else {
                startService(intent)
            }
        } catch (_: Exception) {
            try {
                startService(intent)
            } catch (_: Exception) {
            }
        }
    }

    private fun registerUpdateReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter(WalklyStepService.BROADCAST_UPDATE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(stepReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(stepReceiver, filter)
        }
        receiverRegistered = true
    }

    private fun unregisterUpdateReceiver() {
        if (!receiverRegistered) return
        try {
            unregisterReceiver(stepReceiver)
        } catch (_: Exception) {
        }
        receiverRegistered = false
    }

    private fun hasActivityPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACTIVITY_RECOGNITION
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun hasNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.POST_NOTIFICATIONS
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun isBatteryUnrestricted(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return true
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    @SuppressLint("BatteryLife")
    private fun requestIgnoreBatteryOptimizations() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        if (isBatteryUnrestricted()) return
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        } catch (_: Exception) {
            try {
                startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            } catch (_: Exception) {
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if ((requestCode == activityPermCode || requestCode == notifPermCode) &&
            grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        ) {
            startOrSyncService()
        }
    }

    override fun onDestroy() {
        unregisterUpdateReceiver()
        super.onDestroy()
    }
}
