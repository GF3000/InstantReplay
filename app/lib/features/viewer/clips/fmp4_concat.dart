import 'dart:typed_data';

/// The clips cannot be joined without re-encoding: their codec settings differ (another
/// resolution or Camera profile), or a clip is not a single-track fMP4.
class IncompatibleClipsException implements Exception {
  const IncompatibleClipsException(this.message);

  final String message;

  @override
  String toString() => 'IncompatibleClipsException: $message';
}

/// Joins Camera clips (single-video-track fMP4: `ftyp moov sidx (moof mdat)*`, SPEC §5.5) into one
/// fMP4, back to back, without re-encoding. The web Viewer's counterpart of the native remux.
///
/// The first clip's `ftyp` and `moov` head the result, with its durations set to the total; every
/// fragment keeps its bytes, with `mfhd` renumbered and `tfdt` moved after the clips before it; a
/// new `sidx` indexes them all. Sample data offsets are relative to each `moof`
/// (default-base-is-moof), so moving the fragments keeps them valid.
///
/// Returns the file as parts (the `mdat`s are views of the inputs, not copies), ready for a Blob.
/// Throws [IncompatibleClipsException] when the clips do not share the same sample description
/// and timescale, and [FormatException] when a clip cannot be read.
List<Uint8List> concatFmp4(List<Uint8List> clips) {
  if (clips.isEmpty) throw ArgumentError.value(clips, 'clips', 'No clips');
  final parsed = [for (final c in clips) _Clip.parse(c)];
  final first = parsed.first;
  for (final c in parsed.skip(1)) {
    if (c.timescale != first.timescale || !_sameBytes(c.stsd, first.stsd)) {
      throw const IncompatibleClipsException('The clips were recorded with different video settings');
    }
  }

  final fragments = <Uint8List>[];
  final references = <(int size, int duration)>[];
  var offset = 0;
  var sequence = 1;
  for (final clip in parsed) {
    for (final f in clip.fragments) {
      final moof = Uint8List.fromList(f.moof);
      final view = ByteData.sublistView(moof);
      view.setUint32(f.mfhdSequenceAt, sequence++);
      final decodeTime = offset + f.decodeTime - clip.start;
      if (f.tfdtVersion == 1) {
        view.setUint32(f.tfdtTimeAt, decodeTime ~/ 0x100000000);
        view.setUint32(f.tfdtTimeAt + 4, decodeTime % 0x100000000);
      } else {
        if (decodeTime > 0xFFFFFFFF) throw const FormatException('Joined video too long');
        view.setUint32(f.tfdtTimeAt, decodeTime);
      }
      fragments
        ..add(moof)
        ..addAll(f.rest);
      references.add((moof.length + f.rest.fold(0, (n, b) => n + b.length), f.duration));
    }
    offset += clip.duration;
  }

  return [
    first.ftyp,
    _moovWithDuration(first, offset),
    if (references.length <= 0xFFFF) _sidx(first.trackId, first.timescale, references),
    ...fragments,
  ];
}

