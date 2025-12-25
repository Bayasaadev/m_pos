import 'package:equatable/equatable.dart';

enum PaymentStatus { initial, waiting, reading, processing, success, failed, cancelled, timeout }

class PaymentState extends Equatable {
  final PaymentStatus status;
  final String? amount;
  final String? errorMessage;
  final String? subTitle;
  final String? tlvData;
  final String? method; // NFC or ICC

  const PaymentState({
    this.status = PaymentStatus.initial,
    this.amount,
    this.errorMessage,
    this.subTitle,
    this.tlvData,
    this.method,
  });

  PaymentState copyWith({
    PaymentStatus? status,
    String? amount,
    String? errorMessage,
    String? subTitle,
    String? tlvData,
    String? method,
  }) {
    return PaymentState(
      status: status ?? this.status,
      amount: amount ?? this.amount,
      errorMessage: errorMessage ?? this.errorMessage,
      subTitle: subTitle ?? this.subTitle,
      tlvData: tlvData ?? this.tlvData,
      method: method ?? this.method,
    );
  }

  @override
  List<Object?> get props => [status, amount, errorMessage, subTitle, tlvData, method];
}

