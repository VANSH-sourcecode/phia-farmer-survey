import 'dart:io';
import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/services/photo_service.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class V2PhotoSection extends StatefulWidget {
  final Function(String?) onChanged;
  final String? initialPath;
  final String surveyId;

  const V2PhotoSection({
    super.key,
    required this.onChanged,
    this.initialPath,
    required this.surveyId,
  });

  @override
  State<V2PhotoSection> createState() => _V2PhotoSectionState();
}

class _V2PhotoSectionState extends State<V2PhotoSection> {
  final _photoService = PhotoService();
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _photoPath = widget.initialPath;
  }

  Future<void> _capturePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => const ImageSourceSelector(),
    );

    if (source == null) return;

    try {
      String? path;
      if (source == ImageSource.camera) {
        path = await _photoService.captureFromCamera(widget.surveyId);
      } else {
        path = await _photoService.pickFromGallery(widget.surveyId);
      }
      if (path != null) {
        setState(() => _photoPath = path);
        widget.onChanged(_photoPath);
      }
    } catch (e) {
      if (mounted) AppSnackbar.show(context, e.toString(), isError: true);
    }
  }

  void _removePhoto() {
    setState(() => _photoPath = null);
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto = _photoPath != null && _photoPath!.isNotEmpty;

    return Column(
      children: [
        if (hasPhoto)
          ClipRRect(
            borderRadius: V2AppRadius.allLg,
            child: Stack(
              children: [
                Image.file(
                  File(_photoPath!),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withOpacity(0.5),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _removePhoto,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          InkWell(
            onTap: _capturePhoto,
            borderRadius: V2AppRadius.allLg,
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: V2AppRadius.allLg,
                border: Border.all(
                  color: theme.colorScheme.outlineVariant,
                  dashPattern: const [4, 4],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: V2AppSpacing.md),
                  Text(
                    'Add Farmer Photo',
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        if (hasPhoto) ...[
          const SizedBox(height: V2AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _capturePhoto,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Retake Photo'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ]
      ],
    );
  }
}

class ImageSourceSelector extends StatelessWidget {
  const ImageSourceSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Wrap(
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Camera'),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Gallery'),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    );
  }
}

enum ImageSource { camera, gallery }
