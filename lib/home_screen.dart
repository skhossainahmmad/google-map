import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  final Location _location = Location(); // ✅ FIX: create Location instance

  bool? serviceEnabled;
  PermissionStatus? permissionStatus;
  LocationData? locationData;

  Future<void> getLocation() async {
    // Check if service is enabled
    serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled!) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled!) {
        return;
      }
    }

    // Check permission
    var permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    // Get current location
    locationData = await _location.getLocation();
    setState(() {});

    if (locationData != null) {
      print(
        "Latitude: ${locationData!.latitude}, Longitude: ${locationData!.longitude}",
      );

      // Move camera to user location
      final GoogleMapController mapController = await _controller.future;
      mapController.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(locationData!.latitude!, locationData!.longitude!),
        ),
      );
    }
  }

  final Set<Marker> marker = {};

  addMarkers() {
    setState(() {
      marker.add(
        Marker(
          markerId: MarkerId("current-location"),
          position: LatLng(
            locationData!.latitude!.toDouble(),
            locationData!.longitude!.toDouble(),
          ),

          icon: BitmapDescriptor.defaultMarker,
          infoWindow: InfoWindow(title: "SM Techonology"),
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: locationData != null
          ? GoogleMap(
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  locationData!.latitude!,
                  locationData!.longitude!,
                ),

                zoom: 14.4746,
              ),
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
                addMarkers();
              },

              markers: marker,
            )
          : Center(child: CircularProgressIndicator()),
    );
  }
}
