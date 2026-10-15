import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';

class ReturnPhotoPickerSection extends StatefulWidget {
  final ValueChanged<List<String>> onPhotosChanged;
  const ReturnPhotoPickerSection({super.key, required this.onPhotosChanged});
  @override
  State<ReturnPhotoPickerSection> createState() => _ReturnPhotoPickerSectionState();
}

class _ReturnPhotoPickerSectionState extends State<ReturnPhotoPickerSection> {
  final List<String> _photoUrls = [];
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndUpload(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked == null) return;
      setState(() => _isUploading = true);
      final file = File(picked.path);
      final name = file.path.split(RegExp(r'[/\\]')).last;
      final form = FormData.fromMap({'file': await MultipartFile.fromFile(file.path, filename: name)});
      final res = await DioClient().dio.post(ApiEndpoints.fileUpload, data: form);
      final d = res.data;
      String? url;
      if (d is Map<String, dynamic>) {
        final inner = d['data'] is Map<String, dynamic> ? d['data'] as Map<String, dynamic> : d;
        final raw = (inner['url'] ?? inner['file_url'] ?? inner['path'] ?? inner['id'])?.toString();
        if (raw != null && raw.isNotEmpty) {
          url = raw.startsWith('http') ? raw : '${AppEnvironment.baseUrl}$raw';
        }
      }
      if (url != null && mounted) {
        setState(() { _photoUrls.add(url!); _isUploading = false; });
        widget.onPhotosChanged(_photoUrls);
      } else if (mounted) {
        setState(() => _isUploading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _removePhoto(int index) {
    setState(() => _photoUrls.removeAt(index));
    widget.onPhotosChanged(_photoUrls);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Photo Evidence (Optional)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary)),
            if (_isUploading)
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.primaryPink)),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ..._photoUrls.asMap().entries.map((entry) => Container(
                margin: const EdgeInsets.only(right: 8),
                width: 52, height: 52,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(borderRadius: BorderRadius.circular(7), child: Image.network(entry.value, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 20))),
                    Positioned(
                      top: 2, right: 2,
                      child: GestureDetector(
                        onTap: () => _removePhoto(entry.key),
                        child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), child: const Icon(Icons.close, size: 12, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              )),
              if (_photoUrls.length < 5)
                InkWell(
                  onTap: _isUploading ? null : () => _showSourceSheet(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: isDark ? AppColor.darkBackground : AppColor.lightSurfaceSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: border, style: BorderStyle.solid),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 18, color: textSec),
                        const SizedBox(height: 2),
                        Text('Add', style: TextStyle(fontSize: 10, color: textSec, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Take Photo', style: TextStyle(fontWeight: FontWeight.w500)), onTap: () { Navigator.pop(ctx); _pickAndUpload(ImageSource.camera); }),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.w500)), onTap: () { Navigator.pop(ctx); _pickAndUpload(ImageSource.gallery); }),
          ],
        ),
      ),
    );
  }
}
