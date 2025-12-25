package com.example.m_pos.pos

import com.dspread.xpos.CQPOSService
import com.dspread.xpos.QPOSService
import android.util.Log
import android.bluetooth.BluetoothDevice
import java.util.Hashtable
import java.util.HashMap

/**
 * Listener to handle all hardware-level callbacks from the QPOS SDK.
 * It translates these into events for the EventChannel.
 */
class QPosListener(private val onEvent: (String, Map<String, Any?>?) -> Unit) : CQPOSService() {
    companion object {
        private const val TAG = "QPosListener"
    }

    override fun onRequestQposConnected() {
        Log.d(TAG, "Device connected")
        onEvent("connected", null)
    }

    override fun onRequestQposDisconnected() {
        Log.d(TAG, "Device disconnected")
        onEvent("disconnected", null)
    }

    override fun onRequestNoQposDetected() {
        Log.d(TAG, "No device detected")
        onEvent("noDeviceDetected", null)
    }

    // New Callback for Scanning
    override fun onDeviceFound(device: BluetoothDevice?) {
        Log.d(TAG, "Device found: ${device?.name} - ${device?.address}")
        onEvent("deviceFound", mapOf(
            "name" to (device?.name ?: "Unknown"),
            "address" to (device?.address ?: "")
        ))
    }

    override fun onRequestDisplay(displayMsg: QPOSService.Display?) {
        Log.d(TAG, "Display Message: $displayMsg")
        onEvent("displayMessage", mapOf("message" to (displayMsg?.name ?: "")))
    }

    override fun onDoTradeResult(result: QPOSService.DoTradeResult?, decodeData: Hashtable<String, String>?) {
        Log.d(TAG, "Trade result: $result")
        val dataMap = mutableMapOf<String, Any?>("result" to (result?.name ?: ""))
        decodeData?.let { dataMap["data"] = HashMap(it) }
        onEvent("doTradeResult", dataMap)
        
        if (result == QPOSService.DoTradeResult.ICC) {
            Log.d(TAG, "ICC Card detected, starting EMV App")
            QPosManager.getService()?.doEmvApp(QPOSService.EmvOption.START)
        }
    }

    override fun onRequestTime() {
        Log.d(TAG, "SDK requested terminal time")
        val time = java.text.SimpleDateFormat("yyyyMMddHHmmss", java.util.Locale.getDefault()).format(java.util.Date())
        QPosManager.getService()?.sendTime(time)
        onEvent("requestTime", null)
    }

    override fun onRequestOnlineProcess(tlv: String?) {
        Log.d(TAG, "SDK requested Online Process with TLV: $tlv")
        onEvent("onlineProcess", mapOf("tlv" to (tlv ?: "")))
    }

    override fun onRequestBatchData(tlv: String?) {
        Log.d(TAG, "SDK reported Batch Data: $tlv")
        onEvent("batchData", mapOf("tlv" to (tlv ?: "")))
    }

    override fun onRequestWaitingUser() {
        Log.d(TAG, "SDK is waiting for user card tap/insert")
        onEvent("waitingUser", null)
    }

    override fun onRequestSetPin() {
        Log.d(TAG, "SDK requested PIN input (In-App)")
        onEvent("requestPin", null)
    }

    override fun onRequestTransactionResult(transactionResult: QPOSService.TransactionResult?) {
        Log.d(TAG, "Transaction result: $transactionResult")
        onEvent("transactionResult", mapOf("status" to (transactionResult?.name ?: "")))
    }

    override fun onQposIdResult(posIdTable: Hashtable<String, String>?) {
        Log.d(TAG, "POS ID Result: $posIdTable")
        onEvent("posIdResult", mapOf("data" to HashMap(posIdTable ?: mapOf<String, String>())))
    }

    override fun onQposInfoResult(posInfoTable: Hashtable<String, String>?) {
        Log.d(TAG, "POS Info Result: $posInfoTable")
        onEvent("posInfoResult", mapOf("data" to HashMap(posInfoTable ?: mapOf<String, String>())))
    }

    override fun onError(errorState: QPOSService.Error?) {
        Log.e(TAG, "SDK Error: $errorState")
        onEvent("error", mapOf("error" to (errorState?.name ?: "")))
    }
}

