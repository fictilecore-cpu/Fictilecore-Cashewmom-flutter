import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:cashewmom/state/auth_provider.dart';

class AddLogoPage extends StatefulWidget {
  const AddLogoPage({super.key});

  @override
  State<AddLogoPage> createState() => _AddLogoPageState();
}

class _AddLogoPageState extends State<AddLogoPage> {
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;

  // Maximum allowed file size (2 MB)
  final int _maxFileSize = 2 * 1024 * 1024;

  // Pick image from gallery
  Future<void> _pickFromGallery() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      await _processPickedFile(File(pickedFile.path));
    }
  }

  // Pick image from camera
  Future<void> _pickFromCamera() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      await _processPickedFile(File(pickedFile.path));
    }
  }

  // Pick image from Drive / Files (Google Drive, Downloads, etc.)
  Future<void> _pickFromDrive() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final platformFile = result.files.first;
        if (platformFile.path != null) {
          await _processPickedFile(File(platformFile.path!));
        } else {
          _showError('Could not access the selected file');
        }
      }
    } catch (e) {
      _showError('Failed to pick file from storage');
      debugPrint('FilePicker error: $e');
    }
  }

  // Common processing for any picked file
  Future<void> _processPickedFile(File file) async {
    final fileSize = await file.length();

    if (fileSize > _maxFileSize) {
      _showError('Image size should be less than 2 MB');
      return;
    }

    setState(() {
      _selectedImage = file;
    });
  }

  // Show error message
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Upload Logo to Backend
  Future<void> _uploadLogo() async {
    if (_selectedImage == null) {
      _showError('Please select a logo first');
      return;
    }

    setState(() => _isUploading = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = auth.tenantId;
      final token = auth.token;

      if (tenantId == null) {
        throw Exception("Tenant ID not found. Please login again.");
      }

      if (token == null || token.isEmpty) {
        throw Exception("Authentication token not found. Please login again.");
      }

      // ================== CHANGE THIS URL FOR PRODUCTION ==================
      // Android Emulator → http://10.0.2.2:8081
      // iOS Simulator   → https://fictilecore.com
      // Physical Device → http://YOUR_PC_IP:8081
      const String baseUrl = 'https://fictilecore.com';
      final url = '$baseUrl/api/tenants/$tenantId/logo';

      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Authorization Header
      request.headers['Authorization'] = 'Bearer $token';

      // Add the image file
      final fileExtension = _selectedImage!.path.split('.').last.toLowerCase();
      final filename = 'logo_${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

      request.files.add(await http.MultipartFile.fromPath(
        'file',
        _selectedImage!.path,
        filename: filename,
      ));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Logo uploaded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        throw Exception('Upload failed: ${response.statusCode}\n$responseBody');
      }
    } catch (e) {
      if (mounted) {
        _showError('Upload failed: ${e.toString()}');
      }
      debugPrint('Logo upload error: $e');
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Company Logo'),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Preview Area
            Container(
              height: 240,
              width: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400, width: 2),
                borderRadius: BorderRadius.circular(20),
                color: Colors.grey.shade50,
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_outlined, size: 90, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'No logo selected',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 40),

            // Pick Options (3 buttons)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPickButton(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: _pickFromGallery,
                ),
                _buildPickButton(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: _pickFromCamera,
                ),
                _buildPickButton(
                  icon: Icons.drive_folder_upload,
                  label: 'Drive',
                  onTap: _pickFromDrive,
                ),
              ],
            ),

            const SizedBox(height: 50),

            // Upload Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _uploadLogo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: _isUploading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : const Text(
                        'Upload Logo',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Recommended:\n'
              '• Square image (512×512 or higher)\n'
              '• Max size: 2 MB\n'
              '• Supported: JPG, JPEG, PNG',
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Reusable Pick Button
  Widget _buildPickButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 22),
          label: Text(label, style: const TextStyle(fontSize: 13)),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor: Colors.grey.shade100,
            foregroundColor: Colors.black87,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}