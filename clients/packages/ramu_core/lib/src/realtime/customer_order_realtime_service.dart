import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/ramu_supabase.dart';

/// Read-only Realtime subscription against `public.order_status_events`
/// scoped to a single customer's `auth_user_id` for live order status updates.
class CustomerOrderRealtimeService {
  RealtimeChannel? _channel;
  final StreamController<void> _updates = StreamController<void>.broadcast();

  Stream<void> get updates => _updates.stream;

  bool get isRealtimeActive => _channel != null && RamuSupabase.isInitialized;

  void subscribe(String customerAuthUserId) {
    unsubscribe();
    if (!RamuSupabase.isInitialized) {
      return;
    }
    _channel = Supabase.instance.client
        .channel('ramu-customer-orders-$customerAuthUserId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'order_status_events',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'customer_auth_user_id',
            value: customerAuthUserId,
          ),
          callback: (_) {
            if (!_updates.isClosed) {
              _updates.add(null);
            }
          },
        )
        .subscribe();
  }

  void unsubscribe() {
    final existing = _channel;
    _channel = null;
    if (existing != null && RamuSupabase.isInitialized) {
      unawaited(Supabase.instance.client.removeChannel(existing));
    }
  }

  void dispose() {
    unsubscribe();
    unawaited(_updates.close());
  }
}
