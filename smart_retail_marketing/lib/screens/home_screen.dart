import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../services/geofence_service.dart';
import '../models/store.dart';
import 'store_detail_screen.dart';
import 'nearby_stores_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Store> stores = [];
  bool isLoading = true;
  String errorMessage = '';
  Position? currentPosition;
  bool isMonitoring = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _loadStores();
    await _getCurrentLocation();
  }

  Future<void> _loadStores() async {
    try {
      final storesData = await ApiService.getStores();
      setState(() {
        stores = storesData.map((json) => Store.fromJson(json)).toList();
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load stores: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      currentPosition = await GeofenceService.getCurrentPosition();
      setState(() {});
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _toggleGeofenceMonitoring() {
    setState(() {
      isMonitoring = !isMonitoring;
    });

    if (isMonitoring) {
      GeofenceService.startGeofenceMonitoring(stores);
      _showSnackBar('Geofence monitoring started 🎯');
    } else {
      GeofenceService.stopGeofenceMonitoring();
      _showSnackBar('Geofence monitoring stopped');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildStoreCard(Store store) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoreDetailScreen(store: store),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getStoreColor(store.category),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getStoreIcon(store.category),
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.firstPromotion,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${store.geoFenceRadius.toInt()}m • ${store.category}',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStoreColor(String category) {
    switch (category.toLowerCase()) {
      case 'bakery': return const Color(0xFFFF6B35); // Orange
      case 'electronics': return const Color(0xFF2E86AB); // Blue
      case 'fashion': return const Color(0xFFA23B72); // Pink
      case 'food & beverages': return const Color(0xFF18A999); // Teal
      default: return const Color(0xFF6C63FF); // Purple
    }
  }

  IconData _getStoreIcon(String category) {
    switch (category.toLowerCase()) {
      case 'bakery': return Icons.bakery_dining;
      case 'electronics': return Icons.computer;
      case 'fashion': return Icons.shopping_bag;
      case 'food & beverages': return Icons.restaurant;
      default: return Icons.store_mall_directory;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Retail Stores'),
        actions: [
          IconButton(
            icon: Icon(isMonitoring ? Icons.location_on : Icons.location_off),
            onPressed: _toggleGeofenceMonitoring,
            tooltip: isMonitoring ? 'Stop Monitoring' : 'Start Monitoring',
          ),
          IconButton(
            icon: const Icon(Icons.near_me),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NearbyStoresScreen(stores: stores),
                ),
              );
            },
            tooltip: 'Nearby Stores',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeApp,
          ),
        ],
      ),
      body: isLoading
          ? _buildLoadingState()
          : errorMessage.isNotEmpty
          ? _buildErrorState()
          : _buildContent(),
      floatingActionButton: currentPosition != null
          ? FloatingActionButton(
        onPressed: _getCurrentLocation,
        child: const Icon(Icons.my_location),
        tooltip: 'Current Location',
      )
          : null,
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        const SizedBox(height: 50),
        SpinKitFadingCircle(
          color: Colors.blue[600],
          size: 50.0,
        ),
        const SizedBox(height: 20),
        Text(
          'Loading Stores...',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 30),
        // Grid-style loading skeleton
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: 4, // Show 4 loading cards
              itemBuilder: (context, index) {
                return _buildLoadingCard();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 16,
              color: Colors.grey[200],
              margin: const EdgeInsets.only(bottom: 8),
            ),
            Container(
              width: double.infinity,
              height: 12,
              color: Colors.grey[200],
              margin: const EdgeInsets.only(bottom: 4),
            ),
            Container(
              width: 60,
              height: 12,
              color: Colors.grey[200],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 20),
          Text(
            'Error Loading Data',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[800],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _initializeApp,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        // Status bar
        Container(
          padding: const EdgeInsets.all(12),
          color: isMonitoring ? Colors.green[50] : Colors.grey[100],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isMonitoring ? Icons.notifications_active : Icons.notifications_off,
                color: isMonitoring ? Colors.green : Colors.grey,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                isMonitoring
                    ? 'Geofence monitoring active 🎯'
                    : 'Geofence monitoring inactive',
                style: TextStyle(
                  color: isMonitoring ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text(
                'Nearby Stores',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Discover amazing promotions near you',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Stores Grid
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: stores.isEmpty
                ? _buildEmptyState()
                : _buildStoresGrid(),
          ),
        ),
      ],
    );
  }

// New method to build the grid layout
  Widget _buildStoresGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust columns based on screen width
        int crossAxisCount = 2;
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 4; // Large screens
        } else if (constraints.maxWidth > 800) {
          crossAxisCount = 3; // Medium screens
        } else if (constraints.maxWidth > 600) {
          crossAxisCount = 2; // Small screens
        } else {
          crossAxisCount = 1; // Very small screens
        }

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: _getChildAspectRatio(crossAxisCount),
          ),
          itemCount: stores.length,
          itemBuilder: (context, index) {
            return _buildStoreGridCard(stores[index]);
          },
        );
      },
    );
  }

  double _getChildAspectRatio(int crossAxisCount) {
    switch (crossAxisCount) {
      case 1: return 1.6; // Taller cards for single column
      case 2: return 0.85; // Square-ish cards
      case 3: return 0.9; // Slightly wider
      case 4: return 1.0; // More square
      default: return 0.85;
    }
  }

// New method to build grid cards
  Widget _buildStoreGridCard(Store store) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoreDetailScreen(store: store),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Store Icon Container
              Container(
                width: double.infinity,
                height: 80,
                decoration: BoxDecoration(
                  color: _getStoreColor(store.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getStoreIcon(store.category),
                  color: _getStoreColor(store.category),
                  size: 40,
                ),
              ),

              const SizedBox(height: 12),

              // Store Name
              Text(
                store.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Promotion
              Expanded(
                child: Text(
                  store.firstPromotion,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 8),

              // Category and Distance
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStoreColor(store.category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      store.category,
                      style: TextStyle(
                        fontSize: 10,
                        color: _getStoreColor(store.category),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.location_on, size: 12, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${store.geoFenceRadius.toInt()}m',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_mall_directory, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'No Stores Available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}