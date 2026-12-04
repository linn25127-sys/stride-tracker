package com.walkly.app.walkly_app

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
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

class MainActivity : FlutterActivity(), SensorEventListener {
    private val controlChannel = "walkly/native"
    private val streamChannel = "walkly/step_stream"
    private val activityPermCode = 5101

    private var sensorManager: SensorManager? = null
    private var stepCounterSensor: Sensor? = null
    private var stepDetectorSensor: Sensor? = null
    private var eventSink: EventChannel.EventSink? = null
    private var baselineSteps: Float = -1f
    private var accumulatedSteps: Int = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        stepCounterSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        stepDetectorSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_DETECTOR)

        val prefs = getSharedPreferences("walkly_prefs", Context.MODE_PRIVATE)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, controlChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPermissions" -> {
                        result.success(
                            mapOf(
                                "physicalActivity" to hasActivityPermission(),
                                "batteryUnrestricted" to isBatteryUnrestricted(),
                                "hasHardwareSensor" to (stepCounterSensor != null || stepDetectorSensor != null)
                            )
                        )
                    }
                    "requestPhysicalActivity" -> {
                        if (hasActivityPermission()) {
                            registerStepSensor()
                            result.success(true)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
                                activityPermCode
                            )
                            result.success(false)
                        } else {
                            registerStepSensor()
                            result.success(true)
                        }
                    }
                    "requestBatteryUnrestricted" -> {
                        requestIgnoreBatteryOptimizations()
                        result.success(isBatteryUnrestricted())
                    }
                    "saveState" -> {
                        val json = call.argument<String>("json") ?: "{}"
                        prefs.edit().putString("state_json", json).apply()
                        result.success(true)
                    }
                    "loadState" -> {
                        result.success(prefs.getString("state_json", null))
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, streamChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    if (hasActivityPermission()) {
                        registerStepSensor()
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                    unregisterStepSensor()
                }
            })
    }

    private fun hasActivityPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACTIVITY_RECOGNITION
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

    private fun registerStepSensor() {
        val sm = sensorManager ?: return
        sm.unregisterListener(this)
        val sensor = stepCounterSensor ?: stepDetectorSensor ?: return
        sm.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
    }

    private fun unregisterStepSensor() {
        sensorManager?.unregisterListener(this)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == activityPermCode &&
            grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        ) {
            registerStepSensor()
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        event ?: return
        when (event.sensor.type) {
            Sensor.TYPE_STEP_COUNTER -> {
                val total = event.values.firstOrNull() ?: return
                if (baselineSteps < 0f) {
                    baselineSteps = total
                    return
                }
                val delta = (total - baselineSteps).toInt().coerceAtLeast(0)
                if (delta > accumulatedSteps) {
                    val inc = delta - accumulatedSteps
                    accumulatedSteps = delta
                    eventSink?.success(inc)
                }
            }
            Sensor.TYPE_STEP_DETECTOR -> {
                eventSink?.success(1)
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onDestroy() {
        unregisterStepSensor()
        super.onDestroy()
    }
}
