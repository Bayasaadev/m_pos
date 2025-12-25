import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import 'logic/bluetooth_cubit.dart';
import 'logic/bluetooth_state.dart';

class DeviceScanScreen extends StatelessWidget {
  const DeviceScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<BluetoothCubit, BluetoothState>(
      listenWhen: (previous, current) => 
          previous.status != current.status || 
          previous.successMessage != current.successMessage ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.successMessage!)),
          );
          Navigator.of(context).pop(); // Back to ConnectionView on success
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Төхөөрөмж хайх'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.read<BluetoothCubit>().stopScan();
              Navigator.of(context).pop();
            },
          ),
        ),
        body: Column(
          children: [
            BlocBuilder<BluetoothCubit, BluetoothState>(
              builder: (context, state) {
                if (state.status == BluetoothStatus.scanning) {
                  return const LinearProgressIndicator(
                    color: AppTheme.primaryGreen,
                    backgroundColor: AppTheme.darkGray,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            Expanded(
              child: BlocBuilder<BluetoothCubit, BluetoothState>(
                builder: (context, state) {
                  if (state.discoveredDevices.isEmpty && state.status != BluetoothStatus.scanning) {
                    return const Center(child: Text('Төхөөрөмж олдсонгүй'));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.discoveredDevices.length,
                    separatorBuilder: (context, index) => const Divider(color: Colors.white10),
                    itemBuilder: (context, index) {
                      final device = state.discoveredDevices[index];
                      final isConnecting = state.status == BluetoothStatus.connecting && 
                                         state.connectedDevice == device;

                      return ListTile(
                        title: Text(device.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(device.address, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        trailing: isConnecting 
                            ? const SizedBox(
                                width: 20, 
                                height: 20, 
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGreen)
                              )
                            : const Icon(Icons.bluetooth, color: AppTheme.primaryGreen),
                        onTap: state.status == BluetoothStatus.connecting 
                            ? null 
                            : () => context.read<BluetoothCubit>().connect(device),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ElevatedButton(
                onPressed: () {
                  context.read<BluetoothCubit>().stopScan();
                  Navigator.of(context).pop();
                },
                child: const Text('Буцах'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

