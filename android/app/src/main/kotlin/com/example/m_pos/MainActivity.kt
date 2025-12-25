package com.example.m_pos

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import com.example.m_pos.pos.PosMethodHandler
import com.example.m_pos.pos.PosEventStreamer

class MainActivity: FlutterActivity() {
    private val METHOD_CHANNEL = "pos_sdk"
    private val EVENT_CHANNEL = "pos_events"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val streamer = PosEventStreamer()
        
        // Setup EventChannel for streaming hardware updates
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(streamer)

        // Setup MethodChannel for commands
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler(PosMethodHandler(this, streamer))
    }
}
