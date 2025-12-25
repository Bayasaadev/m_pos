import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/bluetooth_cubit.dart';
import '../logic/bluetooth_state.dart';
import '../device_scan_screen.dart';

enum ConnectionType { bluetooth, usb }

class ConnectionView extends StatefulWidget {
  const ConnectionView({super.key});

  @override
  State<ConnectionView> createState() => _ConnectionViewState();
}

class _ConnectionViewState extends State<ConnectionView> {
  ConnectionType _selectedType = ConnectionType.bluetooth;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BluetoothCubit, BluetoothState>(
      builder: (context, state) {
        final isConnected = state.status == BluetoothStatus.connected;

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Холболтын төрөл',
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: AppTheme.textFont,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkGray,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    RadioListTile<ConnectionType>(
                      title: const Text(
                        'BLUETOOTH',
                        style: TextStyle(fontFamily: AppTheme.textFont),
                      ),
                      value: ConnectionType.bluetooth,
                      groupValue: _selectedType,
                      activeColor: AppTheme.primaryGreen,
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedType = value);
                      },
                    ),
                    const Divider(height: 1, color: Colors.black26),
                    RadioListTile<ConnectionType>(
                      title: const Text(
                        'USB',
                        style: TextStyle(fontFamily: AppTheme.textFont),
                      ),
                      value: ConnectionType.usb,
                      groupValue: _selectedType,
                      activeColor: AppTheme.primaryGreen,
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedType = value);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  context.read<BluetoothCubit>().startScan();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DeviceScanScreen()),
                  );
                },
                child: const Text('Төхөөрөмж хайх'),
              ),
              const SizedBox(height: 32),
              const Text(
                'Холболтын төлөв',
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: AppTheme.textFont,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkGray,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isConnected ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isConnected ? 'Амжилттай холбогдсон' : 'Холболт алга',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontFamily: AppTheme.textFont,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (isConnected) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => context.read<BluetoothCubit>().disconnect(),
                  child: const Text(
                    'Холболт салгах',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

