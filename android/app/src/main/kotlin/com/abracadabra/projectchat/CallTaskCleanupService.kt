package com.abracadabra.projectchat

import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.IBinder

/**
 * Lightweight non-foreground Service active only during an active LiveKit call.
 *
 * Uses `android:stopWithTask="false"` in AndroidManifest.xml so Android invokes
 * [onTaskRemoved] when the user swipes the app from Recent Apps.
 * Performs best-effort native cleanup (stops IsolateHolderService, resets audio
 * routing, and notifies Flutter's CallLifecycleService to disconnect LiveKit).
 */
class CallTaskCleanupService : Service() {
    companion object {
        private const val ISOLATE_HOLDER_SERVICE_CLASS =
            "de.julianassmann.flutter_background.IsolateHolderService"

        @Volatile
        var hasActiveCall: Boolean = false

        @Volatile
        var onTaskRemovedCallback: (() -> Unit)? = null
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        return START_NOT_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        if (hasActiveCall) {
            hasActiveCall = false
            try {
                onTaskRemovedCallback?.invoke()
            } catch (_: Exception) {
                // Best-effort notification to Flutter engine.
            }
        }
        stopIsolateHolderServiceSafely()
        resetAudioRoutingSafely()
        stopSelf()
    }

    private fun stopIsolateHolderServiceSafely() {
        try {
            val intent = Intent().setClassName(this, ISOLATE_HOLDER_SERVICE_CLASS)
            stopService(intent)
        } catch (_: Exception) {
        }
    }

    private fun resetAudioRoutingSafely() {
        try {
            val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
            if (audioManager != null) {
                @Suppress("DEPRECATION")
                audioManager.isSpeakerphoneOn = false
                audioManager.mode = AudioManager.MODE_NORMAL
            }
        } catch (_: Exception) {
        }
    }
}
