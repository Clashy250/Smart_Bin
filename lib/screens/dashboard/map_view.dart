import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smart_bin1/models/thingspeak_feed.dart';

class MapViewPage extends StatefulWidget {
  final LatLng? initialLocation;
  final String title;
  final Future<List<ThingSpeakFeed>>? bins;

  const MapViewPage({
    super.key,
    this.initialLocation,
    this.bins,
    this.title = 'Map View',
  }) : assert(initialLocation != null || bins != null);

  @override
  State<MapViewPage> createState() => _MapViewPageState();
}

class _MapViewPageState extends State<MapViewPage> {
  final Completer<GoogleMapController> _controller = Completer();
  Set<Marker> _markers = {};
  LatLng _center = const LatLng(0, 0);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    if (widget.bins != null) {
      final bins = await widget.bins!;
      final validBins = bins.where((feed) {
        final lat = double.tryParse(feed.field4 ?? '');
        final lng = double.tryParse(feed.field5 ?? '');
        return lat != null && lng != null && lat != 0.0 && lng != 0.0;
      }).toList();

      if (validBins.isNotEmpty) {
        final markers = <Marker>{};
        for (final feed in validBins) {
          final lat = double.parse(feed.field4!);
          final lng = double.parse(feed.field5!);
          final level = double.parse(feed.field2 ?? '0');
          final collected = double.parse(feed.field3 ?? '0');

          // Reverse-geocode to get a human-friendly location name. This may fail
          // if no network/geocoding service is available; fall back to the bin id.
          String locationName = feed.field1 ?? 'Unknown Bin';
          try {
            final placemarks = await placemarkFromCoordinates(lat, lng);
            if (placemarks.isNotEmpty) {
              final p = placemarks.first;
              // Build a short, friendly name: locality/subLocality or name
              locationName = p.locality ?? p.subLocality ?? p.name ?? locationName;
            }
          } catch (_) {
            // ignore and keep feed.field1 as locationName
          }

          final marker = Marker(
            markerId: MarkerId(locationName + '-${lat.toStringAsFixed(5)}-${lng.toStringAsFixed(5)}'),
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(
              title: locationName,
              snippet:
                  'Level: ${level.toStringAsFixed(1)}% • Collected: ${collected.toStringAsFixed(2)} kg',
            ),
            // Use a colored default marker to indicate bin fill level.
            icon: BitmapDescriptor.defaultMarkerWithHue(
              level > 80
                  ? BitmapDescriptor.hueRed
                  : level > 50
                      ? BitmapDescriptor.hueYellow
                      : BitmapDescriptor.hueGreen,
            ),
          );
          markers.add(marker);
        }

        _markers = markers;
        // Recalculate center point from all markers

        // Calculate center point from all markers
        final lats = _markers.map((m) => m.position.latitude);
        final lngs = _markers.map((m) => m.position.longitude);
        _center = LatLng(
          lats.reduce((a, b) => a + b) / _markers.length,
          lngs.reduce((a, b) => a + b) / _markers.length,
        );
      }
    } else if (widget.initialLocation != null) {
      _markers = {
        Marker(
          markerId: MarkerId(
            'bin-${widget.initialLocation!.latitude}-${widget.initialLocation!.longitude}',
          ),
          position: widget.initialLocation!,
          infoWindow: InfoWindow(
            title: widget.title,
            snippet: 'SmartBin location',
          ),
        ),
      };
      _center = widget.initialLocation!;
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _goToInitialLocation() async {
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _center, zoom: widget.bins != null ? 14 : 17),
      ),
    );
  }

  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 15,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.green.shade600,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getUserLocation,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _center,
                zoom: widget.bins != null ? 14 : 17,
              ),
              markers: _markers,
              onMapCreated: (GoogleMapController controller) {
                if (!_controller.isCompleted) _controller.complete(controller);
              },
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
              zoomControlsEnabled: true,
              mapToolbarEnabled: true,
              compassEnabled: true,
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToInitialLocation,
        backgroundColor: Colors.green,
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }
}
