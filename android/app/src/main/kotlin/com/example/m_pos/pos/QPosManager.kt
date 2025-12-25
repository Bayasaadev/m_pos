package com.example.m_pos.pos

import android.content.Context
import com.dspread.xpos.QPOSService
import android.util.Log

/**
 * Singleton manager for the Dspread QPOS SDK.
 * Handles initialization and connection mode switching.
 */
object QPosManager {
    private const val TAG = "QPosManager"
    private var pos: QPOSService? = null
    
    // We'll keep a reference to the listener to avoid garbage collection
    private var currentListener: QPosListener? = null

    /**
     * Initializes the SDK in a specific communication mode (e.g., Bluetooth).
     */
    fun init(context: Context, mode: QPOSService.CommunicationMode, listener: QPosListener) {
        Log.d(TAG, "Initializing QPOS SDK in mode: $mode")
        
        pos = QPOSService.getInstance(context, mode)
        pos?.apply {
            setContext(context)
            initListener(listener)
            currentListener = listener
        }
    }

    fun getService(): QPOSService? = pos

    fun isConnected(): Boolean {
        return pos?.isQposPresent ?: false
    }

    /**
     * Starts scanning for Dspread devices.
     */
    fun scan(context: Context, timeout: Int) {
        Log.d(TAG, "Starting QPOS scan for $timeout seconds")
        pos?.scanQPos2Mode(context, timeout.toLong())
    }

    /**
     * Stops the ongoing scan.
     */
    fun stopScan() {
        Log.d(TAG, "Stopping QPOS scan")
        pos?.stopScanQPos2Mode()
    }

    /**
     * Disconnects the Bluetooth device.
     */
    fun disconnect() {
        Log.d(TAG, "Disconnecting Bluetooth")
        pos?.disconnectBT()
    }

    /**
     * Fetches the POS ID (Serial Number).
     */
    fun getPosId() {
        Log.d(TAG, "Fetching POS ID")
        pos?.getQposId()
    }

    /**
     * Fetches the Device Info (Battery, Hardware version, etc).
     */
    fun getPosInfo() {
        Log.d(TAG, "Fetching POS Info")
        pos?.getQposInfo()
    }

    /**
     * Standard trade start for chip/contactless cards.
     * Mode set to include both ICC and NFC as requested for CR100.
     */
    fun startTrade(amount: String, timeout: Int) {
        Log.d(TAG, "Starting trade for amount: $amount with timeout: $timeout")
        pos?.apply {
            setCardTradeMode(QPOSService.CardTradeMode.TAP_INSERT_CARD_NOTUP)
            // Currency code 496 for Mongolian Tugrik (if supported) or 156 for CNY (demo default)
            setAmount(amount, "", "496", QPOSService.TransactionType.SALE)
            doTrade(timeout)
        }
    }

    fun stopTrade() {
        Log.d(TAG, "Stopping ongoing trade")
        pos?.cancelTrade()
    }
}

