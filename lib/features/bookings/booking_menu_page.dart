import 'package:flutter/material.dart';
import 'bus_booking_page.dart';
import 'guide_booking_page.dart';
import 'directions_page.dart';

class BookingMenuPage extends StatelessWidget {
  const BookingMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.directions_bus),
              label: const Text('Book Bus Ticket'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BusBookingPage()),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.person_search),
              label: const Text('Book Tour Guide'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuideBookingPage()),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.directions),
              label: const Text('Live Directions'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DirectionsPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
