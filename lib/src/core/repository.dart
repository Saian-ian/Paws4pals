import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'models.dart';

enum Backend { firestore, rtdb }

class VestRepository {
  VestRepository.firestore(this._fs)
      : _db = null,
        backend = Backend.firestore;
  VestRepository.rtdb(this._db)
      : _fs = null,
        backend = Backend.rtdb;

  final FirebaseFirestore? _fs;
  final FirebaseDatabase? _db;
  final Backend backend;

  // Streams all vests updates (collection: vests or path: /vests)
  Stream<Vest> streamVests() {
    if (backend == Backend.firestore) {
      return _fs!
          .collection('vests')
          .snapshots()
          .asyncExpand((s) => Stream.fromIterable(s.docs))
          .map((d) => Vest.fromMap(d.data()));
    } else {
      return _db!
          .ref('vests')
          .onValue
          .asyncExpand((event) {
            final data = event.snapshot.value;
            if (data is Map) {
              return Stream.fromIterable(data.values.map((e) => Vest.fromMap(Map<String, dynamic>.from(e as Map))));
            }
            return const Stream<Vest>.empty();
          });
    }
  }

  // Stream history for a specific vest (subcollection or list in RTDB)
  Stream<List<Vest>> streamVestHistory(String id, {int limit = 50}) {
    if (backend == Backend.firestore) {
      return _fs!
          .collection('vests')
          .doc(id)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map((d) => Vest.fromMap(d.data())).toList().reversed.toList());
    } else {
      return _db!
          .ref('history/$id')
          .limitToLast(limit)
          .onValue
          .map((e) {
            final data = e.snapshot.value;
            if (data is List) {
              return data
                  .whereType<Map>()
                  .map((m) => Vest.fromMap(Map<String, dynamic>.from(m)))
                  .toList();
            }
            if (data is Map) {
              final maps = data.values.map((m) => Vest.fromMap(Map<String, dynamic>.from(m as Map))).toList();
              maps.sort((a, b) => a.timestamp.compareTo(b.timestamp));
              return maps;
            }
            return <Vest>[];
          });
    }
  }

  Future<void> setSOS(String id, bool value) async {
    final payload = {'sos': value, 'status': value ? 'SOS' : 'Normal', 'timestamp': DateTime.now().toIso8601String()};
    if (backend == Backend.firestore) {
      await _fs!.collection('vests').doc(id).set(payload, SetOptions(merge: true));
    } else {
      await _db!.ref('vests/$id').update(payload);
    }
  }
}

