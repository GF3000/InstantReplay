import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import 'clip_store.dart';

ClipStore createPlatformClipStore({ClipCatalog? catalog}) =>
    catalog == null ? _TempFileClipStore() : LibraryClipStore(catalog);

/// Android: each clip goes into the library folder the [catalog] picks and stays there.
class LibraryClipStore implements ClipStore {
  LibraryClipStore(this.catalog);

  final ClipCatalog catalog;

  @override
  Future<StoredClip> store(String clipId, Uint8List bytes) async {
    final file = File(await catalog.pathFor(clipId));
    await file.parent.create(recursive: true);
    // Write next to it and rename, so a killed app never leaves half a clip under the real name.
    final part = File('${file.path}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
    await catalog.added(clipId, file.path, bytes);
    return FileStoredClip(clipId, file, bytes.length);
  }
}

/// Fallback without a library (tests, desktop): one temp file per clip, for this session only.
class _TempFileClipStore implements ClipStore {
  Directory? _dir;

  @override
  Future<StoredClip> store(String clipId, Uint8List bytes) async {
    final dir = _dir ??= await Directory('${(await getTemporaryDirectory()).path}/viewer_clips').create(recursive: true);
    final file = File('${dir.path}/$clipId.mp4');
    await file.writeAsBytes(bytes, flush: true);
    return FileStoredClip(clipId, file, bytes.length, temporary: true);
  }
}

/// A clip file on disk: in the library, or a temp file that [release] deletes.
class FileStoredClip implements StoredClip {
  FileStoredClip(this.clipId, this.file, this.length, {this.temporary = false});

  @override
  final String clipId;
  final File file;
  @override
  final int length;
  final bool temporary;

  @override
  VideoPlayerController createPlayer() => VideoPlayerController.file(file);

  // Android exports to the gallery and the share sheet from [filePath] instead (SPEC §5.4).
  @override
  bool get canDownload => false;

  @override
  String? get filePath => file.path;

  @override
  Future<void> download(String fileName) async => throw UnsupportedError('Download is web only');

  @override
  Future<Uint8List> readBytes() => file.readAsBytes();

  /// Grabbed once by the platform (Android) into a JPEG beside the clip, then read from there.
  @override
  Future<Uint8List?> thumbnail() async {
    final jpg = File(clipThumbnailPath(file.path));
    try {
      if (!await jpg.exists()) {
        await _thumbnails.invokeMethod<void>('grab', {'input': file.path, 'output': jpg.path, 'width': 320});
      }
      return await jpg.readAsBytes();
    } on MissingPluginException {
      return null; // Tests and desktop: no frame grabber.
    } catch (e) {
      debugPrint('No thumbnail for $clipId: $e');
      return null;
    }
  }

  @override
  Future<void> release() async {
    if (!temporary) return;
    for (final f in [file, File(clipThumbnailPath(file.path))]) {
      if (await f.exists()) await f.delete();
    }
  }

  // One object per file as far as the thumbnail cache is concerned.
  @override
  bool operator ==(Object other) => other is FileStoredClip && other.file.path == file.path && other.length == length;

  @override
  int get hashCode => Object.hash(file.path, length);
}

const _thumbnails = MethodChannel('instant_replay/thumbnail');

/// `…/<clipId>.mp4` → `…/<clipId>.jpg`.
String clipThumbnailPath(String clipPath) =>
    clipPath.endsWith('.mp4') ? '${clipPath.substring(0, clipPath.length - 4)}.jpg' : '$clipPath.jpg';

/// A library clip opened from its path, for review.
StoredClip openStoredClip(String clipId, String path, int length) => FileStoredClip(clipId, File(path), length);
