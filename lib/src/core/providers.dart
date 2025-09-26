import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'models.dart';
import 'repository.dart';
import 'notifications/notification_service.dart';

final backendProvider = Provider<Backend>((ref) {
  // Choose via --dart-define=BACKEND=firestore|rtdb, default firestore
  const backend = String.fromEnvironment('BACKEND', defaultValue: 'firestore');
  return backend == 'rtdb' ? Backend.rtdb : Backend.firestore;
});

final repositoryProvider = Provider<VestRepository>((ref) {
  final b = ref.watch(backendProvider);
  if (b == Backend.firestore) {
    return VestRepository.firestore(FirebaseFirestore.instance);
  }
  return VestRepository.rtdb(FirebaseDatabase.instance);
});

final vestsMapProvider = StateNotifierProvider<VestMapStore, Map<String, Vest>>((ref) {
  final repo = ref.watch(repositoryProvider);
  final store = VestMapStore();
  store.bind(repo.streamVests());
  return store;
});

class VestMapStore extends StateNotifier<Map<String, Vest>> {
  VestMapStore() : super({});
  StreamSubscription<Vest>? _sub;
  void bind(Stream<Vest> stream) {
    _sub?.cancel();
    _sub = stream.listen((v) {
      final next = Map<String, Vest>.from(state);
      next[v.id] = v;
      state = next;
      if (v.sos) NotificationService.instance.showSOS(v.id);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final selectedVestIdProvider = StateProvider<String?>((_) => null);

final selectedVestProvider = Provider<Vest?>((ref) {
  final id = ref.watch(selectedVestIdProvider);
  final map = ref.watch(vestsMapProvider);
  if (id != null) return map[id];
  return map.values.isEmpty ? null : map.values.first;
});

final vestHistoryProvider = StreamProvider.autoDispose.family<List<Vest>, String>((ref, id) {
  final repo = ref.watch(repositoryProvider);
  return repo.streamVestHistory(id);
});

