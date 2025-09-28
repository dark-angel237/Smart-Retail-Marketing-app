const express = require('express');
const cors = require('cors');
const app = express();
const PORT = process.env.PORT || 3000;


app.use(cors());
app.use((req, res, next) => {
  // Allow requests from any origin (for development)
  res.header('Access-Control-Allow-Origin', '*');
  
  // Allow specific HTTP methods
  res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  
  // Allow specific headers
  res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization');
  
  // Handle preflight requests
  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }
  
  next();
});
app.use(express.json());
let storesData = [
  {
    id: 1,
    name: "Njieforbi Bakery",
    address: "Street, 2 Great Soppo",
    latitude: 4.157975,
    longitude: 9.249029, 
    radius: 100, 
    category: "Bakery",
    phone: "+23769900659",
    hours: {
      weekdays: "8:00 AM - 10:00 PM",
      weekend: "9:00 AM - 11:00 PM"
    },
    
    promotions: [
      {
        id: 101,
        title: "20% Off Groceries",
        description: "Get 20% discount on all grocery items this week!",
        discount: 20,
        validUntil: "2025-10-01",
        category: "Groceries",
        terms: "Valid for purchases above 10,000 FCFA" 
      },
      {
        id: 102,
        title: "Buy 2 Get 1 Free",
        description: "Buy any 2 items and get the 3rd one free!",
        discount: null,
        validUntil: "2025-09-30",
        category: "General",
        terms: "Applicable on selected items only"
      }
    ]
  },
  {
    id: 2,
    name: "Digital Solutions",
    address: "Molyko, Buea",
    latitude: 4.163280,
    longitude: 9.243597,
    radius: 80,
    category: "Electronics",
    phone: "+237676080238",
    hours: {
      weekdays: "9:00 AM - 7:00 PM",
      weekend: "10:00 AM - 6:00 PM"
    },
    
    promotions: [
      {
        id: 201,
        title: "Smartphone Sale",
        description: "Up to 30% off on latest smartphones!",
        discount: 30,
        validUntil: "2025-09-25",
        category: "Phones",
        terms: "Limited stock available"
      }
    ]
  },
  {
    id: 3,
    name: "Fortune Shop",
    address: "789 Commercial Avenue, Buea",
    latitude: 4.159291,
    longitude: 9.240911,
    radius: 120,
    category: "Fashion",
    phone: "+237656089743",
    hours: {
      weekdays: "10:00 AM - 8:00 PM",
      weekend: "10:00 AM - 9:00 PM"
    },
    
    promotions: [
      {
        id: 301,
        title: "End of Season Sale",
        description: "Up to 50% off on all clothing items!",
        discount: 50,
        validUntil: "2025-10-15",
        category: "Clothing",
        terms: "No returns on sale items"
      },
      {
        id: 302,
        title: "Student Discount",
        description: "15% discount for university students with ID",
        discount: 15,
        validUntil: "2025-12-31",
        category: "Student Offer",
        terms: "Valid student ID required"
      }
    ]
  },
  {
    id: 4,
    name: "Organic Health Food Shop",
    address: "Clerk's Quater",
    latitude: 4.15605,
    longitude: 9.26353,
    radius: 90,
    category: "Food & Beverages",
    phone: "+237674448795",
    hours: {
      weekdays: "7:00 AM - 7:00 PM",
      weekend: "7:00 AM - 7:00 PM"
    },
    
    promotions: [
      {
        id: 401,
        title: "Fresh Produce Deal",
        description: "25% off on all fresh fruits and vegetables",
        discount: 25,
        validUntil: "2025-09-22",
        category: "Produce",
        terms: "Daily fresh items only"
      }
    ]
  }
];


function calculateDistance(lat1, lon1, lat2, lon2) {
  const R = 6371e3;
  const φ1 = lat1 * Math.PI/180;
  const φ2 = lat2 * Math.PI/180;
  const Δφ = (lat2-lat1) * Math.PI/180;
  const Δλ = (lon2-lon1) * Math.PI/180;

  const a = Math.sin(Δφ/2) * Math.sin(Δφ/2) +
          Math.cos(φ1) * Math.cos(φ2) *
          Math.sin(Δλ/2) * Math.sin(Δλ/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));

  return R * c; // Distance in meters
}

// Routes

// Health check endpoint
app.get('/', (req, res) => {
  res.json({ 
    message: 'Smart Retail Marketing API is running!',
    version: '1.0.0',
    endpoints: [
      'GET /stores - Get all stores',
      'GET /stores/:id - Get specific store',
      'GET /promotions - Get all promotions',
      'GET /nearby-stores - Get stores near location',
      'POST /promotions - Add new promotion (testing)',
      'PUT /promotions/:id - Update promotion (testing)',
      'DELETE /promotions/:id - Delete promotion (testing)'
    ]
  });
});

// Get all stores
app.get('/stores', (req, res) => {
  try {
    res.json({
      success: true,
      count: storesData.length,
      data: storesData
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching stores',
      error: error.message
    });
  }
});

// Get specific store by ID
app.get('/stores/:id', (req, res) => {
  try {
    const storeId = parseInt(req.params.id);
    const store = storesData.find(s => s.id === storeId);
    
    if (!store) {
      return res.status(404).json({
        success: false,
        message: 'Store not found'
      });
    }
    
    res.json({
      success: true,
      data: store
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching store',
      error: error.message
    });
  }
});

