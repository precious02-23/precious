import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../data/services/booking_service.dart';

class GuideBookingPage extends StatefulWidget {
  // ignore: use_super_parameters
  const GuideBookingPage({super.key});

  @override
  State<GuideBookingPage> createState() => _GuideBookingPageState();
}

class _GuideBookingPageState extends State<GuideBookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  DateTime? _date;
  int _guests = 1;
  final _service = BookingService();
  bool _loading = false;

  @override
  void dispose() {
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    setState(() => _date = date);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please sign in first')));
      return;
    }
    if (_date == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pick a date')));
      return;
    }
    setState(() => _loading = true);
    try {
      final doc = await _service.createGuideBooking(
        userId: uid,
        location: _locationCtrl.text.trim(),
        date: _date!,
        guests: _guests,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Booking created (${doc.id})')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guide Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Location / Attraction',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _date == null ? 'No date chosen' : _date.toString(),
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text('Pick Date'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Guests'),
                  const SizedBox(width: 12),
                  DropdownButton<int>(
                    value: _guests,
                    items: List.generate(10, (i) => i + 1)
                        .map(
                          (g) => DropdownMenuItem(value: g, child: Text('$g')),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _guests = v ?? 1),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Request Guide'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
