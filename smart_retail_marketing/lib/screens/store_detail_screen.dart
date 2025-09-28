import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/store.dart';
import '../services/geofence_service.dart';
import '../services/notification_service.dart';

class StoreDetailScreen extends StatelessWidget {
  final Store store;

  const StoreDetailScreen({super.key, required this.store});

  // Safe method to get promotion discount
  String _getPromotionDiscount(dynamic promotion) {
    if (promotion is Map<String, dynamic>) {
      final discount = promotion['discount'];
      if (discount != null) {
        return '$discount% OFF';
      }
    }
    return 'Special Offer';
  }

  // Safe method to get promotion validity
  String _getPromotionValidUntil(dynamic promotion) {
    if (promotion is Map<String, dynamic>) {
      final validUntil = promotion['validUntil'];
      if (validUntil != null) {
        return 'Valid until: $validUntil';
      }
    }
    return 'Limited time offer';
  }

  Widget _buildPromotionCard(dynamic promotion, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 300, // Fixed width for grid consistency
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Discount Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange[400]!, Colors.orange[600]!],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getPromotionDiscount(promotion),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Promotion Title
              Text(
                store.getPromotionTitle(index),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Promotion Description
              Expanded(
                child: Text(
                  store.getPromotionDescription(index),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 12),

              // Validity and Terms
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getPromotionValidUntil(promotion),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (promotion is Map<String, dynamic> && promotion['terms'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        promotion['terms'].toString(),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStoreColor() {
    switch (store.category.toLowerCase()) {
      case 'bakery': return const Color(0xFFFF6B35);
      case 'electronics': return const Color(0xFF2E86AB);
      case 'fashion': return const Color(0xFFA23B72);
      case 'food & beverages': return const Color(0xFF18A999);
      default: return const Color(0xFF6C63FF);
    }
  }

  Future<void> _enableGeofenceAlerts(BuildContext context) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enable Geofence Alerts?'),
        content: Text('Receive notifications when you approach ${store.name}?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Enable'),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await NotificationService.showGeofenceNotification(
        store.name,
        store.firstPromotion,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Alerts enabled for ${store.name} 🎯'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeColor = _getStoreColor();

    return Scaffold(
      appBar: AppBar(
        title: Text(store.name),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200), // Max width for web
            child: Column(
              children: [
                // Store Header Card
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: storeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            _getStoreIcon(store.category),
                            color: storeColor,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          store.name,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          store.category,
                          style: TextStyle(
                            fontSize: 16,
                            color: storeColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          store.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Store Information Grid
                const Text(
                  'Store Information',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),

                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = constraints.maxWidth > 600 ? 2 : 1;
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: crossAxisCount == 1 ? 4 : 3,
                      children: [
                        _buildInfoCard(Icons.phone, 'Contact', store.phone, Colors.blue),
                        _buildInfoCard(Icons.schedule, 'Weekdays', store.hours['weekdays'] ?? 'Not specified', Colors.green),
                        _buildInfoCard(Icons.weekend, 'Weekend', store.hours['weekend'] ?? 'Not specified', Colors.orange),
                        _buildInfoCard(Icons.my_location, 'Geofence Radius', '${store.geoFenceRadius.toInt()} meters', Colors.purple),
                        _buildDistanceInfoCard(),
                        _buildStatusCard(),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 40),

                // Promotions Section
                const Text(
                  'Current Promotions',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Special offers available at this store',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),

                if (store.promotions.isEmpty)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(Icons.local_offer, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          const Text(
                            'No current promotions',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 220, // Fixed height for horizontal scrolling
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: List.generate(store.promotions.length, (index) {
                        return _buildPromotionCard(store.promotions[index], index);
                      }),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _enableGeofenceAlerts(context),
        icon: const Icon(Icons.notifications_active),
        label: const Text('Enable Geofence Alerts'),
        backgroundColor: storeColor,
      ),
    );
  }

  Widget _buildDistanceInfoCard() {
    return FutureBuilder<Position?>(
      future: GeofenceService.getCurrentPosition(),
      builder: (context, snapshot) {
        String distanceText = 'Calculating...';
        Color color = Colors.grey;

        if (snapshot.hasData && snapshot.data != null) {
          double distance = GeofenceService.calculateDistance(
            snapshot.data!.latitude,
            snapshot.data!.longitude,
            store.latitude,
            store.longitude,
          );
          distanceText = '${distance.round()} meters away';
          color = distance <= store.geoFenceRadius ? Colors.green : Colors.blue;
        }

        return _buildInfoCard(Icons.near_me, 'Distance', distanceText, color);
      },
    );
  }

  Widget _buildStatusCard() {
    return FutureBuilder<Position?>(
      future: GeofenceService.getCurrentPosition(),
      builder: (context, snapshot) {
        String statusText = 'Checking...';
        Color color = Colors.grey;
        IconData icon = Icons.location_searching;

        if (snapshot.hasData && snapshot.data != null) {
          double distance = GeofenceService.calculateDistance(
            snapshot.data!.latitude,
            snapshot.data!.longitude,
            store.latitude,
            store.longitude,
          );

          if (distance <= store.geoFenceRadius) {
            statusText = 'Inside Geofence 🎯';
            color = Colors.green;
            icon = Icons.location_on;
          } else {
            statusText = 'Outside Geofence';
            color = Colors.blue;
            icon = Icons.location_off;
          }
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Geofence Status',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
}