// Get all promotions from all stores
app.get('/promotions', (req, res) => {
  try {
    let allPromotions = [];
    
    storesData.forEach(store => {
      store.promotions.forEach(promotion => {
        allPromotions.push({
          ...promotion,
          storeId: store.id,
          storeName: store.name,
          storeAddress: store.address
        });
      });
    });
    
    res.json({
      success: true,
      count: allPromotions.length,
      data: allPromotions
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching promotions',
      error: error.message
    });
  }
});

// Get nearby stores based on user location
app.get('/nearby-stores', (req, res) => {
  try {
    const { latitude, longitude, radius = 1000 } = req.query;
    
    if (!latitude || !longitude) {
      return res.status(400).json({
        success: false,
        message: 'Latitude and longitude are required'
      });
    }
    
    const userLat = parseFloat(latitude);
    const userLon = parseFloat(longitude);
    const searchRadius = parseInt(radius);
    
    const nearbyStores = storesData.map(store => {
      const distance = calculateDistance(userLat, userLon, store.latitude, store.longitude);
      return {
        ...store,
        distance: Math.round(distance),
        isWithinGeofence: distance <= store.radius
      };
    }).filter(store => store.distance <= searchRadius)
      .sort((a, b) => a.distance - b.distance);
    
    res.json({
      success: true,
      userLocation: { latitude: userLat, longitude: userLon },
      searchRadius: searchRadius,
      count: nearbyStores.length,
      data: nearbyStores
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error finding nearby stores',
      error: error.message
    });
  }
});

// Check if user is within any geo-fence (for real-time checking)
app.get('/check-geofence', (req, res) => {
  try {
    const { latitude, longitude } = req.query;
    
    if (!latitude || !longitude) {
      return res.status(400).json({
        success: false,
        message: 'Latitude and longitude are required'
      });
    }
    
    const userLat = parseFloat(latitude);
    const userLon = parseFloat(longitude);
    
    const geofenceStores = storesData.filter(store => {
      const distance = calculateDistance(userLat, userLon, store.latitude, store.longitude);
      return distance <= store.radius;
    }).map(store => {
      const distance = calculateDistance(userLat, userLon, store.latitude, store.longitude);
      return {
        ...store,
        distance: Math.round(distance)
      };
    });
    
    res.json({
      success: true,
      withinGeofence: geofenceStores.length > 0,
      count: geofenceStores.length,
      data: geofenceStores
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error checking geofence',
      error: error.message
    });
  }
});

// Testing endpoints for promotions management

// Add new promotion to a store (for testing)
app.post('/promotions', (req, res) => {
  try {
    const { storeId, title, description, discount, validUntil, category, terms } = req.body;
    
    if (!storeId || !title || !description) {
      return res.status(400).json({
        success: false,
        message: 'storeId, title, and description are required'
      });
    }
    
    const store = storesData.find(s => s.id === parseInt(storeId));
    if (!store) {
      return res.status(404).json({
        success: false,
        message: 'Store not found'
      });
    }
    
    const newPromotion = {
      id: Date.now(), // Simple ID generation
      title,
      description,
      discount: discount || null,
      validUntil: validUntil || null,
      category: category || 'General',
      terms: terms || ''
    };
    
    store.promotions.push(newPromotion);
    
    res.status(201).json({
      success: true,
      message: 'Promotion added successfully',
      data: newPromotion
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error adding promotion',
      error: error.message
    });
  }
});

// Update promotion (for testing)
app.put('/promotions/:id', (req, res) => {
  try {
    const promotionId = parseInt(req.params.id);
    const updates = req.body;
    
    let promotionFound = false;
    
    storesData.forEach(store => {
      const promotionIndex = store.promotions.findIndex(p => p.id === promotionId);
      if (promotionIndex !== -1) {
        store.promotions[promotionIndex] = { ...store.promotions[promotionIndex], ...updates };
        promotionFound = true;
      }
    });
    
    if (!promotionFound) {
      return res.status(404).json({
        success: false,
        message: 'Promotion not found'
      });
    }
    
    res.json({
      success: true,
      message: 'Promotion updated successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating promotion',
      error: error.message
    });
  }
});

// Delete promotion (for testing)
app.delete('/promotions/:id', (req, res) => {
  try {
    const promotionId = parseInt(req.params.id);
    let promotionFound = false;
    
    storesData.forEach(store => {
      const promotionIndex = store.promotions.findIndex(p => p.id === promotionId);
      if (promotionIndex !== -1) {
        store.promotions.splice(promotionIndex, 1);
        promotionFound = true;
      }
    });
    
    if (!promotionFound) {
      return res.status(404).json({
        success: false,
        message: 'Promotion not found'
      });
    }
    
    res.json({
      success: true,
      message: 'Promotion deleted successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error deleting promotion',
      error: error.message
    });
  }
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'development' ? err.message : 'Internal server error'
  });
});

// Handle 404
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(` Smart Retail Marketing API server running on port ${PORT}`);
  console.log(`Server URL: http://localhost:${PORT}`);
  console.log(` API Documentation: http://localhost:${PORT}`);
  console.log(`Accessible via: http://192.168.43.22:${PORT}`);
  console.log(` Sample stores loaded: ${storesData.length}`);
});