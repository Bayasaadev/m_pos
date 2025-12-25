import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/bluetooth_cubit.dart';
import '../logic/bluetooth_state.dart';

class DeviceInfoView extends StatelessWidget {
  const DeviceInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<BluetoothCubit, BluetoothState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: Colors.green,
            ),
          );
          context.read<BluetoothCubit>().clearMessages();
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
          context.read<BluetoothCubit>().clearMessages();
        }
      },
      child: BlocBuilder<BluetoothCubit, BluetoothState>(
        builder: (context, state) {
          return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  title: 'Төхөөрөмжийн мэдээлэл',
                  items: [
                    _DeviceInfoItem(
                      label: 'Сериал дугаар', 
                      value: state.serialNumber ?? 'Хоосон'
                    ),
                    _DeviceInfoItem(
                      label: 'Төрөл', 
                      value: state.hardwareVersion ?? 'Хоосон'
                    ),
                    _DeviceInfoItem(
                      label: 'Цэнэг', 
                      value: state.batteryPercentage != null ? '${state.batteryPercentage}%' : 'Хоосон'
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: state.status == BluetoothStatus.connected 
                      ? () => context.read<BluetoothCubit>().fetchPosInfo()
                      : null,
                  child: const Text('Төхөөрөмжийн мэдээлэл шалгах'),
                ),
                const SizedBox(height: 32),
                _buildSection(
                  title: 'Мерчантийн мэдээлэл',
                  items: [
                    _DeviceInfoItem(
                      label: 'Терминал ID', 
                      value: state.terminalId ?? 'Хоосон'
                    ),
                    _DeviceInfoItem(
                      label: 'Мерчант ID', 
                      value: state.merchantId?.isEmpty == true ? 'Хоосон' : (state.merchantId ?? 'Хоосон')
                    ),
                    _DeviceInfoItem(
                      label: 'Мерчант нэр', 
                      value: state.merchantName ?? 'Хоосон'
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.read<BluetoothCubit>().fetchMerchantInfo(),
                  child: const Text('Мерчантын мэдээлэл татах'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    ),
   );
  }

  Widget _buildSection({required String title, required List<_DeviceInfoItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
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
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.label,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontFamily: AppTheme.textFont,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          item.value,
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
                  if (!isLast)
                    const Divider(
                      height: 1,
                      color: Colors.black26,
                      indent: 20,
                      endIndent: 20,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DeviceInfoItem {
  final String label;
  final String value;

  _DeviceInfoItem({required this.label, required this.value});
}

