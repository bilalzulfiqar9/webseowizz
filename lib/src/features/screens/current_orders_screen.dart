// screens/current_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webseowizz/src/common/widgets/order_card.dart' show OrderCard;
import 'package:webseowizz/src/providers/orders_provider.dart' show OrdersProvider;
import 'started_order_screen.dart';

class CurrentOrdersScreen extends StatefulWidget {
  const CurrentOrdersScreen({super.key});

  @override
  State<CurrentOrdersScreen> createState() => _CurrentOrdersScreenState();
}

class _CurrentOrdersScreenState extends State<CurrentOrdersScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrdersProvider>(context, listen: false).initialize();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Provider.of<OrdersProvider>(context, listen: false).fetchCurrentOrders();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProvider>(context);
    final startedOrder = ordersProvider.startedOrder;

    return Scaffold(
      appBar: AppBar(title: const Text('Current Orders')),
      body: _buildBody(ordersProvider),
      floatingActionButton: startedOrder != null
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StartedOrderScreen(order: startedOrder),
                ),
              ),
              child: const Icon(Icons.delivery_dining),
            )
          : null,
    );
  }

  Widget _buildBody(OrdersProvider provider) {
    if (provider.isLoading && provider.currentOrders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(child: Text('Error: ${provider.error}'));
    }

    if (provider.currentOrders.isEmpty) {
      return const Center(child: Text('No orders available'));
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchCurrentOrders(),
      child: ListView.builder(
        itemCount: provider.currentOrders.length,
        itemBuilder: (context, index) => OrderCard(
          order: provider.currentOrders[index],
          onStart: () => _startOrder(provider, provider.currentOrders[index].id),
          onCancel: () => _cancelOrder(provider, provider.currentOrders[index].id, context),
        ),
      ),
    );
  }

  Future<void> _startOrder(OrdersProvider provider, String orderId) async {
    await provider.startOrder(orderId);
    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start order: ${provider.error}')),
      );
    }
  }

  Future<void> _cancelOrder(
      OrdersProvider provider, String orderId, BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => CancelOrderDialog(orderId: orderId),
    );
    
    if (reason != null) {
      await provider.cancelOrder(orderId, reason);
      if (provider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to cancel order: ${provider.error}')),
        );
      }
    }
  }
}

class CancelOrderDialog extends StatefulWidget {
  final String orderId;
  
  const CancelOrderDialog({super.key, required this.orderId});
  
  @override
  State<CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<CancelOrderDialog> {
  final _controller = TextEditingController();
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Cancel Order #${widget.orderId}'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Reason for cancellation',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}