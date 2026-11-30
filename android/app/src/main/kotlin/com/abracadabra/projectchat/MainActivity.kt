package com.abracadabra.projectchat

import android.content.Context
import android.content.Intent
import android.hardware.display.DisplayManager
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SCREEN_SHARE_CHANNEL = "com.abracadabra.projectchat/screen_share"
        private const val LIFECYCLE_CHANNEL = "com.abracadabra.projectchat/call_lifecycle"
        private const val AUDIO_FOCUS_CHANNEL = "com.abracadabra.projectchat/audio_focus"
        private const val WEBRTC_VIRTUAL_DISPLAY_NAME = "WebRTC_ScreenCapture"
        private const val ISOLATE_HOLDER_SERVICE_CLASS =
            "de.julianassmann.flutter_background.IsolateHolderService"
    }

    private var screenShareChannel: MethodChannel? = null
    private var lifecycleChannel: MethodChannel? = null
    private var audioFocusChannel: MethodChannel? = null

    private var displayManager: DisplayManager? = null
    private var displayListenerRegistered = false
    private var activeScreenShareDisplayId: Int? = null

    private var audioManager: AudioManager? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private var hasAudioFocus = false

    private val mainHandler = Handler(Looper.getMainLooper())

    private val audioFocusListener = AudioManager.OnAudioFocusChangeListener { focusChange ->
        val state = when (focusChange) {
            AudioManager.AUDIOFOCUS_GAIN -> "gain"
            AudioManager.AUDIOFOCUS_LOSS -> "loss"
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> "loss_transient"
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> "loss_transient_can_duck"
            else -> "unknown"
        }
        mainHandler.post {
            audioFocusChannel?.invokeMethod("onAudioFocusChanged", state)
        }
    }

    private val displayListener = object : DisplayManager.DisplayListener {
        override fun onDisplayAdded(displayId: Int) {
            val display = displayManager?.getDisplay(displayId) ?: return
            if (display.name == WEBRTC_VIRTUAL_DISPLAY_NAME) {
                activeScreenShareDisplayId = displayId
            }
        }

        override fun onDisplayRemoved(displayId: Int) {
            if (displayId == activeScreenShareDisplayId) {
                activeScreenShareDisplayId = null
                mainHandler.post {
                    screenShareChannel?.invokeMethod("onSystemScreenShareStopped", null)
                }
            }
        }

        override fun onDisplayChanged(displayId: Int) {}
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        displayManager = getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
        audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager

        screenShareChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SCREEN_SHARE_CHANNEL
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "isScreenShareSupported" -> {
                        val supported = Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP &&
                            getSystemService(Context.MEDIA_PROJECTION_SERVICE) is MediaProjectionManager
                        result.success(supported)
                    }
                    "startDisplayMonitor" -> {
                        registerScreenShareDisplayMonitor()
                        result.success(true)
                    }
                    "stopDisplayMonitor" -> {
                        unregisterScreenShareDisplayMonitor()
                        result.success(true)
                    }
                    "stopScreenShareService" -> {
                        stopIsolateHolderServiceSafely()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        lifecycleChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            LIFECYCLE_CHANNEL
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "startCallSession" -> {
                        CallTaskCleanupService.hasActiveCall = true
                        CallTaskCleanupService.onTaskRemovedCallback = {
                            mainHandler.post {
                                lifecycleChannel?.invokeMethod("onTaskRemoved", null)
                            }
                        }
                        try {
                            startService(Intent(this@MainActivity, CallTaskCleanupService::class.java))
                        } catch (_: Exception) {
                            // Best-effort; ignore if background start restricted.
                        }
                        result.success(true)
                    }
                    "endCallSession" -> {
                        CallTaskCleanupService.hasActiveCall = false
                        CallTaskCleanupService.onTaskRemovedCallback = null
                        stopCallCleanupServiceSafely()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        audioFocusChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_FOCUS_CHANNEL
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestAudioFocus" -> {
                        result.success(requestCallAudioFocus())
                    }
                    "abandonAudioFocus" -> {
                        abandonCallAudioFocus()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun requestCallAudioFocus(): Boolean {
        val am = audioManager ?: return false
        if (hasAudioFocus) return true

        val res = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()
            val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attrs)
                .setAcceptsDelayedFocusGain(true)
                .setOnAudioFocusChangeListener(audioFocusListener, mainHandler)
                .build()
            audioFocusRequest = req
            am.requestAudioFocus(req)
        } else {
            @Suppress("DEPRECATION")
            am.requestAudioFocus(
                audioFocusListener,
                AudioManager.STREAM_VOICE_CALL,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT
            )
        }
        hasAudioFocus = res == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        return hasAudioFocus
    }

    private fun abandonCallAudioFocus() {
        val am = audioManager ?: return
        if (!hasAudioFocus) return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioFocusRequest?.let { am.abandonAudioFocusRequest(it) }
                audioFocusRequest = null
            } else {
                @Suppress("DEPRECATION")
                am.abandonAudioFocus(audioFocusListener)
            }
        } catch (_: Exception) {
        } finally {
            hasAudioFocus = false
        }
    }

    private fun registerScreenShareDisplayMonitor() {
        val manager = displayManager ?: return
        activeScreenShareDisplayId = null
        for (display in manager.displays) {
            if (display.name == WEBRTC_VIRTUAL_DISPLAY_NAME) {
                activeScreenShareDisplayId = display.displayId
                break
            }
        }
        if (!displayListenerRegistered) {
            manager.registerDisplayListener(displayListener, mainHandler)
            displayListenerRegistered = true
        }
    }

    private fun unregisterScreenShareDisplayMonitor() {
        activeScreenShareDisplayId = null
        if (displayListenerRegistered) {
            displayManager?.unregisterDisplayListener(displayListener)
            displayListenerRegistered = false
        }
    }

    private fun stopIsolateHolderServiceSafely() {
        try {
            val intent = Intent().setClassName(this, ISOLATE_HOLDER_SERVICE_CLASS)
            stopService(intent)
        } catch (_: Exception) {
        }
    }

    private fun stopCallCleanupServiceSafely() {
        try {
            stopService(Intent(this, CallTaskCleanupService::class.java))
        } catch (_: Exception) {
        }
    }

    override fun onDestroy() {
        unregisterScreenShareDisplayMonitor()
        abandonCallAudioFocus()
        if (isFinishing) {
            CallTaskCleanupService.hasActiveCall = false
            CallTaskCleanupService.onTaskRemovedCallback = null
            stopIsolateHolderServiceSafely()
            stopCallCleanupServiceSafely()
        }
        screenShareChannel?.setMethodCallHandler(null)
        lifecycleChannel?.setMethodCallHandler(null)
        audioFocusChannel?.setMethodCallHandler(null)
        screenShareChannel = null
        lifecycleChannel = null
        audioFocusChannel = null
        super.onDestroy()
    }
}


