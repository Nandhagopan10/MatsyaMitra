import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class CatchEntryFormWidget extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;

  const CatchEntryFormWidget({super.key, required this.onSubmit});

  @override
  State<CatchEntryFormWidget> createState() => _CatchEntryFormWidgetState();
}

class _CatchEntryFormWidgetState extends State<CatchEntryFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _depthController = TextEditingController();

  String? _selectedSpecies;
  String? _selectedBait;
  DateTime _selectedTime = DateTime.now();
  XFile? _capturedImage;
  bool _isSubmitting = false;

  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _showCamera = false;

  final List<Map<String, String>> _speciesList = [
    {"english": "Mackerel", "malayalam": "അയല"},
    {"english": "Sardine", "malayalam": "മത്തി"},
    {"english": "Tuna", "malayalam": "ചൂര"},
    {"english": "Seer Fish", "malayalam": "നെയ്മീൻ"},
    {"english": "Pomfret", "malayalam": "ആവോലി"},
    {"english": "Kingfish", "malayalam": "നെയ്മീൻ"},
    {"english": "Anchovy", "malayalam": "കൊഴുവ"},
    {"english": "Prawn", "malayalam": "ചെമ്മീൻ"},
  ];

  final List<String> _baitTypes = [
    "Small fish",
    "Plankton net",
    "Live bait",
    "Artificial lure",
    "Squid",
    "Shrimp",
    "Worms",
  ];

  @override
  void dispose() {
    _weightController.dispose();
    _depthController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _initializeCamera() async {
    try {
      final hasPermission = await _requestCameraPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Camera permission denied'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No camera available'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first,
            )
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first,
            );

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
      );

      await _cameraController!.initialize();

      try {
        await _cameraController!.setFocusMode(FocusMode.auto);
      } catch (e) {}

      if (!kIsWeb) {
        try {
          await _cameraController!.setFlashMode(FlashMode.auto);
        } catch (e) {}
      }

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to initialize camera'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final XFile photo = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = photo;
        _showCamera = false;
      });
      _cameraController?.dispose();
      _cameraController = null;
      _isCameraInitialized = false;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to capture photo'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() {
          _capturedImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to pick image'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showPhotoOptions() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'camera_alt',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text('Take Photo', style: theme.textTheme.titleMedium),
                onTap: () async {
                  Navigator.pop(context);
                  setState(() {
                    _showCamera = true;
                  });
                  await _initializeCamera();
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'photo_library',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text(
                  'Choose from Gallery',
                  style: theme.textTheme.titleMedium,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedTime),
      );

      if (pickedTime != null && mounted) {
        setState(() {
          _selectedTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      if (_selectedSpecies == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please select a species'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }

      if (_selectedBait == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please select bait type'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }

      setState(() {
        _isSubmitting = true;
      });

      final selectedSpeciesData = _speciesList.firstWhere(
        (species) => species["english"] == _selectedSpecies,
      );

      final catchData = {
        "species": _selectedSpecies,
        "speciesMalayalam": selectedSpeciesData["malayalam"],
        "weight": double.parse(_weightController.text),
        "time": _selectedTime,
        "bait": _selectedBait,
        "depth": double.parse(_depthController.text),
        "location": {"lat": 8.3833, "lng": 76.9833},
        "locationName": "Current Location",
        "photo":
            _capturedImage?.path ??
            "https://images.unsplash.com/photo-1544943910-4c1dc44aab44?w=800",
        "semanticLabel": "Catch photo",
        "zone": "High",
        "fuelUsed": 8.0,
      };

      Future.delayed(const Duration(milliseconds: 500), () {
        widget.onSubmit(catchData);
        _resetForm();
        setState(() {
          _isSubmitting = false;
        });
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _weightController.clear();
    _depthController.clear();
    setState(() {
      _selectedSpecies = null;
      _selectedBait = null;
      _selectedTime = DateTime.now();
      _capturedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_showCamera && _isCameraInitialized && _cameraController != null) {
      return Stack(
        children: [
          CameraPreview(_cameraController!),
          Positioned(
            bottom: 4.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: 'cancel_camera',
                  onPressed: () {
                    setState(() {
                      _showCamera = false;
                    });
                    _cameraController?.dispose();
                    _cameraController = null;
                    _isCameraInitialized = false;
                  },
                  backgroundColor: theme.colorScheme.error,
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: theme.colorScheme.onError,
                    size: 24,
                  ),
                ),
                FloatingActionButton(
                  heroTag: 'capture_photo',
                  onPressed: _capturePhoto,
                  backgroundColor: theme.colorScheme.primary,
                  child: CustomIconWidget(
                    iconName: 'camera',
                    color: theme.colorScheme.onPrimary,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Record Your Catch',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            DropdownButtonFormField<String>(
              initialValue: _selectedSpecies,
              decoration: InputDecoration(
                labelText: 'Species',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CustomIconWidget(
                    iconName: 'set_meal',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),
              items: _speciesList.map((species) {
                return DropdownMenuItem<String>(
                  value: species["english"],
                  child: Text(
                    '${species["english"]} (${species["malayalam"]})',
                    style: theme.textTheme.bodyLarge,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSpecies = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a species';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CustomIconWidget(
                    iconName: 'scale',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter weight';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
            InkWell(
              onTap: _selectTime,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Time',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CustomIconWidget(
                      iconName: 'access_time',
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                ),
                child: Text(
                  DateFormat('dd/MM/yyyy hh:mm a').format(_selectedTime),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            DropdownButtonFormField<String>(
              initialValue: _selectedBait,
              decoration: InputDecoration(
                labelText: 'Bait Type',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CustomIconWidget(
                    iconName: 'phishing',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),
              items: _baitTypes.map((bait) {
                return DropdownMenuItem<String>(
                  value: bait,
                  child: Text(bait, style: theme.textTheme.bodyLarge),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedBait = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select bait type';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _depthController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Depth (meters)',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CustomIconWidget(
                    iconName: 'water',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter depth';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.dividerColor, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'photo_camera',
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Photo (Optional)',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  if (_capturedImage != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb
                              ? Image.network(
                                  _capturedImage!.path,
                                  width: double.infinity,
                                  height: 30.h,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  File(_capturedImage!.path),
                                  width: double.infinity,
                                  height: 30.h,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.error,
                                shape: BoxShape.circle,
                              ),
                              child: CustomIconWidget(
                                iconName: 'close',
                                color: theme.colorScheme.onError,
                                size: 20,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _capturedImage = null;
                              });
                            },
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: _showPhotoOptions,
                      icon: CustomIconWidget(
                        iconName: 'add_a_photo',
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                      label: const Text('Add Photo'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(double.infinity, 6.h),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 3.h),
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                child: _isSubmitting
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.onPrimary,
                          ),
                        ),
                      )
                    : Text(
                        'Log Catch',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
