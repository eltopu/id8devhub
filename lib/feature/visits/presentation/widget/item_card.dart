import 'package:flutter/material.dart';
import 'package:id8devhub/feature/visits/data/models/visit.dart';

class ItemCard extends StatelessWidget {
  final Visit visit;

  const ItemCard({super.key, required this.visit});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          visit.shopName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${visit.outcome}\n${visit.note.isEmpty ? 'No note' : visit.note}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              visit.synced ? Icons.cloud_done : Icons.cloud_off,
              color: visit.synced ? Colors.green : Colors.orange,
            ),
            Text(
              visit.synced ? 'Synced' : 'Pending',
              style: TextStyle(
                fontSize: 12,
                color: visit.synced ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
