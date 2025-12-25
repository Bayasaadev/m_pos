import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../config/payment_config.dart';
import '../logic/payment_cubit.dart';
import '../logic/payment_state.dart';

class PaymentWaitingView extends StatefulWidget {
  final String amount;
  final VoidCallback onCancel;

  const PaymentWaitingView({
    super.key,
    required this.amount,
    required this.onCancel,
  });

  @override
  State<PaymentWaitingView> createState() => _PaymentWaitingViewState();
}

class _PaymentWaitingViewState extends State<PaymentWaitingView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _countdown = PaymentConfig.paymentTimeoutSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.8, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaymentCubit, PaymentState>(
      builder: (context, state) {
        if (state.status == PaymentStatus.failed || 
            state.status == PaymentStatus.cancelled || 
            state.status == PaymentStatus.timeout) {
          return _buildFailedScreen(state);
        }

        return Scaffold(
          backgroundColor: AppTheme.black,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '$_countdown',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontFamily: AppTheme.textFont,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: TextButton(
                          onPressed: widget.onCancel,
                          child: const Text(
                            'Цуцлах',
                            style: TextStyle(
                              color: AppTheme.white,
                              fontFamily: AppTheme.textFont,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  _buildInfoContainer(
                    'Дүн',
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: AppTheme.white,
                          fontFamily: AppTheme.textFont,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          const TextSpan(
                            text: '\u20AE ',
                            style: TextStyle(fontFamily: 'sans-serif'),
                          ),
                          TextSpan(text: CurrencyFormatter.formatAmount(widget.amount)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoContainer('Төлөв', _getStatusText(state.status)),
                  const Spacer(),
                  ScaleTransition(
                    scale: _animation,
                    child: Image.asset(
                      'assets/images/nfc_dark.png',
                      height: 200,
                      width: 200,
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Картаа уншуулна уу',
                    style: TextStyle(
                      color: AppTheme.white,
                      fontFamily: AppTheme.textFont,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getStatusText(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.waiting:
        return 'Хүлээж байна';
      case PaymentStatus.reading:
        return 'Уншиж байна';
      case PaymentStatus.processing:
        return 'Боловсруулж байна';
      case PaymentStatus.success:
        return 'Амжилттай';
      default:
        return '...';
    }
  }

  Widget _buildFailedScreen(PaymentState state) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 100,
              ),
              const SizedBox(height: 24),
              const Text(
                'Гүйлгээ амжилтгүй',
                style: TextStyle(
                  color: AppTheme.white,
                  fontFamily: AppTheme.textFont,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.subTitle ?? state.errorMessage ?? '',
                style: const TextStyle(
                  color: Colors.grey,
                  fontFamily: AppTheme.textFont,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => context.read<PaymentCubit>().reset(),
                child: const Text('Буцах'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoContainer(String label, dynamic value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontFamily: AppTheme.textFont,
              fontSize: 16,
            ),
          ),
          value is Widget
              ? value
              : Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontFamily: AppTheme.textFont,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ],
      ),
    );
  }
}

