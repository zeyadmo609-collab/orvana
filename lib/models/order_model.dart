import 'cart_item_model.dart';

class OrderModel {
  final String id;
  final List<CartItemModel> items;
  final double subtotal;
  final double shippingFee;
  final double total;
  final String city;
  final String address;
  final String paymentMethod;
  final String status; // 'قيد التجهيز', 'تم الشحن', 'تم التوصيل'
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.city,
    required this.address,
    required this.paymentMethod,
    this.status = 'قيد التجهيز',
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id: json['id'] as String,
    items: (json['items'] as List)
        .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
        .toList(),
    subtotal: (json['subtotal'] as num).toDouble(),
    shippingFee: (json['shippingFee'] as num).toDouble(),
    total: (json['total'] as num).toDouble(),
    city: json['city'] as String,
    address: json['address'] as String,
    paymentMethod: json['paymentMethod'] as String,
    status: (json['status'] as String?) ?? 'قيد التجهيز',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((e) => e.toJson()).toList(),
    'subtotal': subtotal,
    'shippingFee': shippingFee,
    'total': total,
    'city': city,
    'address': address,
    'paymentMethod': paymentMethod,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
  };
}