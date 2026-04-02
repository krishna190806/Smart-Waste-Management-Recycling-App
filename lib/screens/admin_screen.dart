// Admin Panel — uses AppDataProvider (in-memory, works on web)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_data_provider.dart';
import '../models/waste_request.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final all = data.allRequests;
    final pending = all.where((r) => r.status == 'Pending').toList();
    final completed = all.where((r) => r.status == 'Completed').toList();
    final counts = data.categoryCounts;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          backgroundColor: const Color(0xFF37474F),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.list_alt), text: 'All Requests'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Analytics'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ─── Tab 1: All Requests ─────────────────────────────────
            all.isEmpty
                ? const Center(child: Text('No requests yet.',
                    style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: all.length,
                    itemBuilder: (ctx, i) => _RequestTile(
                      request: all[i],
                      onComplete: all[i].status == 'Completed'
                          ? null
                          : () => context
                              .read<AppDataProvider>()
                              .markCompleted(all[i].id),
                    ),
                  ),

            // ─── Tab 2: Analytics ────────────────────────────────────
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Status Summary',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _SummaryBox('Total', '${all.length}', Colors.blueGrey),
                    const SizedBox(width: 12),
                    _SummaryBox('Pending', '${pending.length}', Colors.amber),
                    const SizedBox(width: 12),
                    _SummaryBox('Done', '${completed.length}', Colors.green),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Category Breakdown',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _CategoryBar('Organic', counts['Organic'] ?? 0,
                    all.length, Colors.green, Icons.grass),
                _CategoryBar('Plastic', counts['Plastic'] ?? 0,
                    all.length, Colors.blue, Icons.local_drink),
                _CategoryBar('E-waste', counts['E-waste'] ?? 0,
                    all.length, Colors.orange, Icons.computer),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  final WasteRequest request;
  final VoidCallback? onComplete;
  const _RequestTile({required this.request, this.onComplete});

  @override
  Widget build(BuildContext context) {
    final done = request.status == 'Completed';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.teal.shade50,
                  child: const Icon(Icons.recycling, color: Colors.teal, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('${request.wasteType} — ${request.quantity} kg',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: done
                        ? Colors.green.withAlpha(26)
                        : Colors.amber.withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(request.status,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: done ? Colors.green : Colors.amber[800])),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('📍 ${request.address}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
                '📅 ${DateFormat('dd MMM yyyy, hh:mm a').format(request.pickupDate)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text('🏆 ${request.points} pts',
                style: const TextStyle(fontSize: 12, color: Colors.orange)),
            if (onComplete != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: onComplete,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Mark Complete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SummaryBox(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(77)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String label;
  final int count, total;
  final Color color;
  final IconData icon;
  const _CategoryBar(
      this.label, this.count, this.total, this.color, this.icon);

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('$count entries',
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(width: 8),
              Text('${(pct * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct, minHeight: 10,
              color: color,
              backgroundColor: color.withAlpha(38),
            ),
          ),
        ],
      ),
    );
  }
}
