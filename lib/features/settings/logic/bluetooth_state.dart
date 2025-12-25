import 'package:equatable/equatable.dart';
import '../models/pos_bluetooth_device.dart';

enum BluetoothStatus { initial, scanning, connecting, connected, disconnected, error }

class BluetoothState extends Equatable {
  final BluetoothStatus status;
  final List<PosBluetoothDevice> discoveredDevices;
  final PosBluetoothDevice? connectedDevice;
  final String? errorMessage;
  final String? successMessage;
  
  // Device Info
  final String? serialNumber;
  final String? batteryPercentage;
  final String? hardwareVersion;
  final String? terminalId;
  final String? merchantId;
  final String? merchantName;
  final String? zoneKey;
  final String? pinKey;
  final String? macKey;

  const BluetoothState({
    this.status = BluetoothStatus.initial,
    this.discoveredDevices = const [],
    this.connectedDevice,
    this.errorMessage,
    this.successMessage,
    this.serialNumber,
    this.batteryPercentage,
    this.hardwareVersion,
    this.terminalId,
    this.merchantId,
    this.merchantName,
    this.zoneKey,
    this.pinKey,
    this.macKey,
  });

  BluetoothState copyWith({
    BluetoothStatus? status,
    List<PosBluetoothDevice>? discoveredDevices,
    PosBluetoothDevice? connectedDevice,
    String? errorMessage,
    String? successMessage,
    String? serialNumber,
    String? batteryPercentage,
    String? hardwareVersion,
    String? terminalId,
    String? merchantId,
    String? merchantName,
    String? zoneKey,
    String? pinKey,
    String? macKey,
  }) {
    return BluetoothState(
      status: status ?? this.status,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      connectedDevice: connectedDevice ?? this.connectedDevice,
      errorMessage: errorMessage,
      successMessage: successMessage,
      serialNumber: serialNumber ?? this.serialNumber,
      batteryPercentage: batteryPercentage ?? this.batteryPercentage,
      hardwareVersion: hardwareVersion ?? this.hardwareVersion,
      terminalId: terminalId ?? this.terminalId,
      merchantId: merchantId ?? this.merchantId,
      merchantName: merchantName ?? this.merchantName,
      zoneKey: zoneKey ?? this.zoneKey,
      pinKey: pinKey ?? this.pinKey,
      macKey: macKey ?? this.macKey,
    );
  }

  @override
  List<Object?> get props => [
        status,
        discoveredDevices,
        connectedDevice,
        errorMessage,
        successMessage,
        serialNumber,
        batteryPercentage,
        hardwareVersion,
        terminalId,
        merchantId,
        merchantName,
        zoneKey,
        pinKey,
        macKey,
      ];
}

