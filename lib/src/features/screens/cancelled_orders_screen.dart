// screens/cancelled_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
 
import 'package:webseowizz/src/common/widgets/order_card.dart';
import 'package:webseowizz/src/providers/orders_provider.dart' show OrdersProvider;

class CancelledOrdersScreen extends StatelessWidget {
  const CancelledOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProvider>(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Cancelled Orders')),
      body: _buildBody(ordersProvider),
    );
  }

  Widget _buildBody(OrdersProvider provider) {
    if (provider.isLoading && provider.cancelledOrders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(child: Text('Error: ${provider.error}'));
    }

    if (provider.cancelledOrders.isEmpty) {
      return const Center(child: Text('No cancelled orders'));
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: provider.cancelledOrders.length,
            itemBuilder: (context, index) => 
              OrderCard(order: provider.cancelledOrders[index]),
          ),
        ),
        if (provider.hasMoreCancelled)
          TextButton(
            onPressed: () => provider.fetchCancelledOrders(),
            child: const Text('Load More'),
          ),
      ],
    );
  }
}