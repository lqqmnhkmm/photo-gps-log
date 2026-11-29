import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const PhotoGPSLogger());
}

class PhotoGPSLogger extends StatelessWidget {
  const PhotoGPSLogger({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Photo GPS Logger',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  String? _imagePath;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedImagePath = prefs.getString('imagePath');
    final savedLatitude = prefs.getDouble('latitude');
    final savedLongitude = prefs.getDouble('longitude');

    if (!mounted) return;

    setState(() {
      _imagePath = savedImagePath;
      _latitude = savedLatitude;
      _longitude = savedLongitude;
    });
  }

  Future<void> _takePhoto() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Take Photo button pressed')),
    );

    final XFile? photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );

    if (photo == null) return;

    setState(() {
      _imagePath = photo.path;
    });
  }

  Future<void> _getGPSLocation() async {
    bool serviceEnabled =
    await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enable GPS on your device.'),
        ),
      );
      return;
    }

    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permission was denied.'),
        ),
      );
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location permission is permanently denied. '
                'Please enable it in Settings.',
          ),
        ),
      );
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'GPS captured: ${position.latitude}, '
                '${position.longitude}',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('GPS error: $e')),
      );
    }
  }

  Future<void> _saveData() async {
    if (_imagePath == null ||
        _latitude == null ||
        _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take a photo and get GPS location first.'),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('imagePath', _imagePath!);
    await prefs.setDouble('latitude', _latitude!);
    await prefs.setDouble('longitude', _longitude!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo and GPS location saved successfully!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo GPS Logger'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const Text(
              'Welcome!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Capture a photo and save your GPS location.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue),
              ),

              child: _imagePath != null
                  ? Image.file(
                File(_imagePath!),
                fit: BoxFit.cover,
              )
                  : Image.network(
                'https://picsum.photos/600/400',
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Icon(Icons.location_on, color: Colors.red),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _latitude == null || _longitude == null
                        ? 'GPS location: Not captured yet'
                        : 'GPS location: ${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: _getGPSLocation,
              icon: const Icon(Icons.location_on),
              label: const Text('Get GPS Location'),
            ),

            const SizedBox(height: 10),


            ElevatedButton.icon(
              onPressed: _saveData,
              icon: const Icon(Icons.save),
              label: const Text('Save Photo and Location'),
            ),
          ],
        ),
      ),
    );
  }
}