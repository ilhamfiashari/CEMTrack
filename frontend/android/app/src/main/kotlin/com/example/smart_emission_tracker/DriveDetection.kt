package com.example.smart_emission_tracker

import android.Manifest
import android.annotation.SuppressLint
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.location.ActivityRecognition
import com.google.android.gms.location.ActivityTransition
import com.google.android.gms.location.ActivityTransitionRequest
import com.google.android.gms.location.ActivityTransitionResult
import com.google.android.gms.location.DetectedActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Sensor gerak perangkat (Activity Recognition) untuk pengukuran otomatis.
 *
 * Google Play Services memberi tahu saat pengguna mulai atau berhenti berada
 * di kendaraan, hemat baterai karena dihitung oleh chip sensor. Selama aplikasi
 * hidup kabarnya diteruskan ke Dart; bila aplikasi sudah ditutup, tampil
 * notifikasi yang membuka aplikasi dan langsung mengukur.
 */
object DriveDetection : MethodChannel.MethodCallHandler {
    private const val CHANNEL = "cemtrack/drive"
    private const val EXTRA_START = "start_measuring"
    private const val NOTIFICATION_CHANNEL = "cemtrack_drive_channel"
    private const val NOTIFICATION_ID = 2002

    private var channel: MethodChannel? = null
    private var context: Context? = null
    private var startRequested = false
    private var wakeLock: PowerManager.WakeLock? = null

    fun attach(context: Context, messenger: BinaryMessenger) {
        this.context = context
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        keepAwake(false)
    }

    fun onIntent(context: Context, intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_START, false) != true) return
        intent.removeExtra(EXTRA_START)
        NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
        startRequested = true
        channel?.invokeMethod("startRequested", null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(result)
            "stop" -> stop(result)
            "keepAwake" -> {
                keepAwake(call.arguments == true)
                result.success(null)
            }
            "takeStartRequest" -> {
                result.success(startRequested)
                startRequested = false
            }
            else -> result.notImplemented()
        }
    }

    @SuppressLint("MissingPermission")
    private fun start(result: MethodChannel.Result) {
        val context = context ?: return result.success(false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.ACTIVITY_RECOGNITION) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return result.success(false)
        }
        val transitions = listOf(
            DetectedActivity.IN_VEHICLE to ActivityTransition.ACTIVITY_TRANSITION_ENTER,
            DetectedActivity.IN_VEHICLE to ActivityTransition.ACTIVITY_TRANSITION_EXIT,
            DetectedActivity.ON_BICYCLE to ActivityTransition.ACTIVITY_TRANSITION_ENTER,
            DetectedActivity.WALKING to ActivityTransition.ACTIVITY_TRANSITION_ENTER,
        ).map { (activity, change) ->
            ActivityTransition.Builder()
                .setActivityType(activity)
                .setActivityTransition(change)
                .build()
        }
        ActivityRecognition.getClient(context)
            .requestActivityTransitionUpdates(ActivityTransitionRequest(transitions), pendingIntent(context))
            .addOnSuccessListener { result.success(true) }
            // Tanpa Play Services deteksi tetap jalan dari kecepatan GPS.
            .addOnFailureListener { result.success(false) }
    }

    @SuppressLint("MissingPermission")
    private fun stop(result: MethodChannel.Result) {
        val context = context ?: return result.success(null)
        ActivityRecognition.getClient(context)
            .removeActivityTransitionUpdates(pendingIntent(context))
            .addOnCompleteListener { result.success(null) }
    }

    private fun pendingIntent(context: Context): PendingIntent {
        // Play Services mengisi hasilnya ke intent ini, jadi harus MUTABLE;
        // aman karena tujuannya eksplisit ke receiver yang tidak diekspor.
        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        return PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, DriveTransitionReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or mutable,
        )
    }

    /** CPU tetap menyala hanya selama mengukur, bukan selama siaga. */
    @SuppressLint("WakelockTimeout")
    private fun keepAwake(on: Boolean) {
        if (on) {
            val context = context ?: return
            if (wakeLock?.isHeld == true) return
            val power = context.getSystemService(Context.POWER_SERVICE) as PowerManager
            wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "CEMTrack:Measuring").apply {
                setReferenceCounted(false)
                acquire()
            }
        } else {
            wakeLock?.let { if (it.isHeld) it.release() }
            wakeLock = null
        }
    }

    fun onTransition(context: Context, activity: Int, change: Int) {
        val enter = change == ActivityTransition.ACTIVITY_TRANSITION_ENTER
        val name = when (activity) {
            DetectedActivity.IN_VEHICLE -> if (enter) "vehicle" else "vehicleEnd"
            DetectedActivity.ON_BICYCLE -> "bicycle"
            DetectedActivity.WALKING -> "walking"
            else -> return
        }
        val channel = channel
        if (channel != null) {
            channel.invokeMethod("activity", name)
        } else if (name == "vehicle") {
            offerToMeasure(context)
        }
    }

    @SuppressLint("MissingPermission")
    private fun offerToMeasure(context: Context) {
        val notifications = NotificationManagerCompat.from(context)
        if (!notifications.areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notifications.createNotificationChannel(
                NotificationChannel(
                    NOTIFICATION_CHANNEL,
                    context.getString(R.string.drive_channel),
                    NotificationManager.IMPORTANCE_HIGH,
                ),
            )
        }
        val open = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_START, true)
        notifications.notify(
            NOTIFICATION_ID,
            NotificationCompat.Builder(context, NOTIFICATION_CHANNEL)
                .setSmallIcon(R.drawable.ic_stat_drive)
                .setContentTitle(context.getString(R.string.drive_offer_title))
                .setContentText(context.getString(R.string.drive_offer_text))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .setTimeoutAfter(15 * 60 * 1000L)
                .setContentIntent(
                    PendingIntent.getActivity(
                        context,
                        1,
                        open,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
                .build(),
        )
    }
}

class DriveTransitionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!ActivityTransitionResult.hasResult(intent)) return
        ActivityTransitionResult.extractResult(intent)?.transitionEvents?.forEach {
            DriveDetection.onTransition(context, it.activityType, it.transitionType)
        }
    }
}
