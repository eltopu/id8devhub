import 'package:id8devhub/feature/visits/data/models/visit.dart';

abstract class SyncEndpoint {
  Future<void> send(Visit visit);
}
