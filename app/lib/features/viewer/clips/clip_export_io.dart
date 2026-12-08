import 'dart:io';

import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'clip_batch_export_io.dart' show writeTrimmed;
import 'clip_export.dart';
import 'clip_store.dart';
import 'clip_trim.dart';

const _album = 'InstantReplay';

Future<ClipExportResult> saveToGallery(StoredClip clip, String fileName, {ClipTrim? trim}) async {
  try {
    // Only Android 10 needs a runtime permission to write to an album; 11+ returns true at once.
    if (!await Gal.hasAccess(toAlbum: true) && !await Gal.requestAccess(toAlbum: true)) {
      return ClipExportResult.denied;
    }
    // The gallery takes its display name from the file, so put a copy under [fileName] first (the
    // trimmed part, when trimmed).
    final dir = await Directory('${(await getTemporaryDirectory()).path}/clip_export').create(recursive: true);
    final out = '${dir.path}/$fileName';
    final copy = trim == null ? await File(_path(clip)).copy(out) : await writeTrimmed(_path(clip), trim, out);
    try {
      await Gal.putVideo(copy.path, album: _album);
    } finally {
      await copy.delete();
    }
    return ClipExportResult.done;
  } on GalException catch (e) {
    return switch (e.type) {
      GalExceptionType.accessDenied => ClipExportResult.denied,
      GalExceptionType.notEnoughSpace => ClipExportResult.noSpace,
      _ => ClipExportResult.failed,
    };
  } catch (_) {
    return ClipExportResult.failed;
  }
}

Future<ClipExportResult> share(StoredClip clip, String fileName, {ClipTrim? trim}) async {
  try {
    var path = _path(clip);
    if (trim != null) {
      // The share sheet gives no "done" signal: the trimmed copy stays until the next share.
      final dir = Directory('${(await getTemporaryDirectory()).path}/clip_share');
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      path = (await writeTrimmed(path, trim, '${dir.path}/$fileName')).path;
    }
    await SharePlus.instance.share(ShareParams(
      files: [XFile(path, mimeType: 'video/mp4')],
      fileNameOverrides: [fileName],
    ));
    return ClipExportResult.done;
  } catch (_) {
    return ClipExportResult.failed;
  }
}

String _path(StoredClip clip) => clip.filePath ?? (throw StateError('Clip ${clip.clipId} has no file'));
