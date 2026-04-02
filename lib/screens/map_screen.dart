// MapScreen — Modern interactive map using flutter_map and OpenStreetMap
// Works perfectly natively on web and android, 0 API keys required.
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/recycling_center.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  RecyclingCenter? _selected;
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recycling Centers'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ── Real Interactive Map ────────────────────────────────────
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    // Center roughly around Delhi mock data
                    initialCenter: const LatLng(28.6175, 77.2075),
                    initialZoom: 13.0,
                    onTap: (_, __) => setState(() => _selected = null),
                  ),
                  children: [
                    // OpenStreetMap free tile layer
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.smartwaste.smart_waste_app',
                    ),
                    
                    // Markers Layer
                    MarkerLayer(
                      markers: [
                        // Recycling Centers
                        ...mockRecyclingCenters.map((c) {
                          final isSelected = _selected?.id == c.id;
                          return Marker(
                            point: LatLng(c.lat, c.lng),
                            width: 120,
                            height: 60,
                            alignment: Alignment.topCenter,
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _selected = c);
                                _mapController.move(LatLng(c.lat, c.lng), 14.5);
                              },
                              child: _MapPin(
                                center: c,
                                isSelected: isSelected,
                              ),
                            ),
                          );
                        }),
                        
                        // "You are here" user mock pin
                        const Marker(
                          point: LatLng(28.6250, 77.2000), // Mock GPS user loc
                          width: 60,
                          height: 60,
                          child: Column(
                            children: [
                              Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                              Text('You', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent))
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Map legend
                Positioned(
                  top: 12, right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(230),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Legend', style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                        SizedBox(height: 6),
                        Row(children: [
                          Icon(Icons.location_on, color: Colors.green, size: 16),
                          SizedBox(width: 6),
                          Text('Recycling Center', style: TextStyle(fontSize: 12)),
                        ]),
                        Row(children: [
                          Icon(Icons.person_pin_circle, color: Colors.blue, size: 16),
                          SizedBox(width: 6),
                          Text('Your Location', style: TextStyle(fontSize: 12)),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Center list below map ─────────────────────────────────────
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Container(
                  color: const Color(0xFF00695C),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Text(
                    _selected != null
                        ? _selected!.name
                        : 'Tap a marker to see details',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                if (_selected != null) _CenterDetail(center: _selected!),
                if (_selected == null)
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: mockRecyclingCenters.length,
                      itemBuilder: (ctx, i) {
                        final c = mockRecyclingCenters[i];
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE8F5E9),
                            child: Icon(Icons.recycling,
                                color: Color(0xFF00695C)),
                          ),
                          title: Text(c.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                          subtitle: Text(c.address,
                              style: const TextStyle(fontSize: 11)),
                          trailing: const Icon(Icons.location_on, color: Colors.green),
                          onTap: () {
                            setState(() => _selected = c);
                            _mapController.move(LatLng(c.lat, c.lng), 14.5);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final RecyclingCenter center;
  final bool isSelected;
  const _MapPin({required this.center, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSelected)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.shade800,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
            ),
            child: Text(
              center.name.split(' ').take(2).join(' '),
              style: const TextStyle(
                  color: Colors.white, fontSize: 11,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Icon(Icons.location_on,
            color: isSelected ? Colors.green.shade800 : Colors.green,
            size: isSelected ? 40 : 32),
      ],
    );
  }
}

class _CenterDetail extends StatelessWidget {
  final RecyclingCenter center;
  const _CenterDetail({required this.center});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(center.name,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text('📍 ${center.address}',
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 12),
            const Text('Accepts:',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: center.acceptedTypes
                  .map((t) => Chip(
                        label: Text(t,
                            style: const TextStyle(fontSize: 12)),
                        backgroundColor: Colors.green.shade50,
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
