import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class ScannerService {
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    final scanDir = Directory(p.join(directory.path, 'scans'));
    if (!await scanDir.exists()) {
      await scanDir.create(recursive: true);
    }
    return scanDir.path;
  }

  Future<String?> captureFromCamera() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
    );

    if (photo == null) return null;

    return await _saveImage(photo);
  }

  Future<String?> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (image == null) return null;

    return await _saveImage(image);
  }

  Future<List<String>> pickMultipleFromGallery() async {
    final List<XFile> images = await _picker.pickMultiImage(
      imageQuality: 100,
    );

    final List<String> savedPaths = [];
    for (final image in images) {
      final path = await _saveImage(image);
      if (path != null) {
        savedPaths.add(path);
      }
    }

    return savedPaths;
  }

  Future<String?> _saveImage(XFile image) async {
    final path = await _localPath;
    final fileName = '${_uuid.v4()}.jpg';
    final savedPath = p.join(path, fileName);

    await image.saveTo(savedPath);
    return savedPath;
  }

  Future<void> deleteImage(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteImages(List<String> paths) async {
    for (final path in paths) {
      await deleteImage(path);
    }
  }
}

final scannerServiceProvider = Provider<ScannerService>((ref) {
  return ScannerService();
});

// State for multi-page scanning session
class ScanSessionState {
  final List<String> scannedPages;
  final bool isScanning;

  const ScanSessionState({
    this.scannedPages = const [],
    this.isScanning = false,
  });

  ScanSessionState copyWith({
    List<String>? scannedPages,
    bool? isScanning,
  }) {
    return ScanSessionState(
      scannedPages: scannedPages ?? this.scannedPages,
      isScanning: isScanning ?? this.isScanning,
    );
  }
}

class ScanSessionNotifier extends StateNotifier<ScanSessionState> {
  final ScannerService _scanner;

  ScanSessionNotifier(this._scanner) : super(const ScanSessionState());

  Future<void> capturePhoto() async {
    state = state.copyWith(isScanning: true);
    final path = await _scanner.captureFromCamera();
    if (path != null) {
      state = state.copyWith(
        scannedPages: [...state.scannedPages, path],
        isScanning: false,
      );
    } else {
      state = state.copyWith(isScanning: false);
    }
  }

  Future<void> pickFromGallery() async {
    state = state.copyWith(isScanning: true);
    final path = await _scanner.pickFromGallery();
    if (path != null) {
      state = state.copyWith(
        scannedPages: [...state.scannedPages, path],
        isScanning: false,
      );
    } else {
      state = state.copyWith(isScanning: false);
    }
  }

  Future<void> pickMultipleFromGallery() async {
    state = state.copyWith(isScanning: true);
    final paths = await _scanner.pickMultipleFromGallery();
    state = state.copyWith(
      scannedPages: [...state.scannedPages, ...paths],
      isScanning: false,
    );
  }

  void removePage(int index) {
    if (index >= 0 && index < state.scannedPages.length) {
      final newPages = List<String>.from(state.scannedPages);
      final removedPath = newPages.removeAt(index);
      _scanner.deleteImage(removedPath);
      state = state.copyWith(scannedPages: newPages);
    }
  }

  void reorderPages(int oldIndex, int newIndex) {
    final newPages = List<String>.from(state.scannedPages);
    if (newIndex > oldIndex) newIndex--;
    final item = newPages.removeAt(oldIndex);
    newPages.insert(newIndex, item);
    state = state.copyWith(scannedPages: newPages);
  }

  void clearSession() {
    state = const ScanSessionState();
  }

  List<String> getPages() => List.unmodifiable(state.scannedPages);
}

final scanSessionProvider =
    StateNotifierProvider<ScanSessionNotifier, ScanSessionState>((ref) {
  final scanner = ref.watch(scannerServiceProvider);
  return ScanSessionNotifier(scanner);
});
