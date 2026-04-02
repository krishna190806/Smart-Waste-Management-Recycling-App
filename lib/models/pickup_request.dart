/// Model representing a waste pickup request
class PickupRequest {
  final String id;
  final String wasteType;
  final double quantity;
  final String address;
  final DateTime pickupDateTime;
  String status; // Pending | Completed
  final bool synced;

  PickupRequest({
    required this.id,
    required this.wasteType,
    required this.quantity,
    required this.address,
    required this.pickupDateTime,
    this.status = 'Pending',
    this.synced = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'wasteType': wasteType,
        'quantity': quantity,
        'address': address,
        'pickupDateTime': pickupDateTime.toIso8601String(),
        'status': status,
        'synced': synced ? 1 : 0,
      };

  factory PickupRequest.fromMap(Map<String, dynamic> map) => PickupRequest(
        id: map['id'],
        wasteType: map['wasteType'],
        quantity: map['quantity'],
        address: map['address'],
        pickupDateTime: DateTime.parse(map['pickupDateTime']),
        status: map['status'],
        synced: map['synced'] == 1,
      );

  PickupRequest copyWith({String? status, bool? synced}) => PickupRequest(
        id: id,
        wasteType: wasteType,
        quantity: quantity,
        address: address,
        pickupDateTime: pickupDateTime,
        status: status ?? this.status,
        synced: synced ?? this.synced,
      );
}
