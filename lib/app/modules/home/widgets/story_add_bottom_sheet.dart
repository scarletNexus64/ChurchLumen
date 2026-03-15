import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart' as dio;
import 'package:file_picker/file_picker.dart';
import '../controllers/home_controller.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/models/content_model.dart';

enum _StoryMediaType { image, video, audio }

class StoryAddBottomSheet extends StatefulWidget {
  const StoryAddBottomSheet({super.key});

  @override
  State<StoryAddBottomSheet> createState() => _StoryAddBottomSheetState();
}

class _StoryAddBottomSheetState extends State<StoryAddBottomSheet> {
  final TextEditingController _textController = TextEditingController();
  final ContentRepository _contentRepo = ContentRepository();
  final HomeController _homeController = Get.find<HomeController>();

  File? _selectedMedia;
  _StoryMediaType? _selectedMediaType;
  bool _isUploading = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(bool isVideo) async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() {
        _selectedMedia = File(file.path);
        _selectedMediaType = isVideo
            ? _StoryMediaType.video
            : _StoryMediaType.image;
      });
    }
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result == null || result.files.single.path == null) return;

    setState(() {
      _selectedMedia = File(result.files.single.path!);
      _selectedMediaType = _StoryMediaType.audio;
    });
  }

  void _clearMedia() {
    setState(() {
      _selectedMedia = null;
      _selectedMediaType = null;
    });
  }

  Future<void> _publishStory() async {
    final text = _textController.text.trim();
    if (text.isEmpty && _selectedMedia == null) return;

    final churchId = _homeController.currentChurchId;
    if (churchId == null) return;

    setState(() => _isUploading = true);

    try {
      late final Map<String, dynamic> responseData;
      if (_selectedMedia != null) {
        final formData = dio.FormData.fromMap({
          "title": "Ma story",
          "description": text,
          "type": "STORY",
          "delivery_type": "DIGITAL",
          "file": await dio.MultipartFile.fromFile(_selectedMedia!.path),
        });
        responseData = await _contentRepo.createContent(churchId, formData);
      } else {
        responseData = await _contentRepo.createContent(churchId, {
          "title": "Ma story",
          "description": text,
          "type": "STORY",
          "delivery_type": "DIGITAL",
        });
      }

      final createdStory = ContentModel.fromJson(responseData);
      await _homeController.onStoryCreated(createdStory);

      Get.back();
      Get.snackbar(
        "Succès",
        "Votre story a été ajoutée !",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Impossible d'ajouter la story.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Ajouter à ma Story",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_selectedMedia != null)
              Container(
                height: 150,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(12),
                  image: _selectedMediaType == _StoryMediaType.image
                      ? DecorationImage(
                          image: FileImage(_selectedMedia!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _selectedMediaType == _StoryMediaType.video
                    ? const Center(
                        child: Icon(
                          Icons.videocam,
                          size: 50,
                          color: Colors.white,
                        ),
                      )
                    : (_selectedMediaType == _StoryMediaType.audio
                          ? const Center(
                              child: Icon(
                                Icons.audiotrack,
                                size: 50,
                                color: Colors.white,
                              ),
                            )
                          : null),
              ),
            if (_selectedMedia != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _clearMedia,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Retirer le média'),
                ),
              ),
            TextField(
              controller: _textController,
              maxLength: 150,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Qu'avez-vous en tête ?",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo),
                  label: const Text("Photo"),
                  onPressed: () => _pickMedia(false),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.videocam),
                  label: const Text("Vidéo"),
                  onPressed: () => _pickMedia(true),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.audiotrack),
                  label: const Text("Audio"),
                  onPressed: _pickAudio,
                ),
              ],
            ),
            if (_selectedMedia != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _selectedMedia!.path.split('/').last,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isUploading ? null : _publishStory,
                child: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Publier",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