bool _sameBytes(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// A copy of [clip]'s `moov` with the movie, track and fragment durations set to [total]
/// (in the media timescale; the movie header converts it to its own).
Uint8List _moovWithDuration(_Clip clip, int total) {
  final moov = Uint8List.fromList(clip.moov);
  final data = ByteData.sublistView(moov);
  void put(int at, int version, int value) {
    if (version == 1) {
      data.setUint32(at, value ~/ 0x100000000);
      data.setUint32(at + 4, value % 0x100000000);
    } else {
      if (value > 0xFFFFFFFF) throw const FormatException('Joined video too long');
      data.setUint32(at, value);
    }
  }

  for (final b in _walk(data, _Box('moov', 0, 8, moov.length), const {'trak', 'mdia', 'mvex'})) {
    final version = data.getUint8(b.body);
    switch (b.type) {
      case 'mvhd':
        final timescale = data.getUint32(b.body + (version == 1 ? 20 : 12));
        put(b.body + (version == 1 ? 24 : 16), version, total * timescale ~/ clip.timescale);
      case 'tkhd':
        final timescale = _movieTimescale(data, moov.length);
        put(b.body + (version == 1 ? 28 : 20), version, total * timescale ~/ clip.timescale);
      case 'mdhd':
        put(b.body + (version == 1 ? 24 : 16), version, total);
      case 'mehd':
        put(b.body + 4, version, total);
    }
  }
  return moov;
}

int _movieTimescale(ByteData moov, int end) {
  final mvhd = _boxes(moov, 8, end).firstWhere((b) => b.type == 'mvhd');
  return moov.getUint32(mvhd.body + (moov.getUint8(mvhd.body) == 1 ? 20 : 12));
}

/// `sidx` v0 with one reference per fragment, each starting with a keyframe (as the Camera cuts).
Uint8List _sidx(int trackId, int timescale, List<(int, int)> references) {
  final size = 32 + 12 * references.length;
  final data = ByteData(size)
    ..setUint32(0, size)
    ..setUint32(4, _fourcc('sidx'))
    ..setUint32(8, 0) // version, flags
    ..setUint32(12, trackId)
    ..setUint32(16, timescale)
    ..setUint32(20, 0) // earliest presentation time
    ..setUint32(24, 0) // first offset: the fragments follow
    ..setUint16(28, 0)
    ..setUint16(30, references.length);
  for (final (i, (bytes, duration)) in references.indexed) {
    final at = 32 + 12 * i;
    data
      ..setUint32(at, bytes & 0x7FFFFFFF)
      ..setUint32(at + 4, duration)
      ..setUint32(at + 8, 0x90000000); // starts with SAP, type 1
  }
  return data.buffer.asUint8List();
}

int _fourcc(String s) => s.codeUnits.fold(0, (v, c) => (v << 8) | c);

class _Box {
  const _Box(this.type, this.start, this.body, this.end);

  final String type;
  final int start;

  /// Offset of the payload (after size, type and any 64-bit size).
  final int body;
  final int end;
}

Iterable<_Box> _boxes(ByteData data, int from, int to) sync* {
  var at = from;
  while (at + 8 <= to) {
    var size = data.getUint32(at);
    final type = String.fromCharCodes([for (var i = 4; i < 8; i++) data.getUint8(at + i)]);
    var header = 8;
    if (size == 1) {
      if (at + 16 > to) throw const FormatException('Truncated box');
      size = data.getUint32(at + 8) * 0x100000000 + data.getUint32(at + 12);
      header = 16;
    } else if (size == 0) {
      size = to - at;
    }
    if (size < header || at + size > to) throw FormatException('Bad $type box');
    yield _Box(type, at, at + header, at + size);
    at += size;
  }
}

/// Every box under [parent], descending into the [containers] (and their own containers).
Iterable<_Box> _walk(ByteData data, _Box parent, Set<String> containers) sync* {
  for (final b in _boxes(data, parent.body, parent.end)) {
    yield b;
    if (containers.contains(b.type)) yield* _walk(data, b, containers);
  }
}

class _Fragment {
  _Fragment({
    required this.moof,
    required this.mfhdSequenceAt,
    required this.tfdtVersion,
    required this.tfdtTimeAt,
    required this.decodeTime,
    required this.duration,
  });

  final Uint8List moof;

  /// Byte offsets inside [moof].
  final int mfhdSequenceAt;
  final int tfdtVersion;
  final int tfdtTimeAt;
  final int decodeTime;

  /// Sum of the sample durations, in the media timescale.
  final int duration;

  /// The boxes after the `moof` up to the next one: its `mdat`.
  final List<Uint8List> rest = [];
}

class _Clip {
  _Clip(this.ftyp, this.moov, this.stsd, this.timescale, this.trackId, this.defaultDuration);

  final Uint8List ftyp;
  final Uint8List moov;
  final Uint8List stsd;
  final int timescale;
  final int trackId;
  final int defaultDuration;
  final List<_Fragment> fragments = [];

  /// Decode time of the first fragment.
  int get start => fragments.first.decodeTime;

  /// From the first sample to the end of the last one.
  int get duration => fragments.last.decodeTime + fragments.last.duration - start;

  factory _Clip.parse(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    Uint8List? ftyp;
    _Clip? clip;
    for (final box in _boxes(data, 0, bytes.length)) {
      final slice = Uint8List.sublistView(bytes, box.start, box.end);
      switch (box.type) {
        case 'ftyp':
          ftyp = slice;
        case 'moov':
          clip = _readMoov(data, box, ftyp ?? Uint8List(0), slice);
        case 'moof':
          if (clip == null) throw const FormatException('moof before moov');
          clip.fragments.add(_readMoof(data, box, slice, clip.defaultDuration));
        case 'sidx' || 'free' || 'skip' || 'styp':
          break;
        default:
          if (clip == null || clip.fragments.isEmpty) {
            if (box.type == 'mdat') throw const FormatException('mdat before moof');
            break;
          }
          clip.fragments.last.rest.add(slice);
      }
    }
    if (clip == null || clip.fragments.isEmpty) throw const FormatException('No fragments in the clip');
    if (clip.ftyp.isEmpty) throw const FormatException('No ftyp in the clip');
    return clip;
  }

  static _Clip _readMoov(ByteData data, _Box moov, Uint8List ftyp, Uint8List slice) {
    final traks = _boxes(data, moov.body, moov.end).where((b) => b.type == 'trak').toList();
    if (traks.length != 1) throw const IncompatibleClipsException('Not a single-track clip');
    int? timescale;
    int? trackId;
    Uint8List? stsd;
    var defaultDuration = 0;
    for (final b in _walk(data, moov, const {'trak', 'mdia', 'minf', 'stbl', 'mvex'})) {
      final version = data.getUint8(b.body);
      switch (b.type) {
        case 'tkhd':
          trackId = data.getUint32(b.body + (version == 1 ? 20 : 12));
        case 'mdhd':
          timescale = data.getUint32(b.body + (version == 1 ? 20 : 12));
        case 'stsd':
          stsd = Uint8List.sublistView(slice, b.start - moov.start, b.end - moov.start);
        case 'trex':
          defaultDuration = data.getUint32(b.body + 12);
      }
    }
    if (timescale == null || timescale == 0 || trackId == null || stsd == null) {
      throw const FormatException('Incomplete moov');
    }
    return _Clip(ftyp, slice, stsd, timescale, trackId, defaultDuration);
  }

  static _Fragment _readMoof(ByteData data, _Box moof, Uint8List slice, int trexDuration) {
    int? sequenceAt;
    int? tfdtAt;
    var tfdtVersion = 0;
    var decodeTime = 0;
    var duration = 0;
    var trafs = 0;
    for (final b in _boxes(data, moof.body, moof.end)) {
      if (b.type == 'mfhd') sequenceAt = b.body + 4 - moof.start;
      if (b.type != 'traf') continue;
      if (++trafs > 1) throw const IncompatibleClipsException('Not a single-track clip');
      var defaultDuration = trexDuration;
      for (final t in _boxes(data, b.body, b.end)) {
        final version = data.getUint8(t.body);
        final flags = data.getUint32(t.body) & 0xFFFFFF;
        switch (t.type) {
          case 'tfhd':
            // An absolute base offset would point into the old file.
            if (flags & 0x01 != 0) throw const FormatException('tfhd with base-data-offset');
            var at = t.body + 8;
            if (flags & 0x02 != 0) at += 4; // sample-description-index
            if (flags & 0x08 != 0) defaultDuration = data.getUint32(at);
          case 'tfdt':
            tfdtVersion = version;
            tfdtAt = t.body + 4 - moof.start;
            decodeTime = version == 1
                ? data.getUint32(t.body + 4) * 0x100000000 + data.getUint32(t.body + 8)
                : data.getUint32(t.body + 4);
          case 'trun':
            final count = data.getUint32(t.body + 4);
            var at = t.body + 8;
            if (flags & 0x01 != 0) at += 4; // data-offset
            if (flags & 0x04 != 0) at += 4; // first-sample-flags
            final perSample = [0x100, 0x200, 0x400, 0x800].where((f) => flags & f != 0).length * 4;
            if (flags & 0x100 == 0) {
              duration += count * defaultDuration;
            } else {
              for (var i = 0; i < count; i++) {
                duration += data.getUint32(at + i * perSample);
              }
            }
        }
      }
    }
    if (sequenceAt == null || tfdtAt == null) throw const FormatException('moof without mfhd or tfdt');
    return _Fragment(
      moof: slice,
      mfhdSequenceAt: sequenceAt,
      tfdtVersion: tfdtVersion,
      tfdtTimeAt: tfdtAt,
      decodeTime: decodeTime,
      duration: duration,
    );
  }
}
