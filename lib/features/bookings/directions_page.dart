import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class DirectionsPage extends StatefulWidget {
  const DirectionsPage({super.key});

  @override
  State<DirectionsPage> createState() => _DirectionsPageState();
}

class _DirectionsPageState extends State<DirectionsPage> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng _center = const LatLng(6.6000, 16.4333);
  Marker? _userMarker;
  Marker? _destMarker;
  Polyline? _route;
  StreamSubscription<Position>? _posSub;
  bool _follow = true;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    final pos = await Geolocator.getCurrentPosition();
    _updateUserPosition(pos, moveCamera: true);
    // Use default stream settings to remain compatible across geolocator versions.
    _posSub = Geolocator.getPositionStream().listen(_updateUserPosition);
  }

  void _updateUserPosition(Position pos, {bool moveCamera = false}) async {
    final latlng = LatLng(pos.latitude, pos.longitude);
    setState(() {
      _userMarker = Marker(
        markerId: const MarkerId('user'),
        position: latlng,
        infoWindow: const InfoWindow(title: 'You'),
      );
      _center = latlng;
      if (_destMarker != null) {
        _route = Polyline(
          polylineId: const PolylineId('route'),
          points: [latlng, _destMarker!.position],
          color: Colors.blue,
          width: 5,
        );
      }
    });
    if (moveCamera && _follow) {
      final ctr = await _controller.future;
      ctr.animateCamera(CameraUpdate.newLatLng(latlng));
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    super.dispose();
  }

  void _onMapLongPress(LatLng pos) {
    setState(() {
      _destMarker = Marker(
        markerId: const MarkerId('dest'),
        position: pos,
        infoWindow: const InfoWindow(title: 'Destination'),
      );
      if (_userMarker != null) {
        _route = Polyline(
          polylineId: const PolylineId('route'),
          points: [_userMarker!.position, pos],
          color: Colors.blue,
          width: 5,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{
      if (_userMarker != null) _userMarker!,
      if (_destMarker != null) _destMarker!,
    };
    final polylines = <Polyline>{if (_route != null) _route!};

    return Scaffold(
      appBar: AppBar(title: const Text('Live Directions')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: _center, zoom: 14),
        onMapCreated: (controller) => _controller.complete(controller),
        markers: markers,
        polylines: polylines,
        onLongPress: _onMapLongPress,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            icon: Icon(
              _follow ? Icons.location_searching : Icons.location_disabled,
            ),
            label: Text(_follow ? 'Follow' : 'Free'),
            onPressed: () => setState(() => _follow = !_follow),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            child: const Icon(Icons.my_location),
            onPressed: () async {
              final pos = await Geolocator.getCurrentPosition();
              _updateUserPosition(pos, moveCamera: true);
            },
          ),
        ],
      ),
    );
  }
}
