// Add Waste Request screen — uses AppDataProvider (in-memory, works on web)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_data_provider.dart';
import '../services/location_service.dart';

class AddWasteScreen extends StatefulWidget {
  const AddWasteScreen({super.key});
  @override
  State<AddWasteScreen> createState() => _AddWasteScreenState();
}

class _AddWasteScreenState extends State<AddWasteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locService = LocationService();

  String _wasteType = 'Organic';
  final _quantityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  DateTime? _pickupDate;
  bool _loading = false, _fetchingLocation = false;

  final _wasteTypes = ['Organic', 'Plastic', 'E-waste'];

  int get _points => AppDataProvider.pointsFor(_wasteType);

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (time == null) return;
    setState(() => _pickupDate =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _fetchGPS() async {
    setState(() => _fetchingLocation = true);
    final pos = await _locService.getCurrentPosition();
    if (pos != null && mounted) {
      final addr = await _locService.getAddressFromCoordinates(
          pos.latitude, pos.longitude);
      setState(() => _addressCtrl.text = addr);
    }
    if (mounted) setState(() => _fetchingLocation = false);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickupDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select pickup date & time')));
      return;
    }
    setState(() => _loading = true);

    await context.read<AppDataProvider>().addRequest(
          wasteType: _wasteType,
          quantity: _quantityCtrl.text.trim(),
          pickupDate: _pickupDate!,
          address: _addressCtrl.text.trim(),
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✅ Pickup scheduled! You earned $_points points!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      setState(() => _loading = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Waste Request'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _lbl('Waste Type'),
              DropdownButtonFormField<String>(
                value: _wasteType,
                decoration: _dec(),
                items: _wasteTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _wasteType = v!),
              ),
              const SizedBox(height: 16),

              _lbl('Quantity (kg)'),
              TextFormField(
                controller: _quantityCtrl,
                keyboardType: TextInputType.number,
                decoration: _dec(hint: 'e.g. 2.5'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _lbl('Pickup Date & Time'),
              GestureDetector(
                onTap: _pickDateTime,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: Color(0xFF2E7D32)),
                      const SizedBox(width: 10),
                      Text(
                        _pickupDate == null
                            ? 'Select date & time'
                            : DateFormat('dd MMM yyyy, hh:mm a')
                                .format(_pickupDate!),
                        style: TextStyle(
                            color: _pickupDate == null
                                ? Colors.grey
                                : Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _lbl('Address'),
              TextFormField(
                controller: _addressCtrl,
                decoration: _dec(hint: 'Enter address or use GPS'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _fetchingLocation ? null : _fetchGPS,
                icon: _fetchingLocation
                    ? const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: Text(_fetchingLocation ? 'Fetching...' : 'Use GPS'),
                style: TextButton.styleFrom(foregroundColor: Colors.green),
              ),
              const SizedBox(height: 16),

              // Points preview
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'You will earn $_points points for $_wasteType waste',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit Request',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lbl(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)));

  InputDecoration _dec({String? hint}) => InputDecoration(
        hintText: hint,
        filled: true, fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2E7D32))),
      );
}
