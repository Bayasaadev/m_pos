import 'dart:async';
import 'package:flutter/services.dart';

/**
 * Service to bridge the Flutter app with the Dspread CR100 SDK.
 * It uses MethodChannels for sending commands and EventChannels for receiving real-time events.
 */
class PosSdkService {
  static final PosSdkService _instance = PosSdkService._internal();
  factory PosSdkService() => _instance;
  PosSdkService._internal();

  static const MethodChannel _methodChannel = MethodChannel('pos_sdk');
  static const EventChannel _eventChannel = EventChannel('pos_events');

  final StreamController<Map<String, dynamic>> _eventController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get events => _eventController.stream;

  /**
   * Initializes the SDK and sets up the event listener.
   */
  Future<void> init() async {
    try {
      await _methodChannel.invokeMethod('init');
      
      _eventChannel.receiveBroadcastStream().listen((event) {
        if (event is Map) {
          _eventController.add(Map<String, dynamic>.from(event));
        }
      });
      
      print('POS SDK Service Initialized');
    } on PlatformException catch (e) {
      print('Failed to initialize POS SDK: ${e.message}');
    }
  }

  Future<void> connect(String address) async {
    try {
      await _methodChannel.invokeMethod('connect', {'address': address});
    } on PlatformException catch (e) {
      print('Failed to connect: ${e.message}');
    }
  }

  Future<void> disconnect() async {
    try {
      await _methodChannel.invokeMethod('disconnect');
    } on PlatformException catch (e) {
      print('Failed to disconnect: ${e.message}');
    }
  }

  Future<void> scan({int timeout = 30}) async {
    try {
      await _methodChannel.invokeMethod('scan', {'timeout': timeout});
    } on PlatformException catch (e) {
      print('Failed to start scan: ${e.message}');
    }
  }

  Future<void> stopScan() async {
    try {
      await _methodChannel.invokeMethod('stopScan');
    } on PlatformException catch (e) {
      print('Failed to stop scan: ${e.message}');
    }
  }

  Future<void> startTrade(String amount, {int timeout = 60}) async {
    try {
      await _methodChannel.invokeMethod('startTrade', {
        'amount': amount,
        'timeout': timeout,
      });
    } on PlatformException catch (e) {
      print('Failed to start trade: ${e.message}');
    }
  }

  Future<void> stopTrade() async {
    try {
      await _methodChannel.invokeMethod('stopTrade');
    } on PlatformException catch (e) {
      print('Failed to stop trade: ${e.message}');
    }
  }

  Future<void> getPosId() async {
    try {
      await _methodChannel.invokeMethod('getPosId');
    } on PlatformException catch (e) {
      print('Failed to get POS ID: ${e.message}');
    }
  }

  Future<void> getPosInfo() async {
    try {
      await _methodChannel.invokeMethod('getPosInfo');
    } on PlatformException catch (e) {
      print('Failed to get POS Info: ${e.message}');
    }
  }
}

