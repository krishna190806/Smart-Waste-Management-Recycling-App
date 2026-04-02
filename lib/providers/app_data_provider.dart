// AppDataProvider — Full in-memory state for demo/web mode.
// All screens use this provider. When Firebase is available (Android),
// replace method bodies with Firestore calls.
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/waste_request.dart';
import '../models/app_user.dart';

class AppDataProvider extends ChangeNotifier {
  // ─── Auth State ────────────────────────────────────────────────────────
  AppUser? _currentUser;
  bool get isLoggedIn => _currentUser != null;
  AppUser? get currentUser => _currentUser;

  // ─── Waste Requests (in-memory list) ──────────────────────────────────
  List<WasteRequest> _requests = [];

  // All requests (for admin view)
  List<WasteRequest> get allRequests => _requests;

  // Only current user's requests
  List<WasteRequest> get myRequests => _currentUser == null
      ? []
      : _requests
          .where((r) => r.userId == _currentUser!.uid)
          .toList();

  int get pendingCount =>
      myRequests.where((r) => r.status == 'Pending').length;

  // ─── Points mapping ────────────────────────────────────────────────────
  static const Map<String, int> pointsMap = {
    'Organic': 10,
    'Plastic': 15,
    'E-waste': 20,
  };

  static int pointsFor(String wasteType) => pointsMap[wasteType] ?? 0;

  // ─── Category analytics ────────────────────────────────────────────────
  Map<String, int> get categoryCounts {
    final m = <String, int>{'Organic': 0, 'Plastic': 0, 'E-waste': 0};
    for (final r in _requests) {
      m[r.wasteType] = (m[r.wasteType] ?? 0) + 1;
    }
    return m;
  }

  // ─── Auth Actions ──────────────────────────────────────────────────────

  /// Demo login — any credentials work
  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400)); // simulate
    _currentUser = AppUser(
      uid: 'user-${email.hashCode.abs()}',
      name: email.split('@').first,
      points: 45,
    );
    _seedMockData();
    notifyListeners();
  }

  /// Demo sign up — creates user with 0 points
  Future<void> signUp(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _currentUser = AppUser(uid: 'user-$name', name: name, points: 0);
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _requests = [];
    notifyListeners();
  }

  // ─── Waste Request Actions ─────────────────────────────────────────────

  Future<void> addRequest({
    required String wasteType,
    required String quantity,
    required DateTime pickupDate,
    required String address,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final earned = pointsFor(wasteType);
    final req = WasteRequest(
      id: const Uuid().v4(),
      userId: _currentUser!.uid,
      wasteType: wasteType,
      quantity: quantity,
      pickupDate: pickupDate,
      address: address,
      status: 'Pending',
      points: earned,
    );
    _requests.insert(0, req);
    // Update user points
    _currentUser = AppUser(
      uid: _currentUser!.uid,
      name: _currentUser!.name,
      points: _currentUser!.points + earned,
    );
    notifyListeners();
  }

  void markCompleted(String id) {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _requests[idx] = _requests[idx].copyWith(status: 'Completed');
      notifyListeners();
    }
  }

  // ─── Mock seed data (shown after login) ───────────────────────────────
  void _seedMockData() {
    final uid = _currentUser!.uid;
    _requests = [
      WasteRequest(
        id: 'r1', userId: uid, wasteType: 'Organic', quantity: '2',
        pickupDate: DateTime.now().add(const Duration(days: 1)),
        address: '12 Eco Street, Green City', status: 'Pending', points: 10,
      ),
      WasteRequest(
        id: 'r2', userId: uid, wasteType: 'Plastic', quantity: '3',
        pickupDate: DateTime.now().add(const Duration(days: 2)),
        address: '45 Bio Lane, New Delhi', status: 'Completed', points: 15,
      ),
      WasteRequest(
        id: 'r3', userId: 'admin-uid', wasteType: 'E-waste', quantity: '1',
        pickupDate: DateTime.now().add(const Duration(days: 3)),
        address: '99 Circuit Road, Delhi', status: 'Pending', points: 20,
      ),
      WasteRequest(
        id: 'r4', userId: uid, wasteType: 'Plastic', quantity: '5',
        pickupDate: DateTime.now().subtract(const Duration(days: 1)),
        address: '7 Polymer Ave, Delhi NCR', status: 'Completed', points: 15,
      ),
    ];
  }
}
