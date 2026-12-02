import 'clip_batch_export.dart';
import 'clip_export.dart';
import 'clip_store.dart';
import 'clip_zip.dart';
import 'fmp4_concat.dart';
import 'web_download.dart';

Future<ClipExportResult> joined(List<BatchClip> clips, String fileName, {required bool share}) =>
    throw UnsupportedError('Gallery and share are Android only');

Future<ClipExportResult> zip(List<BatchClip> clips, String fileName) =>
    throw UnsupportedError('Share is Android only');

Future<ClipExportResult> downloadJoined(List<StoredClip> clips, String fileName) async {
  try {
    final parts = concatFmp4([for (final c in clips) await c.readBytes()]);
    downloadParts(parts, fileName, 'video/mp4');
    return ClipExportResult.done;
  } on IncompatibleClipsException {
    return ClipExportResult.incompatible;
  } catch (_) {
    return ClipExportResult.failed;
  }
}

Future<ClipExportResult> downloadZip(List<MemoryBatchClip> clips, String fileName) async {
  try {
    final zip = zipClips([for (final c in clips) (name: c.name, bytes: await c.clip.readBytes())]);
    downloadParts([zip], fileName, 'application/zip');
    return ClipExportResult.done;
  } catch (_) {
    return ClipExportResult.failed;
  }
}
