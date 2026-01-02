import 'package:flutter/material.dart';
import '../events/events_page.dart';
import '../marketplace/marketplace_page.dart';
import '../itinerary/itinerary_page.dart';
import 'loyalty_page.dart';
import 'social_page.dart';
import '../bookings/directions_page.dart';
import '../bookings/booking_menu_page.dart';
import 'ai_assistant_page.dart';
import 'ar_navigation_page.dart';
import 'offline_maps_page.dart';
import 'wildlife_page.dart';

class FeatureIndexPage extends StatelessWidget {
  const FeatureIndexPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Features')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ListTile(
            title: const Text('1. AR Navigation'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ARNavigationPage()),
            ),
          ),
          ListTile(
            title: const Text('2. AI Travel Assistant'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AIAssistantPage()),
            ),
          ),
          ListTile(
            title: const Text('3. Offline Maps & Guide'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OfflineMapsPage()),
            ),
          ),
          ListTile(
            title: const Text('4. Transportation & Bus Station'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BookingMenuPage()),
            ),
          ),
          ListTile(
            title: const Text('5. Tour Guide Marketplace'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MarketplacePage()),
            ),
          ),
          ListTile(
            title: const Text('6. Events & Festivals Calendar'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EventsPage()),
            ),
          ),
          ListTile(
            title: const Text('7. Smart Itinerary Planner'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ItineraryPage()),
            ),
          ),
          ListTile(
            title: const Text('8. Wildlife Recognition (AI Camera)'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WildlifePage()),
            ),
          ),
          ListTile(
            title: const Text('9. Loyalty / Gamification'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoyaltyPage()),
            ),
          ),
          ListTile(
            title: const Text('10. Community / Social Feed'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SocialPage()),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Live Directions (Map)'),
            trailing: const Icon(Icons.map),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DirectionsPage()),
            ),
          ),
        ],
      ),
    );
  }
}
