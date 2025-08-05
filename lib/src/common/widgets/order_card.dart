 
import 'package:flutter/material.dart';
 
import 'package:webseowizz/src/models/order.dart' show Order;

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onStart;
  final VoidCallback? onCancel;
  
  const OrderCard({
    super.key,
    required this.order,
    this.onStart,
    this.onCancel,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        title: Text(order.customerName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.address),
            Text('Status: ${order.status}'),
          ],
        ),
        trailing: order.status == 'Pending' ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.play_arrow, color: Colors.green),
              onPressed: onStart,
            ),
            IconButton(
              icon: const Icon(Icons.cancel, color: Colors.red),
              onPressed: onCancel,
            ),
          ],
        ) : null,
      ),
    );
  }
}