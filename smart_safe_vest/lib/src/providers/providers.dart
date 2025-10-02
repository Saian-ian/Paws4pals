import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vest_repository.dart';
import '../models/vest_models.dart';

final vestRepositoryProvider = Provider<VestRepository>((ref) {
  final repo = VestRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final vestStreamProvider = StreamProvider<VestReading>((ref) {
  final repo = ref.watch(vestRepositoryProvider);
  unawaited(repo.start());
  return repo.readingsStream;
});

class VestSummary {
  final int active;
  final int sosToday;
  final int offline;

  const VestSummary({required this.active, required this.sosToday, required this.offline});
}

final vestSummaryProvider = StateProvider<VestSummary>((ref) => const VestSummary(active: 0, sosToday: 0, offline: 0));
