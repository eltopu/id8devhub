import 'package:id8devhub/feature/visits/data/data_sources/local.dart';
import 'package:id8devhub/feature/visits/data/models/visit.dart';

class SyncService {
  SyncService(this.endpoint, {this.maxAttempts = 3, this.retryDelay = 400});

  final SyncEndpoint endpoint;
  final int maxAttempts;
  final int retryDelay;

  Future<bool> sync(Visit visit) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        await endpoint.send(visit);
        return true;
      } catch (_) {
        if (attempt == maxAttempts) return false;
        await Future<void>.delayed(Duration(milliseconds: retryDelay));
      }
    }
    return false;
  }
}
