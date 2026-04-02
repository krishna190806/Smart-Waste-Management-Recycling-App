// WasteRequest model — pure Dart, no Firebase imports (works on web)
class WasteRequest {
  final String id;
  final String userId;
  final String wasteType;   // 'Organic' | 'Plastic' | 'E-waste'
  final String quantity;
  final DateTime pickupDate;
  final String address;
  final String status;      // 'Pending' | 'Completed'
  final int points;

  WasteRequest({
    required this.id,
    required this.userId,
    required this.wasteType,
    required this.quantity,
    required this.pickupDate,
    required this.address,
    this.status = 'Pending',
    required this.points,
  });

  WasteRequest copyWith({String? status}) => WasteRequest(
        id: id,
        userId: userId,
        wasteType: wasteType,
        quantity: quantity,
        pickupDate: pickupDate,
        address: address,
        status: status ?? this.status,
        points: points,
      );
}
