// models/order.dart
class Order {
  final String id;
  final String status;
  final String customerName;
  final String address;
  final String? cancelReason;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.status,
    required this.customerName,
    required this.address,
    this.cancelReason,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'],
      status: json['status'],
      customerName: json['customer']['name'],
      address: json['deliveryAddress'],
      cancelReason: json['cancelReason'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}