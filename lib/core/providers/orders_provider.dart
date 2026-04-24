import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';
import 'seat_selection_provider.dart';
import 'supabase_provider.dart';

class OrdersNotifier extends StateNotifier<List<OrderModel>> {
  final Ref _ref;
  late final RealtimeChannel _ordersChannel;

  OrdersNotifier(this._ref) : super([]) {
    _initializeRealtimeSubscription();
    // Initial load happens if a cinema is already selected
    final hallId = _ref.read(seatSelectionProvider).hallId;
    if (hallId != null) {
      loadOrders(hallId);
    }
  }

  void _initializeRealtimeSubscription() {
    _ordersChannel = Supabase.instance.client.channel('public:orders');

    _ordersChannel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'orders',
      callback: (payload) {
        print('Realtime change received: ${payload.eventType}');
        // Reload orders when any change occurs in the 'orders' table
        loadOrders();
      },
    ).subscribe();
  }

  @override
  void dispose() {
    _ordersChannel.unsubscribe();
    super.dispose();
  }

  Future<void> loadOrders([String? cinemaId]) async {
    final targetId = cinemaId ?? _ref.read(seatSelectionProvider).hallId;
    if (targetId == null) return;
    
    try {
      final supabase = _ref.read(supabaseServiceProvider);
      final rawOrders = await supabase.fetchOrders(targetId);
      state = rawOrders.map((data) => OrderModel.fromMap(data)).toList();
    } catch (e) {
      print('Error loading orders for $targetId: $e');
    }
  }

  Future<void> placeOrder(
    List<OrderItem> items,
    double total,
    String location, {
    required PaymentMethod paymentMethod,
    required String customerPhone,
  }) async {
    final selection = _ref.read(seatSelectionProvider);
    final cinemaId = selection.hallId;
    
    if (cinemaId == null) return;

    final newOrder = OrderModel(
      id: 'CE-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: items,
      totalAmount: total,
      status: OrderStatus.PENDING,
      timestamp: DateTime.now(),
      location: location,
      paymentStatus: PaymentStatus.SUCCESS,
      paymentMethod: paymentMethod,
      customerPhone: customerPhone,
    );

    // Optimistic UI update
    state = [newOrder, ...state];

    try {
      final supabase = _ref.read(supabaseServiceProvider);
      await supabase.placeOrder(
        cinemaId: cinemaId,
        items: items.map((i) => i.toMap()).toList(),
        totalAmount: total,
        location: location,
        customerPhone: customerPhone,
      );
    } catch (e) {
      print('Error placing order: $e');
      // In a real app, you might want to rollback the state or show an error
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    state = [
      for (final order in state)
        if (order.id == orderId) order.copyWith(status: status) else order,
    ];
    // In SaaS, we would update the DB here with cinema_id
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<OrderModel>>((ref) {
  return OrdersNotifier(ref);
});

