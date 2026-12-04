package com.walkly.app.walkly_app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.IBinder
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class WalklyStepService : Service(), SensorEventListener {

    companion object {
        const val CHANNEL_LIVE = "walkly_live_tracking"
        const val CHANNEL_REMINDER = "walkly_reminders"
        const val NOTIF_LIVE_ID = 4101
        const val NOTIF_REMINDER_ID = 4102
        const val NOTIF_GOAL_ID = 4103

        const val ACTION_START = "com.walkly.app.ACTION_START"
        const val ACTION_SYNC = "com.walkly.app.ACTION_SYNC"
        const val ACTION_TOGGLE_PAUSE = "com.walkly.app.ACTION_TOGGLE_PAUSE"
        const val ACTION_SET_PAUSED = "com.walkly.app.ACTION_SET_PAUSED"
        const val ACTION_REMINDER = "com.walkly.app.ACTION_REMINDER"

        const val BROADCAST_UPDATE = "com.walkly.app.STEP_UPDATE"
        const val EXTRA_DELTA = "delta"
        const val EXTRA_PAUSED = "paused"
        const val EXTRA_STEPS = "steps"
        const val EXTRA_GOAL = "goal"
        const val EXTRA_WEIGHT = "weightKg"
        const val EXTRA_HEIGHT = "heightCm"

        const val PREFS_NAME = "walkly_prefs"
        const val KEY_BG_STEPS = "native_bg_steps"
        const val KEY_BG_DATE = "native_bg_date"
        const val KEY_PAUSED = "native_is_paused"
        const val KEY_DISPLAY_STEPS = "native_display_steps"
        const val KEY_GOAL = "native_goal"
        const val KEY_WEIGHT = "native_weight"
        const val KEY_HEIGHT = "native_height"
        const val KEY_GOAL_NOTIFIED_DATE = "native_goal_notified_date"

        @Volatile
        var isRunning: Boolean = false

        fun todayDateKey(): String {
            return SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        }

        fun ensureChannels(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            val liveChannel = NotificationChannel(
                CHANNEL_LIVE,
                "Walkly Live Step Counter",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows your live daily steps, calories, and distance"
                setShowBadge(false)
                enableLights(false)
                enableVibration(false)
            }
            nm.createNotificationChannel(liveChannel)

            val reminderChannel = NotificationChannel(
                CHANNEL_REMINDER,
                "Walkly Reminders & Goals",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Daily walk reminders and step goal celebrations"
                enableLights(true)
                lightColor = Color.parseColor("#FF5E3A")
            }
            nm.createNotificationChannel(reminderChannel)
        }

        fun showDailyReminder(context: Context, steps: Int, goal: Int) {
            ensureChannels(context)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                return
            }
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val remaining = (goal - steps).coerceAtLeast(0)
            val fmt = NumberFormat.getIntegerInstance(Locale.US)
            val body = if (remaining > 0) {
                "You're ${fmt.format(remaining)} steps away from today's ${fmt.format(goal)} step goal — a quick walk will boost your streak!"
            } else {
                "Amazing! You've hit ${fmt.format(steps)} steps today. Keep the momentum going!"
            }

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPi = PendingIntent.getActivity(
                context,
                4201,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val notif = NotificationCompat.Builder(context, CHANNEL_REMINDER)
                .setSmallIcon(R.drawable.ic_walkly_shoe)
                .setColor(Color.parseColor("#FF5E3A"))
                .setContentTitle("Daily Walk Reminder")
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setContentIntent(openPi)
                .setAutoCancel(true)
                .build()

            nm.notify(NOTIF_REMINDER_ID, notif)
        }

        fun showGoalReachedNotification(context: Context, goal: Int) {
            ensureChannels(context)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                return
            }
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val fmt = NumberFormat.getIntegerInstance(Locale.US)
            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPi = PendingIntent.getActivity(
                context,
                4202,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val notif = NotificationCompat.Builder(context, CHANNEL_REMINDER)
                .setSmallIcon(R.drawable.ic_walkly_shoe)
                .setColor(Color.parseColor("#10B981"))
                .setContentTitle("Daily Goal Reached!")
                .setContentText("Awesome work! You crushed ${fmt.format(goal)} steps today.")
                .setContentIntent(openPi)
                .setAutoCancel(true)
                .build()
            nm.notify(NOTIF_GOAL_ID, notif)
        }
    }

    private var sensorManager: SensorManager? = null
    private var stepCounterSensor: Sensor? = null
    private var stepDetectorSensor: Sensor? = null
    private var baselineSteps: Float = -1f
    private var sessionAccumulated: Int = 0
    private var isPaused: Boolean = false
    private var displaySteps: Int = 0
    private var dailyGoal: Int = 10000
    private var weightKg: Int = 65
    private var heightCm: Int = 172

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        ensureChannels(this)

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        stepCounterSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        stepDetectorSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_DETECTOR)

        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        isPaused = prefs.getBoolean(KEY_PAUSED, false)
        displaySteps = prefs.getInt(KEY_DISPLAY_STEPS, 0)
        dailyGoal = prefs.getInt(KEY_GOAL, 10000).coerceAtLeast(1000)
        weightKg = prefs.getInt(KEY_WEIGHT, 65).coerceIn(30, 180)
        heightCm = prefs.getInt(KEY_HEIGHT, 172).coerceIn(120, 220)

        ensureDateFreshness()
        promoteForeground()
        if (!isPaused) {
            registerSensor()
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        ensureDateFreshness()
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        when (intent?.action) {
            ACTION_TOGGLE_PAUSE -> {
                isPaused = !isPaused
                prefs.edit().putBoolean(KEY_PAUSED, isPaused).apply()
                if (isPaused) {
                    unregisterSensor()
                } else {
                    baselineSteps = -1f
                    sessionAccumulated = 0
                    registerSensor()
                }
                emitBroadcast(delta = 0, paused = isPaused)
            }
            ACTION_SET_PAUSED -> {
                val targetPaused = intent.getBooleanExtra(EXTRA_PAUSED, false)
                isPaused = targetPaused
                prefs.edit().putBoolean(KEY_PAUSED, isPaused).apply()
                if (isPaused) {
                    unregisterSensor()
                } else {
                    baselineSteps = -1f
                    sessionAccumulated = 0
                    registerSensor()
                }
            }
            ACTION_SYNC, ACTION_START -> {
                if (intent.hasExtra(EXTRA_STEPS)) {
                    displaySteps = intent.getIntExtra(EXTRA_STEPS, displaySteps).coerceAtLeast(0)
                }
                if (intent.hasExtra(EXTRA_GOAL)) {
                    dailyGoal = intent.getIntExtra(EXTRA_GOAL, dailyGoal).coerceAtLeast(1000)
                }
                if (intent.hasExtra(EXTRA_WEIGHT)) {
                    weightKg = intent.getIntExtra(EXTRA_WEIGHT, weightKg).coerceIn(30, 180)
                }
                if (intent.hasExtra(EXTRA_HEIGHT)) {
                    heightCm = intent.getIntExtra(EXTRA_HEIGHT, heightCm).coerceIn(120, 220)
                }
                if (intent.hasExtra(EXTRA_PAUSED)) {
                    isPaused = intent.getBooleanExtra(EXTRA_PAUSED, isPaused)
                }
                prefs.edit()
                    .putInt(KEY_DISPLAY_STEPS, displaySteps)
                    .putInt(KEY_GOAL, dailyGoal)
                    .putInt(KEY_WEIGHT, weightKg)
                    .putInt(KEY_HEIGHT, heightCm)
                    .putBoolean(KEY_PAUSED, isPaused)
                    .apply()

                if (isPaused) {
                    unregisterSensor()
                } else {
                    registerSensor()
                }
            }
            ACTION_REMINDER -> {
                showDailyReminder(this, displaySteps, dailyGoal)
            }
        }

        promoteForeground()
        updateNotification()
        return START_STICKY
    }

    private fun ensureDateFreshness() {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val today = todayDateKey()
        val storedDate = prefs.getString(KEY_BG_DATE, null)
        if (storedDate != today) {
            displaySteps = 0
            baselineSteps = -1f
            sessionAccumulated = 0
            prefs.edit()
                .putString(KEY_BG_DATE, today)
                .putInt(KEY_BG_STEPS, 0)
                .putInt(KEY_DISPLAY_STEPS, 0)
                .apply()
        }
    }

    private fun hasActivityPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACTIVITY_RECOGNITION
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun promoteForeground() {
        val notification = buildLiveNotification()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                if (hasActivityPermission()) {
                    startForeground(
                        NOTIF_LIVE_ID,
                        notification,
                        ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH
                    )
                } else {
                    val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    nm.notify(NOTIF_LIVE_ID, notification)
                }
            } else {
                startForeground(NOTIF_LIVE_ID, notification)
            }
        } catch (_: SecurityException) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(NOTIF_LIVE_ID, notification)
        } catch (_: Exception) {
        }
    }

    private fun updateNotification() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
            != PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(NOTIF_LIVE_ID, buildLiveNotification())
    }

    private fun buildLiveNotification(): Notification {
        val fmt = NumberFormat.getIntegerInstance(Locale.US)
        val pct = ((displaySteps.toDouble() / dailyGoal.toDouble()) * 100.0).toInt().coerceIn(0, 100)
        val strideMeters = (heightCm * 0.415) / 100.0
        val distKm = (displaySteps * strideMeters) / 1000.0
        val kcal = (distKm * weightKg * 0.87).toInt()
        val mins = (displaySteps / 160.0).toInt()

        val remoteViews = RemoteViews(packageName, R.layout.walkly_notification).apply {
            setTextViewText(
                R.id.notif_steps_title,
                "${fmt.format(displaySteps)} / ${fmt.format(dailyGoal)} steps"
            )
            setTextViewText(R.id.notif_percent, "$pct%")
            setProgressBar(R.id.notif_progress, 100, pct, false)
            setTextViewText(
                R.id.notif_metrics,
                "$kcal kcal  •  ${String.format(Locale.US, "%.1f", distKm)} km  •  $mins min"
            )
            if (isPaused) {
                setTextViewText(R.id.notif_status, "Paused")
                setTextColor(R.id.notif_status, Color.parseColor("#F59E0B"))
            } else {
                setTextViewText(R.id.notif_status, "Live")
                setTextColor(R.id.notif_status, Color.parseColor("#10B981"))
            }
        }

        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openPi = PendingIntent.getActivity(
            this,
            4110,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val toggleIntent = Intent(this, WalklyStepService::class.java).apply {
            action = ACTION_TOGGLE_PAUSE
        }
        val togglePi = PendingIntent.getService(
            this,
            4111,
            toggleIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val pauseLabel = if (isPaused) "Resume" else "Pause"

        return NotificationCompat.Builder(this, CHANNEL_LIVE)
            .setSmallIcon(R.drawable.ic_walkly_shoe)
            .setColor(Color.parseColor("#FF5E3A"))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setCustomContentView(remoteViews)
            .setCustomBigContentView(remoteViews)
            .setContentIntent(openPi)
            .addAction(0, pauseLabel, togglePi)
            .addAction(0, "Open", openPi)
            .build()
    }

    private fun registerSensor() {
        if (!hasActivityPermission() || isPaused) return
        val sm = sensorManager ?: return
        sm.unregisterListener(this)
        val sensor = stepCounterSensor ?: stepDetectorSensor ?: return
        sm.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
    }

    private fun unregisterSensor() {
        sensorManager?.unregisterListener(this)
    }

    override fun onSensorChanged(event: SensorEvent?) {
        event ?: return
        if (isPaused) return
        ensureDateFreshness()

        var increment = 0
        when (event.sensor.type) {
            Sensor.TYPE_STEP_COUNTER -> {
                val total = event.values.firstOrNull() ?: return
                if (baselineSteps < 0f) {
                    baselineSteps = total
                    return
                }
                val delta = (total - baselineSteps).toInt().coerceAtLeast(0)
                if (delta > sessionAccumulated) {
                    increment = delta - sessionAccumulated
                    sessionAccumulated = delta
                }
            }
            Sensor.TYPE_STEP_DETECTOR -> {
                increment = 1
            }
        }

        if (increment > 0) {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            displaySteps += increment
            val pendingBg = prefs.getInt(KEY_BG_STEPS, 0) + increment
            prefs.edit()
                .putInt(KEY_DISPLAY_STEPS, displaySteps)
                .putInt(KEY_BG_STEPS, pendingBg)
                .apply()

            // Fire goal celebration notification once per day
            val today = todayDateKey()
            val alreadyNotified = prefs.getString(KEY_GOAL_NOTIFIED_DATE, null) == today
            if (displaySteps >= dailyGoal && !alreadyNotified) {
                prefs.edit().putString(KEY_GOAL_NOTIFIED_DATE, today).apply()
                showGoalReachedNotification(this, dailyGoal)
            }

            updateNotification()
            emitBroadcast(delta = increment, paused = isPaused)
        }
    }

    private fun emitBroadcast(delta: Int, paused: Boolean) {
        val intent = Intent(BROADCAST_UPDATE).apply {
            setPackage(packageName)
            putExtra(EXTRA_DELTA, delta)
            putExtra(EXTRA_PAUSED, paused)
        }
        sendBroadcast(intent)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        isRunning = false
        unregisterSensor()
        super.onDestroy()
    }
}
