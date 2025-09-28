import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/store.dart';
import '../services/geofence_service.dart';
import 'store_detail_screen.dart';

class NearbyStoresScreen extends StatefulWidget {
  final List<Store> stores;

  const NearbyStoresScreen({super.key, required this.stores});

  @override
  State<NearbyStoresScreen> createState() => _NearbyStoresScreenState();
}

class _NearbyStoresScreenState extends State<NearbyStoresScreen> {
  List<Store> nearbyStores = [];
  bool isLoading = true;
  Position? currentPosition;

  @override
  void initState() {
    super.initState();
    _loadNearbyStores();
  }

  Future<void> _loadNearbyStores() async {
    try {
      currentPosition = await GeofenceService.getCurrentPosition();
      if (currentPosition != null) {
        nearbyStores = await GeofenceService.getNearbyStores(widget.stores, 1000); // 1km radius
      }
    } catch (e) {
      print('Error loading nearby stores: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget _buildStoreItem(Store store) {
    double distance = GeofenceService.calculateDistance(
      currentPosition!.latitude,
      currentPosition!.longitude,
      store.latitude,
      store.longitude,
    );

    return ListTile(
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.store, color: Colors.blue[600]),
      ),
      title: Text(store.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(store.firstPromotion),
          const SizedBox(height: 4),
          Text('${distance.round()}m away • ${store.category}'),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StoreDetailScreen(store: store),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Stores'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : currentPosition == null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: Colors.grey),
            const SizedBox(height: 20),
            const Text('Location access required'),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loadNearbyStores,
              child: const Text('Enable Location'),
            ),
          ],
        ),
      )
          : nearbyStores.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store_mall_directory, size: 64, color: Colors.grey),
            const SizedBox(height: 20),
            const Text('No nearby stores found'),
            const SizedBox(height: 10),
            Text('Stores within 1km radius', style: TextStyle(color: Colors.grey)),
          ],
        ),
      )
          : ListView.builder(
        itemCount: nearbyStores.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: _buildStoreItem(nearbyStores[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadNearbyStores,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}