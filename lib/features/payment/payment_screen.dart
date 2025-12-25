import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/config/payment_config.dart';
import '../settings/logic/bluetooth_cubit.dart';
import '../settings/logic/bluetooth_state.dart';
import 'logic/payment_cubit.dart';
import 'logic/payment_state.dart';
import 'widgets/amount_display.dart';
import 'widgets/payment_keypad.dart';
import 'widgets/payment_waiting_view.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Дотоод'),
              Tab(text: 'Бусад'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            InternalPaymentView(),
            Center(child: Text('Бусад (Others)')),
          ],
        ),
      ),
    );
  }
}

class InternalPaymentView extends StatefulWidget {
  const InternalPaymentView({super.key});

  @override
  State<InternalPaymentView> createState() => _InternalPaymentViewState();
}

class _InternalPaymentViewState extends State<InternalPaymentView> {
  String _amount = '';

  void _onKeyTap(String key) {
    setState(() {
      if (key == '.' && _amount.contains('.')) return;
      
      if (_amount.contains('.')) {
        final decimals = _amount.split('.')[1];
        if (decimals.length >= 2) return;
      }
      
      String nextAmount = _amount + key;
      double? value = double.tryParse(nextAmount == '.' ? '0.' : nextAmount);
      
      if (value != null && value > PaymentConfig.maxAmount) return;
      
      _amount = nextAmount;
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amount.isNotEmpty) {
        _amount = _amount.substring(0, _amount.length - 1);
      }
    });
  }

  void _handlePayment() {
    final bluetoothState = context.read<BluetoothCubit>().state;
    
    if (bluetoothState.status != BluetoothStatus.connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Төхөөрөмж холбогдоогүй байна'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<PaymentCubit>().startPayment(
      _amount, 
      PaymentConfig.paymentTimeoutSeconds,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaymentCubit, PaymentState>(
      builder: (context, paymentState) {
        if (paymentState.status != PaymentStatus.initial) {
          return PaymentWaitingView(
            amount: _amount,
            onCancel: () => context.read<PaymentCubit>().cancelPayment(),
          );
        }

        final double currentAmount = double.tryParse(_amount) ?? 0;
        final bool isButtonActive = currentAmount >= PaymentConfig.minAmount;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            children: [
              AmountDisplay(amount: _amount),
              const Spacer(),
              PaymentKeypad(
                onKeyTap: _onKeyTap,
                onBackspace: _onBackspace,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isButtonActive ? _handlePayment : null,
                child: const Text('Төлөх'),
              ),
            ],
          ),
        );
      },
    );
  }
}
