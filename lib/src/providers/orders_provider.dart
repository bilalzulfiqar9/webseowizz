import 'package:flutter/material.dart';
import 'package:webseowizz/src/features/services.dart';
import '../models/order.dart';

class OrdersProvider with ChangeNotifier {
  // State variables
  List<Order> _currentOrders = [];
  final List<Order> _cancelledOrders = [];
  Order? _startedOrder;
  int _cancelledPage = 1;
  final int _cancelledLimit = 10;
  bool _hasMoreCancelled = true;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  // Getters
  List<Order> get currentOrders => List.unmodifiable(_currentOrders);
  List<Order> get cancelledOrders => List.unmodifiable(_cancelledOrders);
  Order? get startedOrder => _startedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMoreCancelled => _hasMoreCancelled;
  bool get isInitialized => _isInitialized;

  // Initialize the provider
  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;

    _isLoading = true;
    _notifySafely();

    try {
      await ApiService.login();
      await fetchCurrentOrders(silent: true);
      _isInitialized = true;
    } catch (e) {
      _error = _parseError(e);
      rethrow;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  // Fetch current orders
  Future<void> fetchCurrentOrders({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    if (!silent) _notifySafely();

    try {
      final data = await ApiService.getCurrentOrders();
      _currentOrders = data.map((json) => Order.fromJson(json)).toList();

      _startedOrder = _currentOrders.cast<Order?>().firstWhere(
            (order) => order?.status == 'Order Started',
            orElse: () => null,
          );

      _error = null;
    } catch (e) {
      _error = _parseError(e);
    } finally {
      _isLoading = false;
      if (!silent) _notifySafely();
    }
  }

  // Fetch cancelled orders with pagination
  Future<void> fetchCancelledOrders() async {
    if (!_hasMoreCancelled || _isLoading) return;

    _isLoading = true;
    _notifySafely();

    try {
      final data = await ApiService.getCancelledOrders(_cancelledPage, _cancelledLimit);
      final newOrders = data.map((json) => Order.fromJson(json)).toList();

      _cancelledOrders.addAll(newOrders);
      _hasMoreCancelled = newOrders.length == _cancelledLimit;
      _cancelledPage++;
      _error = null;
    } catch (e) {
      _error = _parseError(e);
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  // Start an order
  Future<void> startOrder(String orderId) async {
    try {
      _isLoading = true;
      _notifySafely();

      await ApiService.updateOrderStatus(
        orderId: orderId,
        status: 'Order Started',
        location: 'Dummy location',
        duration: 'Dummy duration',
      );
      await fetchCurrentOrders(silent: true);
    } catch (e) {
      _error = _parseError(e);
      rethrow;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  // Cancel an order
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      _isLoading = true;
      _notifySafely();

      await ApiService.updateOrderStatus(
        orderId: orderId,
        status: 'Cancelled',
        cancelReason: reason,
      );
      await fetchCurrentOrders(silent: true);
    } catch (e) {
      _error = _parseError(e);
      rethrow;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  // Reset pagination for cancelled orders
  void resetCancelledOrders() {
    _cancelledOrders.clear();
    _cancelledPage = 1;
    _hasMoreCancelled = true;
    _notifySafely();
  }

  // Clear error state
  void clearError() {
    _error = null;
    _notifySafely();
  }

  // Safe notification method
  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Helper method to parse errors
  String _parseError(dynamic e) {
    if (e is String) return e;
    if (e is Exception) return e.toString();
    return 'An unexpected error occurred';
  }

  // Dispose pattern
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}