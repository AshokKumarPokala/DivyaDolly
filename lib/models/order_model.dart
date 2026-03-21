import 'dart:math';

enum OrderStatus { ordered, processing, outForDelivery, delivered, cancelled }

enum PaymentMethod { cashOnDelivery, phonePe }

class OrderModel {
  final String id;
  final String orderNumber; // SKM######
  final String serviceName;
  final String serviceEmoji;
  final String deliveryAddress;
  final String? landmark;
  final String? notes;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final double? total;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.serviceName,
    required this.serviceEmoji,
    required this.deliveryAddress,
    this.landmark,
    this.notes,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    this.total,
  });

  static String generateOrderNumber() {
    final rand = Random();
    final num = rand.nextInt(900000) + 100000;
    return 'SKM$num';
  }

  String get statusLabel {
    switch (status) {
      case OrderStatus.ordered:
        return 'ORDERED';
      case OrderStatus.processing:
        return 'PROCESSING';
      case OrderStatus.outForDelivery:
        return 'OUT FOR DELIVERY';
      case OrderStatus.delivered:
        return 'DELIVERED';
      case OrderStatus.cancelled:
        return 'CANCELLED';
    }
  }

  String get paymentLabel {
    switch (paymentMethod) {
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
      case PaymentMethod.phonePe:
        return 'PhonePe';
    }
  }
}
