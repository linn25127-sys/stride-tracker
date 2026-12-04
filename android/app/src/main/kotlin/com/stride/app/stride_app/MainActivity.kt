package com.stride.app.stride_app

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(), SensorEventListener {
    private val controlChannel = "stride/step_control"
    private val streamChannel = "stride/step_stream"
    private val permissionReqCode = 4021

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, controlChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStatus" -> {
                        val hasHardware = stepCounterSensor != null || stepDetectorSensor != null
                        val hasPerm = hasActivityPermission()
                        result.success(
                            mapOf(
                                "hasHardware" to hasHardware,
                                "hasPermission" to hasPerm,
                                "sensorType" to when {
                                    stepCounterSensor != null -> "TYPE_STEP_COUNTER"
                                    stepDetectorSensor != null -> "TYPE_STEP_DETECTOR"
                                    else -> "NONE"
                                }
                            )
                        )
                    }
                    "requestPermission" -> {
                        if (hasActivityPermission()) {
                            registerStepSensor()
                            result.success(true)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
                                permissionReqCode
                            )
                            result.success(false)
                        } else {
                            registerStepSensor()
                            result.success(true)
                        }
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
        if (requestCode == permissionReqCode &&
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

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // Not needed.
    }

    override fun onDestroy() {
        unregisterStepSensor()
        super.onDestroy()
    }
}
