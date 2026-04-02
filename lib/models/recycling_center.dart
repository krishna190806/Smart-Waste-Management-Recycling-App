// Model for recycling centers displayed on the map
class RecyclingCenter {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final List<String> acceptedTypes;

  const RecyclingCenter({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.acceptedTypes,
  });
}

// Mock recycling centers (replace with Firestore fetch in production)
const List<RecyclingCenter> mockRecyclingCenters = [
  RecyclingCenter(
    id: 'rc1',
    name: 'GreenEarth Recycling Hub',
    address: '12 Eco Street, Green City',
    lat: 28.6139, lng: 77.2090,
    acceptedTypes: ['Plastic', 'E-waste'],
  ),
  RecyclingCenter(
    id: 'rc2',
    name: 'City Organic Compost Centre',
    address: '45 Bio Lane, Delhi',
    lat: 28.6200, lng: 77.2150,
    acceptedTypes: ['Organic'],
  ),
  RecyclingCenter(
    id: 'rc3',
    name: 'TechRecycle E-waste Depot',
    address: '99 Circuit Road, Delhi',
    lat: 28.6050, lng: 77.2200,
    acceptedTypes: ['E-waste'],
  ),
  RecyclingCenter(
    id: 'rc4',
    name: 'PlastiCycle Plant',
    address: '7 Polymer Ave, Delhi NCR',
    lat: 28.6300, lng: 77.1950,
    acceptedTypes: ['Plastic'],
  ),
];
