// Home dashboard — uses AppDataProvider (in-memory, works on web)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';
import '../models/waste_request.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final user = data.currentUser;
    final requests = data.myRequests;
    final points = user?.points ?? 0;
    final name = user?.name ?? 'User';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: CustomScrollView(
        slivers: [
          // ─── App Bar ─────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: const Color(0xFF2E7D32),
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Hello, $name 👋',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Opacity(
                    opacity: 0.12,
                    child: const Icon(Icons.recycling,
                        size: 140, color: Colors.white),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                tooltip: 'Sign Out',
                onPressed: () => context.read<AppDataProvider>().logout(),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ─── Points Banner ────────────────────────────────────
                _PointsBanner(points: points),
                const SizedBox(height: 16),

                // ─── Stats Row ────────────────────────────────────────
                const Text('Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StatCard('Total', '${requests.length}',
                        Icons.recycling, const Color(0xFF2E7D32)),
                    const SizedBox(width: 12),
                    _StatCard('Pending', '${data.pendingCount}',
                        Icons.schedule, const Color(0xFF1565C0)),
                    const SizedBox(width: 12),
                    _StatCard('Done',
                        '${requests.where((r) => r.status == 'Completed').length}',
                        Icons.check_circle, const Color(0xFF00695C)),
                  ],
                ),
                const SizedBox(height: 20),

                // ─── Quick Actions ────────────────────────────────────
                const Text('Quick Actions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _QuickBtn('Log Waste', Icons.add_circle_outline,
                        Colors.green,
                        () => Navigator.pushNamed(context, '/add-waste')),
                    const SizedBox(width: 12),
                    _QuickBtn('Find Centers', Icons.map_outlined, Colors.teal,
                        () => Navigator.pushNamed(context, '/map')),
                  ],
                ),
                const SizedBox(height: 20),

                // ─── Recent Requests ──────────────────────────────────
                const Text('Recent Requests',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (requests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                        child: Text('No requests yet. Tap Log Waste!',
                            style: TextStyle(color: Colors.grey))),
                  )
                else
                  ...requests.take(5).map((r) => _RecentTile(request: r)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper widgets ────────────────────────────────────────────────────────

class _PointsBanner extends StatelessWidget {
  final int points;
  const _PointsBanner({required this.points});

  String get _badge {
    if (points >= 200) return '🏆 Gold Recycler';
    if (points >= 100) return '🥈 Silver Recycler';
    if (points >= 50) return '🥉 Bronze Recycler';
    return '🌱 Eco Beginner';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(
            color: Colors.orange.withAlpha(80),
            blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, size: 44, color: Colors.white),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$points Points',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 28,
                      fontWeight: FontWeight.bold)),
              Text(_badge,
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(fontSize: 20,
                    fontWeight: FontWeight.bold, color: color)),
            Text(label,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _QuickBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickBtn(this.label, this.icon, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withAlpha(77)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final WasteRequest request;
  const _RecentTile({required this.request});

  Color get _color {
    switch (request.wasteType) {
      case 'Organic': return Colors.green;
      case 'Plastic': return Colors.blue;
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _color.withAlpha(26),
          child: Icon(Icons.recycling, color: _color),
        ),
        title: Text(request.wasteType,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${request.quantity} kg • ${request.address}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: request.status == 'Completed'
                ? Colors.green.withAlpha(26)
                : Colors.amber.withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            request.status,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: request.status == 'Completed'
                    ? Colors.green
                    : Colors.amber[800]),
          ),
        ),
      ),
    );
  }
}
