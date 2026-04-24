import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/food_item.dart';
import '../models/cinema_hall.dart';

class SupabaseService {
  SupabaseClient get _client => Supabase.instance.client;

  // --- Cinemas (Tenants) ---
  
  Future<List<CinemaHall>> fetchCinemas() async {
    final response = await _client
        .from('cinemas')
        .select('*, screens(*)');
    
    return (response as List).map((data) => CinemaHall.fromMap(data)).toList();
  }

  // --- Menu (Food Items) ---

  Future<List<FoodItem>> fetchMenu(String cinemaId) async {
    if (cinemaId.isEmpty) return [];
    
    try {
      print('Fetching menu for cinemaId: $cinemaId');
      final response = await _client
          .from('food_items')
          .select('*')
          .or('cinema_id.eq.$cinemaId,cinema_id.is.null');
      
      if (response == null) {
        print('fetchMenu: Response is null');
        return [];
      }
      
      final List data = response as List;
      print('fetchMenu SUCCESS: Found ${data.length} items for cinema $cinemaId');
      if (data.isNotEmpty) {
        print('First item sample: ${data.first}');
      }
      
      return data.map((item) => FoodItem.fromMap(item)).toList();
    } catch (e) {
      print('SupabaseService.fetchMenu error: $e');
      return [];
    }
  }

  // --- Orders ---

  Future<void> placeOrder({
    required String cinemaId,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required String location,
    required String customerPhone,
    String? customerId,
  }) async {
    await _client.from('orders').insert({
      'cinema_id': cinemaId,
      'items': items,
      'total_amount': totalAmount,
      'location': location,
      'customer_phone': customerPhone,
      'customer_id': customerId,
      'status': 'PENDING',
    });
  }

  Future<List<Map<String, dynamic>>> fetchOrders(String cinemaId) async {
    final response = await _client
        .from('orders')
        .select('*')
        .eq('cinema_id', cinemaId)
        .order('timestamp', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }

  // --- Real-time Subscription ---
  
  RealtimeChannel subscribeToOrders(String cinemaId, void Function(Map<String, dynamic>) onNewOrder) {
    return _client
        .channel('public:orders')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'orders',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'cinema_id',
            value: cinemaId,
          ),
          callback: (payload) {
            onNewOrder(payload.newRecord);
          },
        )
        .subscribe();
  }
}

final supabaseService = SupabaseService();
