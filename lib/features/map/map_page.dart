import 'dart:async';
import 'dart:html' as html; // web-only check for google maps readiness

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/services/local_place_service.dart';
import '../places/place_details_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer();
  final Set<Marker> _markers = {};
  bool _gmapsReady = true;
  Timer? _gmapsPollTimer;

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(3.8480, 11.5021),
    zoom: 6,
  );

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // On web, wait until the Google Maps JS has signaled it's loaded.
      try {
        final loaded = (html.window as dynamic).__gmaps_loaded;
        if (loaded == true) {
          _initLocationAndMarkers();
        } else {
          _gmapsReady = false;
          _gmapsPollTimer = Timer.periodic(const Duration(milliseconds: 200), (
            t,
          ) {
            final now = (html.window as dynamic).__gmaps_loaded;
            if (now == true) {
              t.cancel();
              _gmapsPollTimer = null;
              if (mounted) {
                setState(() {
                  _gmapsReady = true;
                });
                _initLocationAndMarkers();
              }
            }
          });
        }
      } catch (_) {
        // If any JS interop fails, fall back to attempting to init immediately.
        _initLocationAndMarkers();
      }
    } else {
      _initLocationAndMarkers();
    }
  }

  @override
  void dispose() {
    _gmapsPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _initLocationAndMarkers() async {
    // Ensure permission (shows rationale dialog if needed) and get current
    // location if granted.
    final granted = await _ensurePermissionWithRationale();

    Position? position;
    if (granted) {
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
          ),
        );
      } catch (_) {
        position = null;
      }
    }

    // Load markers from places (local JSON)
    final places = await LocalPlaceService().getPlaces().first;
    final newMarkers = places.map((place) {
      return Marker(
        markerId: MarkerId(place.id),
        position: LatLng(place.lat, place.lng),
        infoWindow: InfoWindow(
          title: place.name,
          snippet: place.category,
          onTap: () {
            if (!mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PlaceDetailsPage(place: place)),
            );
          },
        ),
      );
    }).toSet();

    setState(() {
      _markers
        ..clear()
        ..addAll(newMarkers);
    });

    if (position != null) {
      final controller = await _controller.future;
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 14,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _gmapsReady
          ? GoogleMap(
              initialCameraPosition: _initialCamera,
              markers: _markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              onMapCreated: (controller) {
                if (!_controller.isCompleted) _controller.complete(controller);
              },
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading map...'),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Center on me',
        onPressed: _centerOnUser,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  Future<void> _centerOnUser() async {
    final granted = await _ensurePermissionWithRationale();
    if (!granted) return;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );
      final controller = await _controller.future;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 14,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not determine your location')),
      );
    }
  }

  /// Shows a short rationale explaining why the app needs location access,
  /// then requests permission if the user agrees. Returns true when permission
  /// is granted (either already or after requesting).
  Future<bool> _ensurePermissionWithRationale() async {
    LocationPermission status = await Geolocator.checkPermission();

    // Already granted
    if (status == LocationPermission.always ||
        status == LocationPermission.whileInUse) {
      return true;
    }

    // Permanently denied — offer to open app settings
    if (status == LocationPermission.deniedForever) {
      if (!mounted) return false;
      final open = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Location permission required'),
          content: const Text(
            'Location permission was permanently denied. To center the map on your position, please enable location permission in app settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Open settings'),
            ),
          ],
        ),
      );

      if (open == true) {
        await Geolocator.openAppSettings();
      }
      return false;
    }

    // Show rationale and ask user to allow permission
    if (!mounted) return false;
    final allow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Allow location access?'),
        content: const Text(
          'This app uses your device location to center the map on you and show nearby places. Do you want to allow access to your location?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Allow'),
          ),
        ],
      ),
    );

    if (allow != true) return false;

    status = await Geolocator.requestPermission();
    return status == LocationPermission.always ||
        status == LocationPermission.whileInUse;
  }
}
