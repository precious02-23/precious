import 'package:flutter/material.dart';
import '../../data/services/local_place_service.dart';
import '../../data/models/place_model.dart';
import 'place_details_page.dart';

class PlacesListPage extends StatelessWidget {
  const PlacesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tourist Sites')),
      body: StreamBuilder<List<PlaceModel>>(
        stream: LocalPlaceService().getPlaces(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final places = snapshot.data!;

          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, i) {
              final place = places[i];
              return ListTile(
                leading: place.images.isNotEmpty
                    ? Image.network(
                        place.images.first,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      )
                    : const SizedBox(width: 56, height: 56),
                title: Text(place.name),
                subtitle: Text(place.category),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlaceDetailsPage(place: place),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
