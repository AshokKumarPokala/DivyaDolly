import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];
  bool _isPlacing = false;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isPlacing => _isPlacing;

  Future<OrderModel> placeOrder({
    required String serviceName,
    required String serviceEmoji,
    required String deliveryAddress,
    String? landmark,
    String? notes,
    required PaymentMethod paymentMethod,
    double? total,
  }) async {
    _isPlacing = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1200));

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      orderNumber: OrderModel.generateOrderNumber(),
      serviceName: serviceName,
      serviceEmoji: serviceEmoji,
      deliveryAddress: deliveryAddress,
      landmark: landmark,
      notes: notes,
      status: OrderStatus.ordered,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
      total: total,
    );

    _orders.insert(0, order);
    _isPlacing = false;
    notifyListeners();

    return order;
  }

  void cancelOrder(String orderId) {
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i == -1) return;
    final old = _orders[i];
    _orders[i] = OrderModel(
      id: old.id,
      orderNumber: old.orderNumber,
      serviceName: old.serviceName,
      serviceEmoji: old.serviceEmoji,
      deliveryAddress: old.deliveryAddress,
      landmark: old.landmark,
      notes: old.notes,
      status: OrderStatus.cancelled,
      paymentMethod: old.paymentMethod,
      createdAt: old.createdAt,
      total: old.total,
    );
    notifyListeners();
  }
}
