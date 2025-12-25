import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/pos_sdk_service.dart';
import '../../../core/services/backend_service.dart';
import '../models/pos_bluetooth_device.dart';
import 'bluetooth_state.dart';

class BluetoothCubit extends Cubit<BluetoothState> {
  final PosSdkService _posService = PosSdkService();
  final BackendService _backendService = BackendService();
  StreamSubscription? _eventSubscription;

  BluetoothCubit() : super(const BluetoothState()) {
    _initEventListener();
    _loadStoredConfig();
  }

  Future<void> _loadStoredConfig() async {
    final prefs = await SharedPreferences.getInstance();
    emit(state.copyWith(
      serialNumber: prefs.getString('posId'),
      terminalId: prefs.getString('terminalId'),
      merchantId: prefs.getString('merchantId'),
      merchantName: prefs.getString('merchantName'),
      zoneKey: prefs.getString('zoneKey'),
      pinKey: prefs.getString('pinKey'),
      macKey: prefs.getString('macKey'),
    ));
  }

  void _initEventListener() {
    _eventSubscription = _posService.events.listen((event) {
      final type = event['type'];
      final rawData = event['data'];
      final Map<String, dynamic>? data = rawData != null 
          ? Map<String, dynamic>.from(rawData as Map) 
          : null;

      switch (type) {
        case 'deviceFound':
          if (data != null) {
            final device = PosBluetoothDevice(
              name: data['name'] ?? 'Unknown',
              address: data['address'] ?? '',
            );
            if (!state.discoveredDevices.contains(device)) {
              emit(state.copyWith(
                discoveredDevices: [...state.discoveredDevices, device],
              ));
            }
          }
          break;

        case 'connected':
          emit(state.copyWith(
            status: BluetoothStatus.connected,
            successMessage: 'Төхөөрөмж амжилттай холбогдлоо',
          ));
          // Fetch ID immediately after connection
          fetchPosId();
          break;

        case 'disconnected':
          emit(state.copyWith(
            status: BluetoothStatus.disconnected,
            connectedDevice: null,
            serialNumber: null,
            batteryPercentage: null,
          ));
          break;

        case 'noDeviceDetected':
          emit(state.copyWith(
            status: BluetoothStatus.error,
            errorMessage: 'Төхөөрөмж холбоход алдаа гарлаа',
          ));
          break;

        case 'posIdResult':
          if (data != null && data['data'] != null) {
            final info = Map<String, dynamic>.from(data['data'] as Map);
            final posId = info['posId']?.toString();
            if (posId != null) {
              SharedPreferences.getInstance().then((prefs) => prefs.setString('posId', posId));
              emit(state.copyWith(serialNumber: posId));
            }
          }
          break;

        case 'posInfoResult':
          if (data != null && data['data'] != null) {
            final info = Map<String, dynamic>.from(data['data'] as Map);
            // Using batteryPercentage from SDK which returns "100%"
            final battery = info['batteryPercentage']?.toString();
            emit(state.copyWith(
              batteryPercentage: battery?.replaceAll('%', ''),
              hardwareVersion: info['hardwareVersion']?.toString(),
            ));
          }
          break;

        case 'error':
          emit(state.copyWith(
            status: BluetoothStatus.error,
            errorMessage: 'Алдаа гарлаа: ${data?['error']}',
          ));
          break;
      }
    });
  }

  Future<void> startScan() async {
    // Check Permissions
    final permissions = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    if (permissions.values.every((p) => p.isGranted)) {
      emit(state.copyWith(
        status: BluetoothStatus.scanning,
        discoveredDevices: [],
      ));
      await _posService.scan(timeout: 30);
    } else {
      emit(state.copyWith(
        status: BluetoothStatus.error,
        errorMessage: 'Зөвшөөрөл дутуу байна',
      ));
    }
  }

  Future<void> stopScan() async {
    await _posService.stopScan();
    emit(state.copyWith(status: BluetoothStatus.initial));
  }

  Future<void> connect(PosBluetoothDevice device) async {
    emit(state.copyWith(
      status: BluetoothStatus.connecting,
      connectedDevice: device,
    ));
    await _posService.connect(device.address);
  }

  Future<void> disconnect() async {
    await _posService.disconnect();
  }

  Future<void> fetchPosId() async {
    await _posService.getPosId();
  }

  Future<void> fetchPosInfo() async {
    await _posService.getPosInfo();
  }

  Future<void> fetchMerchantInfo() async {
    if (state.serialNumber == null) {
      emit(state.copyWith(errorMessage: 'Сериал дугаар олдсонгүй'));
      return;
    }

    try {
      final data = await _backendService.fetchTerminalInfo(state.serialNumber!);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('terminalId', data['terminal_id'] ?? '');
      await prefs.setString('merchantId', data['merchant_id'] ?? '');
      await prefs.setString('merchantName', data['merchant_name'] ?? '');
      await prefs.setString('zoneKey', data['zone_key'] ?? '');
      await prefs.setString('pinKey', data['pin_key'] ?? '');
      await prefs.setString('macKey', data['mac_key'] ?? '');

      emit(state.copyWith(
        terminalId: data['terminal_id'],
        merchantId: data['merchant_id'],
        merchantName: data['merchant_name'],
        zoneKey: data['zone_key'],
        pinKey: data['pin_key'],
        macKey: data['mac_key'],
        successMessage: 'Амжилттай',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  void clearMessages() {
    emit(state.copyWith(errorMessage: null, successMessage: null));
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}
