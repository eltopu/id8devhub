import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub/feature/visits/data/data_sources/local.dart';
import 'package:id8devhub/feature/visits/data/data_sources/local_implementation.dart';
import 'package:id8devhub/feature/visits/data/models/visit.dart';
import 'package:id8devhub/feature/visits/service/sync_service.dart';
import 'package:id8devhub/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FailingEndpoint implements SyncEndpoint {
  FailingEndpoint(this.failures);

  int calls = 0;
  final int failures;

  @override
  Future<void> send(Visit visit) async {
    calls++;
    if (calls <= failures) throw Exception('offline');
  }
}

void main() {
  final visit = Visit(
    id: '1',
    shopName: 'Corner Shop',
    outcome: 'Successful',
    note: 'Ordered supplies',
    createdAt: DateTime.now(),
  );

  test('sync retries after a transient failure', () async {
    final endpoint = FailingEndpoint(2);
    final service = SyncService(endpoint, retryDelay: 0);

    expect(await service.sync(visit), isTrue);
    expect(endpoint.calls, 3);
  });

  test('sync stays unsuccessful after retries are exhausted', () async {
    final endpoint = FailingEndpoint(10);
    final service = SyncService(endpoint, maxAttempts: 3, retryDelay: 0);

    expect(await service.sync(visit), isFalse);
    expect(endpoint.calls, 3);
  });

  test('visits remain available after a new store loads them', () async {
    SharedPreferences.setMockInitialValues({});

    await VisitStore().save([visit]);
    final loaded = await VisitStore().load();

    expect(loaded, hasLength(1));
    expect(loaded.single.shopName, 'Corner Shop');
  });

  testWidgets('a visit can be logged and persisted', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FieldVisitsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Restart Shop');
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();

    final loaded = await VisitStore().load();
    expect(loaded, isNotEmpty);
    expect(loaded.single.shopName, 'Restart Shop');
  });
}
