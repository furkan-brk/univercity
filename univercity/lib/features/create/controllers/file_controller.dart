import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:unipp/core/utils/app_logger.dart';

/// Maximum number of images that can be selected for a post.
const int kMaxPostImages = 5;

class FileController extends GetxController {
  final pickedImage = Rxn<XFile>();
  final pickedImages = <XFile>[].obs;
  final pickedFile = Rxn<PlatformFile>();
  final pickedFileAsFile = Rxn<File>();
  final isOptionsOpen = false.obs;
  final optionsType = RxnString();

  /// Pick an image from gallery or camera (single image — legacy)
  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(source: source);
      if (image != null) {
        pickedImage.value = image;
      }
    } on PlatformException catch (e) {
      AppLogger.error('Failed to pick Image', e);
    }
  }

  /// Pick multiple images from gallery (up to [kMaxPostImages]).
  /// Appends to existing selection, respecting the limit.
  Future<void> pickMultipleImages() async {
    try {
      final remaining = kMaxPostImages - pickedImages.length;
      if (remaining <= 0) return;

      final images = await ImagePicker().pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (images.isNotEmpty) {
        final toAdd = images.take(remaining).toList();
        pickedImages.addAll(toAdd);
      }
    } on PlatformException catch (e) {
      AppLogger.error('Failed to pick multiple images', e);
    }
  }

  /// Pick a single image from camera and add to the multi-image list.
  Future<void> pickImageFromCamera() async {
    if (pickedImages.length >= kMaxPostImages) return;
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (image != null) {
        pickedImages.add(image);
      }
    } on PlatformException catch (e) {
      AppLogger.error('Failed to pick camera image', e);
    }
  }

  /// Remove an image from the multi-image list by index.
  void removeImage(int index) {
    if (index >= 0 && index < pickedImages.length) {
      pickedImages.removeAt(index);
    }
  }

  /// Pick a file with specific extensions
  Future<void> pickFile(List<String> allowedExtensions) async {
    try {
      var dir = await getApplicationDocumentsDirectory();
      final file = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: false,
        initialDirectory: dir.path,
        allowedExtensions: allowedExtensions,
      );

      if (file != null && file.files.isNotEmpty) {
        final first = file.files.first;
        pickedFile.value = first;
        if (first.path != null) {
          pickedFileAsFile.value = File(first.path!);
        }
      }
    } on PlatformException catch (e) {
      AppLogger.error('Failed to pick file', e);
    }
  }

  /// Open file picker options (gallery/camera/file)
  void openOptions(String type) {
    optionsType.value = type;
    isOptionsOpen.value = true;
  }

  /// Close file picker options
  void closeOptions() {
    isOptionsOpen.value = false;
    optionsType.value = null;
  }

  /// Clear selected image (single)
  void clearImage() {
    pickedImage.value = null;
  }

  /// Clear all multi-image selections
  void clearImages() {
    pickedImages.clear();
  }

  /// Clear selected file
  void clearFile() {
    pickedFile.value = null;
    pickedFileAsFile.value = null;
  }

  /// Clear all selections
  void clearAll() {
    clearImage();
    clearImages();
    clearFile();
    closeOptions();
  }
}
