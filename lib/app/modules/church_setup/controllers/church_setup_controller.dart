import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../routes/app_routes.dart';

class ChurchSetupController extends GetxController {
  // Form fields
  final churchNameController = TextEditingController();
  final searchController = TextEditingController();
  final Rx<File?> selectedLogo = Rx<File?>(null);

  // Map related
  final Rx<LatLng?> selectedLocation = Rx<LatLng?>(null);
  final Rx<LatLng> initialLocation = const LatLng(3.8480, 11.5021).obs; // Yaoundé, Cameroon
  GoogleMapController? mapController;
  final Rx<Set<Marker>> markers = Rx<Set<Marker>>({});
  final RxString selectedAddress = ''.obs;

  // Search
  final RxBool isSearching = false.obs;
  final RxList<PlaceSuggestion> searchResults = <PlaceSuggestion>[].obs;
  Timer? _debounce;
  final Dio _dio = Dio();

  // Validation
  final RxBool isNameValid = false.obs;
  final RxBool canContinue = false.obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    churchNameController.addListener(_validateForm);
    _getCurrentLocation();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    churchNameController.dispose();
    searchController.dispose();
    mapController?.dispose();
    super.onClose();
  }

  // Get current location
  Future<void> _getCurrentLocation() async {
    try {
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

      Position position = await Geolocator.getCurrentPosition();
      initialLocation.value = LatLng(position.latitude, position.longitude);

      // Move camera to current location if map is initialized
      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLng(initialLocation.value),
        );
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  // Map camera created
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    // Center on initial location
    Future.delayed(const Duration(milliseconds: 500), () {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(initialLocation.value, 14),
      );
    });
  }

  // Handle map tap to select location
  void onMapTap(LatLng location) {
    selectedLocation.value = location;
    _updateMarker(location);
    _getAddressFromLatLng(location);
    _validateForm();
  }

  // Update marker on map
  void _updateMarker(LatLng location) {
    debugPrint('Creating marker at: ${location.latitude}, ${location.longitude}');

    final newMarker = Marker(
      markerId: const MarkerId('church_location'),
      position: location,
      infoWindow: InfoWindow(
        title: 'Emplacement de l\'église',
        snippet: selectedAddress.value.isNotEmpty ? selectedAddress.value : null,
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    );

    markers.value = {newMarker};
    debugPrint('Marker created. Total markers: ${markers.value.length}');
  }

  // Get address from coordinates using Nominatim reverse geocoding
  Future<void> _getAddressFromLatLng(LatLng location) async {
    try {
      debugPrint('Reverse geocoding: ${location.latitude}, ${location.longitude}');

      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'lat': location.latitude,
          'lon': location.longitude,
          'format': 'json',
          'addressdetails': 1,
          'accept-language': 'fr',
        },
        options: Options(
          headers: {
            'User-Agent': 'ChristLumenApp/1.0',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final displayName = response.data['display_name'];
        if (displayName != null) {
          selectedAddress.value = displayName;
          debugPrint('Address found: $displayName');
          // Update marker with address
          _updateMarker(location);
        }
      }
    } catch (e) {
      debugPrint('Error getting address from Nominatim: $e');
      // Fallback to coordinates only
      selectedAddress.value = '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}';
    }
  }

  // Search for a place with autocomplete
  void onSearchChanged(String query) {
    // Cancel previous debounce
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }

    // Debounce search by 500ms
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchPlaceSuggestions(query);
    });
  }

  // Fetch place suggestions from OSM Nominatim API
  Future<void> _fetchPlaceSuggestions(String query) async {
    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }

    try {
      isSearching.value = true;
      debugPrint('Fetching Nominatim suggestions for: $query');

      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': query,
          'format': 'json',
          'addressdetails': 1,
          'limit': 5,
          'countrycodes': 'cm', // Cameroon - change if needed
          'accept-language': 'fr',
        },
        options: Options(
          headers: {
            'User-Agent': 'ChristLumenApp/1.0', // Required by Nominatim
          },
        ),
      );

      if (response.statusCode == 200) {
        final results = response.data as List;
        debugPrint('Found ${results.length} Nominatim suggestions');

        searchResults.value = results
            .map((r) => PlaceSuggestion(
                  placeId: r['place_id'].toString(),
                  description: r['display_name'] ?? 'Lieu inconnu',
                  latitude: double.tryParse(r['lat'].toString()) ?? 0.0,
                  longitude: double.tryParse(r['lon'].toString()) ?? 0.0,
                ))
            .toList();
      } else {
        debugPrint('Nominatim Error: ${response.statusCode}');
        searchResults.clear();
      }
    } catch (e) {
      debugPrint('Error fetching Nominatim suggestions: $e');
      searchResults.clear();
    } finally {
      isSearching.value = false;
    }
  }

  // Select a search result from Nominatim
  Future<void> selectSearchResult(PlaceSuggestion suggestion) async {
    try {
      debugPrint('Selecting Nominatim result: ${suggestion.description}');

      // Nominatim already provides coordinates, no need for a second API call
      final latLng = LatLng(suggestion.latitude, suggestion.longitude);

      selectedLocation.value = latLng;
      selectedAddress.value = suggestion.description;
      _updateMarker(latLng);
      _validateForm();

      // Move camera to selected location
      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(latLng, 15),
        );
      }

      // Clear search
      searchController.clear();
      searchResults.clear();

      Get.snackbar(
        'Lieu sélectionné',
        suggestion.description,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Error selecting place: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de sélectionner ce lieu',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  // Go to my current location
  Future<void> goToMyLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      final myLocation = LatLng(position.latitude, position.longitude);

      // Update selected location
      selectedLocation.value = myLocation;
      _updateMarker(myLocation);
      _getAddressFromLatLng(myLocation);
      _validateForm();

      // Move camera
      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(myLocation, 15),
        );
      }

      Get.snackbar(
        'Position actuelle',
        'Centrée sur votre position',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'obtenir votre position',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  // Pick logo image
  Future<void> pickLogo() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        selectedLogo.value = File(image.path);
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de sélectionner l\'image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  // Remove logo
  void removeLogo() {
    selectedLogo.value = null;
  }

  // Validate form
  void _validateForm() {
    isNameValid.value = churchNameController.text.trim().isNotEmpty;
    canContinue.value = isNameValid.value && selectedLocation.value != null;
  }

  // Continue to next step
  void continueToThemeSelection() {
    if (!canContinue.value) {
      Get.snackbar(
        'Champs requis',
        'Veuillez renseigner le nom de l\'église et choisir son emplacement',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
      return;
    }

    // TODO: Save church data to storage or API
    debugPrint('Church Name: ${churchNameController.text}');
    debugPrint('Church Location: ${selectedLocation.value}');
    debugPrint('Church Address: ${selectedAddress.value}');
    debugPrint('Has Logo: ${selectedLogo.value != null}');

    // Navigate to theme selection (Step 2)
    Get.toNamed(AppRoutes.themeSelection);
  }
}

// Model for place suggestions from Nominatim
class PlaceSuggestion {
  final String placeId;
  final String description;
  final double latitude;
  final double longitude;

  PlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.latitude,
    required this.longitude,
  });
}
