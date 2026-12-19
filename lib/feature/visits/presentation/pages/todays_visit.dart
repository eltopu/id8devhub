import 'package:flutter/material.dart';
import 'package:id8devhub/feature/visits/data/data_sources/local_implementation.dart';
import 'package:id8devhub/feature/visits/data/models/visit.dart';
import 'package:id8devhub/feature/visits/presentation/pages/log_visits.dart';
import 'package:id8devhub/feature/visits/service/sync_service.dart';

class TodayVisitsScreen extends StatefulWidget {
  const TodayVisitsScreen({super.key});

  @override
  State<TodayVisitsScreen> createState() => _TodayVisitsScreenState();
}

class _TodayVisitsScreenState extends State<TodayVisitsScreen> {
  final VisitStore _store = VisitStore();
  final LocalSyncEndpoint _endpoint = LocalSyncEndpoint();
  late final SyncService _sync = SyncService(_endpoint);
  List<Visit> _visits = [];
  bool _loading = true;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final visits = await _store.load();
    if (!mounted) return;
    setState(() {
      _visits = visits;
      _loading = false;
    });
    await _syncUnsynced();
  }

  List<Visit> get _todayVisits {
    final now = DateTime.now();
    return _visits.where((visit) {
      return visit.createdAt.year == now.year &&
          visit.createdAt.month == now.month &&
          visit.createdAt.day == now.day;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _syncUnsynced() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    final updated = List<Visit>.from(_visits);
    for (var index = 0; index < updated.length; index++) {
      if (updated[index].synced) continue;
      if (await _sync.sync(updated[index])) {
        updated[index] = updated[index].copyWith(synced: true);
      }
    }
    await _store.save(updated);
    if (!mounted) return;
    setState(() {
      _visits = updated;
      _syncing = false;
    });
  }

  Future<void> _openForm() async {
    final added = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const LogVisitScreen()));
    if (added == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final visits = _todayVisits;
    final pending = visits.where((visit) => !visit.synced).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's visits"),
        actions: [
          IconButton(
            onPressed: _syncing ? null : _syncUnsynced,
            icon: _syncing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            tooltip: 'Sync visits',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : visits.isEmpty
          ? const Center(child: Text('No visits logged today'))
          : Column(
              children: [
                if (pending > 0)
                  Material(
                    color: Colors.orange.shade50,
                    child: ListTile(
                      leading: const Icon(Icons.cloud_off),
                      title: Text('$pending pending sync'),
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _syncUnsynced,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: visits.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final visit = visits[index];
                        return Card(
                          child: ListTile(
                            title: Text(
                              visit.shopName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${visit.outcome}\n${visit.note.isEmpty ? 'No note' : visit.note}',
                            ),
                            isThreeLine: true,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  visit.synced
                                      ? Icons.cloud_done
                                      : Icons.cloud_off,
                                  color: visit.synced
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                Text(
                                  visit.synced ? 'Synced' : 'Pending',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: visit.synced
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Log visit'),
      ),
    );
  }
}
