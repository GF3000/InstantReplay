import 'dart:typed_data';

import 'package:archive/archive.dart';

/// [name], or `name (2).mp4`, `name (3).mp4`, … when [used] already has it, so clips with the same
/// title do not overwrite each other in a ZIP. Adds the result to [used].
String uniqueClipName(String name, Set<String> used) {
  final dot = name.lastIndexOf('.');
  final (base, ext) = dot > 0 ? (name.substring(0, dot), name.substring(dot)) : (name, '');
  var candidate = name;
  for (var i = 2; !used.add(candidate); i++) {
    candidate = '$base ($i)$ext';
  }
  return candidate;
}

/// An uncompressed ZIP (MP4 does not compress) of [clips], in memory: the web Viewer's ZIP export.
Uint8List zipClips(List<({String name, Uint8List bytes})> clips) {
  final used = <String>{};
  final archive = Archive();
  for (final c in clips) {
    archive.addFile(ArchiveFile.bytes(uniqueClipName(c.name, used), c.bytes)..compression = CompressionType.none);
  }
  return ZipEncoder().encodeBytes(archive, level: DeflateLevel.none);
}
