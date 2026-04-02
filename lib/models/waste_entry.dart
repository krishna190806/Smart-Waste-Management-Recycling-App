/// Model representing a single waste log entry
class WasteEntry {
  final String id;
  final String wasteType; // Organic, Plastic, E-waste
  final double quantity;  // in kg
  final String address;
  final double? latitude;
  final double? longitude;
  final DateTime submittedAt;
  final bool synced; // for offline queue

  WasteEntry({
    required this.id,
    required this.wasteType,
    required this.quantity,
    required this.address,
    this.latitude,
    this.longitude,
    required this.submittedAt,
    this.synced = false,
  });

  /// Convert to map for SQLite insertion
  Map<String, dynamic> toMap() => {
        'id': id,
        'wasteType': wasteType,
        'quantity': quantity,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'submittedAt': submittedAt.toIso8601String(),
        'synced': synced ? 1 : 0,
      };

  /// Create from SQLite row map
  factory WasteEntry.fromMap(Map<String, dynamic> map) => WasteEntry(
        id: map['id'],
        wasteType: map['wasteType'],
        quantity: map['quantity'],
        address: map['address'],
        latitude: map['latitude'],
        longitude: map['longitude'],
        submittedAt: DateTime.parse(map['submittedAt']),
        synced: map['synced'] == 1,
      );

  WasteEntry copyWith({bool? synced}) => WasteEntry(
        id: id,
        wasteType: wasteType,
        quantity: quantity,
        address: address,
        latitude: latitude,
        longitude: longitude,
        submittedAt: submittedAt,
        synced: synced ?? this.synced,
      );
}
