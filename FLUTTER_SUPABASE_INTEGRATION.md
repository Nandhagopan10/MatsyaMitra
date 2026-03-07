# Flutter Supabase Integration Guide

Complete guide for integrating Supabase into the MatsyaMitra Flutter app with OTP authentication, offline caching, and realtime updates.

---

## 📁 Folder Structure

```
lib/
├── core/
│   └── config/
│       └── supabase_config.dart          ✅ Created
├── data/
│   ├── models/
│   │   ├── user_model.dart               ✅ Created
│   │   ├── zone_model.dart               ✅ Created
│   │   ├── prediction_model.dart         ✅ Created
│   │   └── catch_log_model.dart          ✅ Created
│   ├── repositories/
│   │   ├── auth_repository.dart          ✅ Created
│   │   ├── prediction_repository.dart    ✅ Created
│   │   ├── catch_log_repository.dart     ✅ Created
│   │   └── storage_repository.dart       ✅ Created
│   └── local/
│       └── cache_service.dart            ✅ Created
└── main.dart                              🔄 Update required
```

---

## 🚀 Setup

### 1. Add Dependencies

```yaml
# pubspec.yaml
dependencies:
  supabase_flutter: ^2.3.0
  shared_preferences: ^2.2.2
  image_picker: ^1.0.7
  uuid: ^4.3.3
  path: ^1.8.3
```

### 2. Initialize Supabase in main.dart

```dart
import 'package:flutter/material.dart';
import 'core/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  
  runApp(const MyApp());
}
```

---

## 🔐 Authentication Examples

### OTP Login Flow

```dart
import 'package:flutter/material.dart';
import '../data/repositories/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _authRepo = AuthRepository();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  
  bool _otpSent = false;
  bool _loading = false;
  
  /// Send OTP to email
  Future<void> _sendOTP() async {
    setState(() => _loading = true);
    
    try {
      final success = await _authRepo.sendOTP(
        email: _emailController.text.trim(),
      );
      
      if (success) {
        setState(() => _otpSent = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent to your email!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }
  
  /// Verify OTP and sign in
  Future<void> _verifyOTP() async {
    setState(() => _loading = true);
    
    try {
      final user = await _authRepo.verifyOTP(
        email: _emailController.text.trim(),
        token: _otpController.text.trim(),
      );
      
      // Navigate to home screen
      Navigator.of(context).pushReplacementNamed('/home');
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid OTP: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Email input
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'your@email.com',
              ),
              keyboardType: TextInputType.emailAddress,
              enabled: !_otpSent && !_loading,
            ),
            
            const SizedBox(height: 16),
            
            // OTP input (shown after OTP sent)
            if (_otpSent) ...[
              TextField(
                controller: _otpController,
                decoration: const InputDecoration(
                  labelText: 'OTP Code',
                  hintText: '123456',
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                enabled: !_loading,
              ),
              const SizedBox(height: 16),
            ],
            
            // Action button
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : (_otpSent ? _verifyOTP : _sendOTP),
              child: _loading
                  ? const CircularProgressIndicator()
                  : Text(_otpSent ? 'Verify OTP' : 'Send OTP'),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Check Auth State

```dart
import '../core/config/supabase_config.dart';

// Check if user is authenticated
if (SupabaseConfig.isAuthenticated) {
  print('User is logged in');
  print('User ID: ${SupabaseConfig.currentUserId}');
}

// Listen to auth state changes
SupabaseConfig.authStateChanges.listen((authState) {
  if (authState.event == AuthChangeEvent.signedIn) {
    print('User signed in');
  } else if (authState.event == AuthChangeEvent.signedOut) {
    print('User signed out');
  }
});
```

### Sign Out

```dart
final _authRepo = AuthRepository();

await _authRepo.signOut();
Navigator.of(context).pushReplacementNamed('/login');
```

---

## 📊 Fetch Predictions Example

### Get Today's Prediction

```dart
import '../data/repositories/prediction_repository.dart';

final _predictionRepo = PredictionRepository();

// Fetch prediction for a zone (uses cache if available)
final prediction = await _predictionRepo.getTodaysPrediction(
  zoneId: 'zone_123',
  useCache: true,
);

if (prediction != null) {
  print('Availability: ${prediction.availabilityLevel}');
  print('Probability: ${prediction.probabilityScore}');
  print('SST: ${prediction.sst}°C');
  print('Wind: ${prediction.windSpeed} km/h');
}
```

### Generate New Prediction

```dart
// Call Edge Function to generate prediction
final prediction = await _predictionRepo.generatePrediction(
  latitude: 13.0827,
  longitude: 80.2707,
);

print('New prediction generated!');
print('Zone ID: ${prediction.zoneId}');
print('Availability: ${prediction.availabilityLevel}');
```

### Realtime Prediction Updates

```dart
// Subscribe to prediction updates
_predictionRepo.subscribeToPredictions('zone_123').listen((prediction) {
  print('Prediction updated: ${prediction.availabilityLevel}');
  
  // Update UI
  setState(() {
    _currentPrediction = prediction;
  });
});
```

---

## 🎣 Insert Catch Log Example

### Log Catch with Photo

```dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../data/repositories/catch_log_repository.dart';

final _catchLogRepo = CatchLogRepository();
final _imagePicker = ImagePicker();

Future<void> logCatch() async {
  // Pick image
  final XFile? image = await _imagePicker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 1920,
    maxHeight: 1080,
    imageQuality: 85,
  );
  
  if (image == null) return;
  
  // Create catch log with photo
  final catchLog = await _catchLogRepo.createCatchLog(
    zoneId: 'zone_123',
    species: 'Tuna',
    weight: 5.5,
    notes: 'Caught at dawn',
    photoFile: File(image.path),
  );
  
  print('Catch logged: ${catchLog.id}');
  print('Photo URL: ${catchLog.photoUrl}');
}
```

### Get User's Catch History

```dart
// Fetch all catches for current user
final catches = await _catchLogRepo.getUserCatchLogs(
  limit: 50,
  offset: 0,
);

