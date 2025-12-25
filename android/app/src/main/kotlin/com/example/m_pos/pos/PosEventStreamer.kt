package com.example.m_pos.pos

import io.flutter.plugin.common.EventChannel
import android.os.Handler
import android.os.Looper
import android.util.Log

/**
 * Manages the EventChannel to stream hardware events back to Flutter.
 */
class PosEventStreamer : EventChannel.StreamHandler {
    companion object {
        private const val TAG = "PosEventStreamer"
    }

    private var eventSink: EventChannel.EventSink? = null
    private val uiHandler = Handler(Looper.getMainLooper())

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        Log.d(TAG, "Flutter is listening to hardware events")
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        Log.d(TAG, "Flutter stopped listening to hardware events")
        eventSink = null
    }

    fun sendEvent(type: String, data: Map<String, Any?>? = null) {
        val event = mutableMapOf<String, Any?>("type" to type)
        data?.let { event["data"] = it }
        
        uiHandler.post {
            eventSink?.success(event)
        }
    }
}

