import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/ramu_supabase.dart';

/// Read-only Realtime subscription against `public.order_status_events`
/// (safe projection with zero financial fields). Falls back silently to
/// polling when Supabase is not initialized.
class KdsRealtimeService {
  RealtimeChannel? _channel;
  final StreamController<void> _updates = StreamController<void>.broadcast();

  Stream<void> get updates => _updates.stream;

  bool get isRealtimeActive => _channel != null && RamuSupabase.isInitialized;

  void subscribe(String outletId) {
    unsubscribe();
    if (!RamuSupabase.isInitialized) {
      return;
    }
    final client = Supabase.instance.client;
    _channel = client
        .channel('ramu-kds-$outletId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'order_status_events',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'outlet_id',
            value: outletId,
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
