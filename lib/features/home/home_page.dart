import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../map/map_page.dart';
import '../places/places_list_page.dart';
import '../auth/profile_page.dart';
import '../../data/models/place_model.dart';
import '../../data/services/local_place_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  final pages = const [MapPage(), PlacesListPage()];
  List<PlaceModel> _places = [];

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  // Simple Firestore counter document reference for quick read/write test
  final _counterRef = FirebaseFirestore.instance
      .collection('app_state')
      .doc('counter');

  Future<void> _incrementCounter() async {
    await FirebaseFirestore.instance.runTransaction((t) async {
      final snapshot = await t.get(_counterRef);
      final current = (snapshot.exists && snapshot.data()?['value'] != null)
          ? (snapshot.data()!['value'] as int)
          : 0;
      t.set(_counterRef, {'value': current + 1});
    });
  }

  Future<void> _loadPlaces() async {
    final list = await LocalPlaceService().fetchPlacesOnce();
    setState(() => _places = list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _counterRef.snapshots(),
          builder: (context, snapshot) {
            final value = snapshot.hasData && snapshot.data!.data() != null
                ? (snapshot.data!.data()!['value'] as int?) ?? 0
                : 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Discover Cameroon'),
                Text('Counter: $value', style: const TextStyle(fontSize: 12)),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ProfilePage())),
            tooltip: 'Profile',
          ),
        ],
      ),
      body: index == 0 ? pages[index] : _buildPlacesHome(),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment counter (Firestore test)',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Places'),
        ],
      ),
    );
  }

  Widget _buildPlacesHome() {
    final featured = _places.take(6).toList();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Featured',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: featured.length,
              separatorBuilder: (context, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final p = featured[i];
                return GestureDetector(
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => PlacesListPage())),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Image.network(
                          p.images.isNotEmpty
                              ? p.images.first
                              : 'https://picsum.photos/400/200',
                          width: 280,
                          height: 160,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            color: Colors.black54,
                            child: Text(
                              p.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'All Places',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: _places.length,
              itemBuilder: (context, i) {
                final p = _places[i];
                return ListTile(
                  leading: p.images.isNotEmpty
                      ? Image.network(
                          p.images.first,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        )
                      : null,
                  title: Text(p.name),
                  subtitle: Text(p.category),
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => PlacesListPage())),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
