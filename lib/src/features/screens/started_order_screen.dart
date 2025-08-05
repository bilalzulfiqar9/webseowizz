// screens/started_order_screen.dart
import 'package:flutter/material.dart';
  
import 'package:webseowizz/src/models/order.dart' show Order;

class StartedOrderScreen extends StatelessWidget {
  final Order order;
  
  const StartedOrderScreen({super.key, required this.order});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order #${order.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${order.status}', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            Text('Customer: ${order.customerName}'),
            const SizedBox(height: 8),
            Text('Address: ${order.address}'),
            const SizedBox(height: 8),
            Text('Started: ${order.createdAt.toString()}'),
          ],
        ),
      ),
    );
  }
}