print('Total catches: ${catches.length}');

for (final catch_ in catches) {
  print('${catch_.species}: ${catch_.formattedWeight}');
}
```

### Get Catch Statistics

```dart
final stats = await _catchLogRepo.getUserStatistics();

print('Total catches: ${stats['total_catches']}');
print('Total weight: ${stats['total_weight']} kg');
print('Average weight: ${stats['average_weight']} kg');
print('Species: ${stats['species_count']}');
```

---

## 📸 Photo Upload Example

### Upload and Display Photo

```dart
import '../data/repositories/storage_repository.dart';

final _storageRepo = StorageRepository();

// Upload photo
final storagePath = await _storageRepo.uploadCatchPhoto(
  catchId: 'catch_123',
  imageFile: File('/path/to/image.jpg'),
);

if (storagePath != null) {
  // Get signed URL for display
  final photoUrl = await _storageRepo.getPhotoUrl(storagePath);
  
  // Display in Image widget
  Image.network(photoUrl!);
}
```

---

## 🔄 Realtime Updates Example

### Subscribe to Catch Logs

```dart
// Listen to realtime catch log updates
_catchLogRepo.subscribeToCatchLogs().listen((catches) {
  print('Catches updated: ${catches.length}');
  
  setState(() {
    _catches = catches;
  });
});
```

---

## 💾 Offline Support Example

### Cache Predictions

```dart
// Predictions are automatically cached when fetched
final prediction = await _predictionRepo.getTodaysPrediction(
  zoneId: 'zone_123',
  useCache: true, // Will use cache if available
);

// Cache is valid for 1 hour
// After expiry, fresh data is fetched
```

### Clear Cache

```dart
// Clear all cached predictions
await _predictionRepo.clearCache();
```

---

## 🎨 Complete Example Screen

### Prediction Display Screen

```dart
import 'package:flutter/material.dart';
import '../data/repositories/prediction_repository.dart';
import '../data/models/prediction_model.dart';

class PredictionScreen extends StatefulWidget {
  final String zoneId;
  
  const PredictionScreen({required this.zoneId});
  
  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  final _predictionRepo = PredictionRepository();
  PredictionModel? _prediction;
  bool _loading = true;
  
  @override
  void initState() {
    super.initState();
    _loadPrediction();
    _subscribeToUpdates();
  }
  
  Future<void> _loadPrediction() async {
    try {
      final prediction = await _predictionRepo.getTodaysPrediction(
        zoneId: widget.zoneId,
        useCache: true,
      );
      
      setState(() {
        _prediction = prediction;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  
  void _subscribeToUpdates() {
    _predictionRepo.subscribeToPredictions(widget.zoneId).listen((prediction) {
      setState(() => _prediction = prediction);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_prediction == null) {
      return const Center(child: Text('No prediction available'));
    }
    
    return Scaffold(
      appBar: AppBar(title: const Text('Fish Availability')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Availability level
            Text(
              _prediction!.availabilityLevel,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            // Probability score
            Text(
              'Confidence: ${(_prediction!.probabilityScore * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 18),
            ),
            
            const SizedBox(height: 24),
            
            // Environmental data
            _buildDataRow('SST', '${_prediction!.sst}°C'),
            _buildDataRow('Wind', '${_prediction!.windSpeed} km/h'),
            _buildDataRow('Pressure', '${_prediction!.pressure} hPa'),
            _buildDataRow('Tide', '${_prediction!.tide} m'),
            _buildDataRow('Moon', _prediction!.moonPhase),
            
            const SizedBox(height: 24),
            
            // Recommended time
            if (_prediction!.recommendedTimeWindow != null)
              Text(
                'Best time: ${_prediction!.recommendedTimeWindow}',
                style: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
```

---

## 🔒 Security Notes

1. **RLS Policies:** All database operations respect Row Level Security
2. **Authentication:** All operations require valid auth token
3. **Photo Access:** Users can only access their own photos
4. **API Keys:** Never hardcode keys, always load from env.json

---

## 🐛 Troubleshooting

### Supabase not initialized

```dart
// Make sure to call this in main.dart before runApp()
await SupabaseConfig.initialize();
```

### OTP not received

- Check email is valid
- Check spam folder
- Verify Supabase email settings in dashboard

### Cache not working

```dart
// Clear cache and try again
await _predictionRepo.clearCache();
```

### Photos not uploading

- Check user is authenticated
- Verify storage bucket exists
- Check RLS policies are applied

---

## 📚 Next Steps

1. ✅ Initialize Supabase in main.dart
2. ✅ Implement login screen with OTP
3. ✅ Fetch and display predictions
4. ✅ Implement catch logging with photos
5. ✅ Test offline mode
6. ✅ Test realtime updates

---

**Files Created:**
- [supabase_config.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/core/config/supabase_config.dart)
- [user_model.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/models/user_model.dart)
- [prediction_model.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/models/prediction_model.dart)
- [catch_log_model.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/models/catch_log_model.dart)
- [zone_model.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/models/zone_model.dart)
- [auth_repository.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/repositories/auth_repository.dart)
- [prediction_repository.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/repositories/prediction_repository.dart)
- [catch_log_repository.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/repositories/catch_log_repository.dart)
- [storage_repository.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/repositories/storage_repository.dart)
- [cache_service.dart](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/lib/data/local/cache_service.dart)

**Status:** ✅ Complete and Ready to Use
