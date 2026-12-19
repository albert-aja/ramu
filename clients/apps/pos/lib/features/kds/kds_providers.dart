import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

final kdsStationFilterProvider = StateProvider<PrepStation?>((ref) => null);

final kdsAutoPollEnabledProvider = Provider<bool>((ref) => true);

final kdsRealtimeServiceProvider = Provider<KdsRealtimeService>((ref) {
  final service = KdsRealtimeService();
  ref.onDispose(service.dispose);
  return service;
});

final kdsQueueProvider =
    FutureProvider.family<List<KdsTicketDto>, String>((ref, outletId) async {
  final station = ref.watch(kdsStationFilterProvider);
  return ref.watch(ramuApiClientProvider).fetchKdsQueue(
        outletId,
        station: station,
      );
});
