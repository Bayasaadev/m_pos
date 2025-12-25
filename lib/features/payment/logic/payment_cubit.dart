import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/pos_sdk_service.dart';
import 'payment_state.dart';
import 'dart:developer' as developer;

class PaymentCubit extends Cubit<PaymentState> {
  final PosSdkService _posService = PosSdkService();
  StreamSubscription? _eventSubscription;
  Timer? _countdownTimer;

  PaymentCubit() : super(const PaymentState()) {
    _initEventListener();
  }

  void _initEventListener() {
    _eventSubscription = _posService.events.listen((event) {
      final type = event['type'];
      final rawData = event['data'];
      final Map<String, dynamic>? data = rawData != null 
          ? Map<String, dynamic>.from(rawData as Map) 
          : null;

      developer.log('Payment SDK Event: $type, Data: $data', name: 'POS_SDK');

      switch (type) {
        case 'waitingUser':
          emit(state.copyWith(status: PaymentStatus.waiting));
          break;

        case 'displayMessage':
          if (data != null) {
            final msg = data['message'];
            developer.log('Terminal Display: $msg', name: 'POS_SDK');
          }
          break;
        
        case 'doTradeResult':
          if (data != null) {
            final result = data['result']; // ICC, NFC_ONLINE, etc
            final cardData = data['data'];
            _stopTimer();
            developer.log('Card Data Received: $cardData', name: 'POS_SDK');
            emit(state.copyWith(
              status: PaymentStatus.reading,
              method: result.toString(),
            ));
          }
          break;

        case 'onlineProcess':
          if (data != null) {
            final tlv = data['tlv'];
            developer.log('TLV Data Received: $tlv', name: 'POS_SDK');
            emit(state.copyWith(
              status: PaymentStatus.processing,
              tlvData: tlv.toString(),
            ));
          }
          break;

        case 'transactionResult':
          if (data != null) {
            final status = data['status'];
            // Don't overwrite if we already set a specific terminal state (cancelled/timeout)
            if (state.status == PaymentStatus.cancelled || state.status == PaymentStatus.timeout) {
              return;
            }

            if (status == 'APPROVED') {
              emit(state.copyWith(status: PaymentStatus.success));
            } else {
              emit(state.copyWith(
                status: PaymentStatus.failed,
                subTitle: status.toString(),
              ));
            }
          }
          break;

        case 'error':
          emit(state.copyWith(
            status: PaymentStatus.failed,
            errorMessage: 'Алдаа: ${data?['error']}',
          ));
          break;
      }
    });
  }

  void startPayment(String amount, int timeoutSeconds) {
    emit(PaymentState(status: PaymentStatus.waiting, amount: amount));
    
    // Start SDK trade
    _posService.startTrade(amount, timeout: timeoutSeconds);

    // Start UI countdown timer
    _countdownTimer?.cancel();
    _countdownTimer = Timer(Duration(seconds: timeoutSeconds), () {
      if (state.status == PaymentStatus.waiting) {
        cancelPayment(reason: 'Хугацаа дууссан', isTimeout: true);
      }
    });
  }

  void cancelPayment({String reason = 'Цуцалсан', bool isTimeout = false}) {
    _stopTimer();
    _posService.stopTrade();
    emit(state.copyWith(
      status: isTimeout ? PaymentStatus.timeout : PaymentStatus.cancelled,
      subTitle: reason,
    ));
  }

  void reset() {
    _stopTimer();
    emit(const PaymentState());
  }

  void _stopTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    _stopTimer();
    return super.close();
  }
}

