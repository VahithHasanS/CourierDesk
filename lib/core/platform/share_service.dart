import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import 'app_platform.dart';

/// What happened when the user was asked to share something.
enum ShareOutcome {
  /// The OS reported a share (Android/iOS/macOS), or the fallback opened.
  shared,

  /// The user closed the sheet without sharing.
  dismissed,

  /// The platform has a share API but gave no result (Linux mail fallback,
  /// Windows, web).
  unavailable,

  /// The platform cannot share this content at all (files on Linux).
  unsupported,

  /// The call threw; the caller should offer saving instead.
  failed,
}

/// Shares text or a file through the OS, with a capability answer up front.
///
/// Linux cannot attach files (`share_plus` throws), so callers must check
/// [canShareFiles] and fall back to [FileSaveService] + reveal.
abstract interface class ShareService {
  /// True when a file can be attached to a share sheet.
  bool get canShareFiles;

  /// True when at least text can be shared (share sheet or mail fallback).
  bool get canShareText;

  /// Shares plain text (a WhatsApp-style acknowledgement, a summary).
  Future<ShareOutcome> shareText({
    required String text,
    String? subject,
    String? title,
    Rect? origin,
  });

  /// Shares a file that already exists on disk.
  Future<ShareOutcome> shareFile({
    required String path,
    String? text,
    String? subject,
    String? title,
    Rect? origin,
  });
}

/// Default implementation backed by `share_plus`.
class PlatformShareService implements ShareService {
  const PlatformShareService({this.platform});

  /// Injectable for tests; defaults to [AppPlatform.current].
  final AppPlatform? platform;

  AppPlatform get _platform => platform ?? AppPlatform.current;

  @override
  bool get canShareFiles => _platform.supportsFileShare;

  @override
  bool get canShareText => _platform.supportsTextShare;

  @override
  Future<ShareOutcome> shareText({
    required String text,
    String? subject,
    String? title,
    Rect? origin,
  }) async {
    if (!canShareText || text.trim().isEmpty) return ShareOutcome.unsupported;
    return _share(
      ShareParams(
        text: text,
        subject: subject,
        title: title,
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Future<ShareOutcome> shareFile({
    required String path,
    String? text,
    String? subject,
    String? title,
    Rect? origin,
  }) async {
    if (!canShareFiles) return ShareOutcome.unsupported;
    return _share(
      ShareParams(
        files: [XFile(path)],
        text: text,
        subject: subject,
        title: title,
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<ShareOutcome> _share(ShareParams params) async {
    try {
      final result = await SharePlus.instance.share(params);
      return switch (result.status) {
        ShareResultStatus.success => ShareOutcome.shared,
        ShareResultStatus.dismissed => ShareOutcome.dismissed,
        ShareResultStatus.unavailable => ShareOutcome.unavailable,
      };
    } on Object {
      // Unimplemented on this platform, no handler, or the sheet died.
      return ShareOutcome.failed;
    }
  }
}
