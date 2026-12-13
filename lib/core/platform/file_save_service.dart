import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_platform.dart';

/// Result of asking the user where to save a file.
@immutable
class SaveFileResult {
  const SaveFileResult._({required this.saved, this.location});

  /// The user picked a destination and the bytes were written.
  const SaveFileResult.saved(String location)
    : this._(saved: true, location: location);

  /// The user closed the dialog (not an error).
  const SaveFileResult.cancelled() : this._(saved: false);

  final bool saved;

  /// Path or platform URI of the written file (Android returns `content:`).
  final String? location;
}

/// Saves documents where the user chooses, and opens the containing folder.
///
/// This is the desktop counterpart to sharing: Linux cannot attach files to a
/// share sheet, so exports are written through a save dialog and then revealed
/// in the file manager.
abstract interface class FileSaveService {
  /// True when a native save dialog is available.
  bool get canSaveFile;

  /// True when a folder can be opened in the OS file manager.
  bool get canRevealInFolder;

  /// Writes [bytes] to a user-chosen file.
  Future<SaveFileResult> saveBytes({
    required String suggestedFileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
  });

  /// Opens [path] (a folder) in the OS file manager. Returns false when the
  /// platform has no such action.
  Future<bool> revealInFolder(String path);
}

/// Default implementation: `file_picker` save dialog + `url_launcher` reveal.
class PlatformFileSaveService implements FileSaveService {
  const PlatformFileSaveService({this.platform});

  /// Injectable for tests; defaults to [AppPlatform.current].
  final AppPlatform? platform;

  AppPlatform get _platform => platform ?? AppPlatform.current;

  @override
  bool get canSaveFile => _platform.isMobile || _platform.isDesktop;

  @override
  bool get canRevealInFolder => _platform.isDesktop;

  @override
  Future<SaveFileResult> saveBytes({
    required String suggestedFileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
  }) async {
    if (!canSaveFile) return const SaveFileResult.cancelled();
    try {
      final uri = await FilePicker.saveFile(
        fileName: suggestedFileName,
        bytes: Uint8List.fromList(bytes),
        mimeType: mimeType,
        dialogTitle: dialogTitle,
      );
      if (uri == null) return const SaveFileResult.cancelled();
      final location = uri.scheme == 'file' ? uri.toFilePath() : '$uri';
      return SaveFileResult.saved(location);
    } on Object {
      return const SaveFileResult.cancelled();
    }
  }

  @override
  Future<bool> revealInFolder(String path) async {
    if (!canRevealInFolder || path.isEmpty) return false;
    try {
      return await launchUrl(
        Uri.file(path),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      return false;
    }
  }
}
