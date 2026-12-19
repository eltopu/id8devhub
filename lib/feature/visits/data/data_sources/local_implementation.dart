import 'dart:convert';

import 'package:id8devhub/feature/visits/data/data_sources/local.dart';
import 'package:id8devhub/feature/visits/data/models/visit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VisitStore {
  static const _key = 'field_visits';

  Future<List<Visit>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Visit.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> save(List<Visit> visits) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(visits.map((visit) => visit.toJson()).toList()),
    );
  }
}

class LocalSyncEndpoint implements SyncEndpoint {
  LocalSyncEndpoint({this.failAttempts = 1});

  final int failAttempts;
  int calls = 0;

  @override
  Future<void> send(Visit visit) async {
    calls++;
    if (calls <= failAttempts) throw Exception('Temporary sync failure');
  }
}
