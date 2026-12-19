class Visit {
  Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.synced = false,
  });

  final String id;
  final String shopName;
  final String outcome;
  final String note;
  final DateTime createdAt;
  final bool synced;

  Visit copyWith({bool? synced}) => Visit(
    id: id,
    shopName: shopName,
    outcome: outcome,
    note: note,
    createdAt: createdAt,
    synced: synced ?? this.synced,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'shopName': shopName,
    'outcome': outcome,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'synced': synced,
  };

  factory Visit.fromJson(Map<String, Object?> json) => Visit(
    id: json['id'] as String,
    shopName: json['shopName'] as String,
    outcome: json['outcome'] as String,
    note: json['note'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    synced: json['synced'] as bool? ?? false,
  );
}
