import 'package:equatable/equatable.dart';

class PosBluetoothDevice extends Equatable {
  final String name;
  final String address;

  const PosBluetoothDevice({
    required this.name,
    required this.address,
  });

  @override
  List<Object?> get props => [name, address];
}

