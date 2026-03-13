import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:unipp/core/utils/app_logger.dart';

class FileController extends GetxController {
  final pickedImage = Rxn<XFile>();
  final pickedFile = Rxn<PlatformFile>();
  final pickedFileAsFile = Rxn<File>();
  final isOptionsOpen = false.obs;
  final optionsType = RxnString();

  /// Pick an image from gallery or camera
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

  /// Clear selected image
  void clearImage() {
    pickedImage.value = null;
  }

  /// Clear selected file
  void clearFile() {
    pickedFile.value = null;
    pickedFileAsFile.value = null;
  }

  /// Clear all selections
  void clearAll() {
    clearImage();
    clearFile();
    closeOptions();
  }
}
