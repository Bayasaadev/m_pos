package com.example.m_pos.pos

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import android.content.Context
import com.dspread.xpos.QPOSService
import android.util.Log

/**
 * Handles incoming MethodChannel calls from Flutter and routes them to QPosManager.
 */
class PosMethodHandler(private val context: Context, private val streamer: PosEventStreamer) : MethodChannel.MethodCallHandler {
    companion object {
        private const val TAG = "PosMethodHandler"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "init" -> {
                Log.d(TAG, "Initializing POS SDK from Flutter")
                val listener = QPosListener { type, data ->
                    streamer.sendEvent(type, data)
                }
                QPosManager.init(context, QPOSService.CommunicationMode.BLUETOOTH, listener)
                result.success(true)
            }
            "connect" -> {
                val address = call.argument<String>("address")
                if (address != null) {
                    Log.d(TAG, "Connecting to device: $address")
                    // Parameters: autoConnect=true, bondTime=25, address
                    QPosManager.getService()?.connectBluetoothDevice(true, 25, address)
                    result.success(true)
                } else {
                    result.error("INVALID_ADDRESS", "Address is required", null)
                }
            }
            "disconnect" -> {
                QPosManager.disconnect()
                result.success(true)
            }
            "scan" -> {
                val timeout = call.argument<Int>("timeout") ?: 30
                QPosManager.scan(context, timeout)
                result.success(true)
            }
            "stopScan" -> {
                QPosManager.stopScan()
                result.success(true)
            }
            "startTrade" -> {
                val amount = call.argument<String>("amount") ?: "0"
                val timeout = call.argument<Int>("timeout") ?: 60
                QPosManager.startTrade(amount, timeout)
                result.success(true)
            }
            "stopTrade" -> {
                QPosManager.stopTrade()
                result.success(true)
            }
            "getPosId" -> {
                QPosManager.getPosId()
                result.success(true)
            }
            "getPosInfo" -> {
                QPosManager.getPosInfo()
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }
}

