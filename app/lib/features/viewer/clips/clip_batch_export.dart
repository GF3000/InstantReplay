import 'clip_batch_export_io.dart' if (dart.library.js_interop) 'clip_batch_export_web.dart' as platform;
import 'clip_export.dart';
import 'clip_store.dart';
import 'clip_trim.dart';

/// One clip of a batch export: its file on disk, the name it gets inside a ZIP, and its trim (only
/// that part is exported).
typedef BatchClip = ({String path, String name, ClipTrim? trim});

/// One clip of a web batch export: held in memory, and the name it gets inside a ZIP.
typedef MemoryBatchClip = ({StoredClip clip, String name});

/// Exports several clips at once: joined into one video, or as a ZIP. Android exports library
/// clips to the gallery or the share sheet; web exports the session's clips as a download.
abstract final class ClipBatchExport {
  /// Joins [clips] in order into one MP4 named [fileName] (native remux, no re-encode) and saves
  /// it to the gallery, or opens the share sheet when [share] is true. Android only.
  static Future<ClipExportResult> joined(List<BatchClip> clips, String fileName, {required bool share}) =>
      platform.joined(clips, fileName, share: share);

  /// Packs [clips] uncompressed into a ZIP named [fileName] and opens the share sheet. Android only.
  static Future<ClipExportResult> zip(List<BatchClip> clips, String fileName) => platform.zip(clips, fileName);

  /// Joins [clips] in order into one MP4 named [fileName] (fMP4 concat, no re-encode) and
  /// downloads it. Web only.
  static Future<ClipExportResult> downloadJoined(List<StoredClip> clips, String fileName) =>
      platform.downloadJoined(clips, fileName);

  /// Packs [clips] uncompressed into a ZIP named [fileName] and downloads it. Web only.
  static Future<ClipExportResult> downloadZip(List<MemoryBatchClip> clips, String fileName) =>
      platform.downloadZip(clips, fileName);
}
