import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instant_replay/features/viewer/clips/clip_zip.dart';
import 'package:instant_replay/features/viewer/clips/fmp4_concat.dart';
import 'package:instant_replay/features/viewer/player/frame_timeline.dart';

const timescale = 90000;

void main() {
  group('concatFmp4', () {
    test('joins Camera clips back to back into one playable timeline', () {
      final a = clip([List.filled(30, 3000), List.filled(30, 3000)], fill: 0xA1); // 2 s
      final b = clip([List.filled(15, 3000)], fill: 0xB2, startTicks: 450000); // 0.5 s, cut later in the buffer
      final joined = join(concatFmp4([a, b]));

      final timeline = FrameTimeline.parse(joined);
      expect(timeline.length, 75);
      expect(timeline.start(59), const Duration(microseconds: 1966667));
      expect(timeline.start(60), const Duration(seconds: 2), reason: 'the second clip starts where the first ends');
      expect(timeline.duration, const Duration(milliseconds: 2500));

      final boxes = topLevel(joined);
      expect(boxes.map((b) => b.type), ['ftyp', 'moov', 'sidx', 'moof', 'mdat', 'moof', 'mdat', 'moof', 'mdat']);
      // Fragments renumbered 1..n.
      expect([for (final m in boxes.where((b) => b.type == 'moof')) u32At(joined, m.start + 20)], [1, 2, 3]);
      // Samples untouched, in order.
      final mdats = boxes.where((b) => b.type == 'mdat').toList();
      expect(joined[mdats[1].start + 8], 0xA1);
      expect(joined[mdats[2].start + 8], 0xB2);
    });

    test('sets the total duration in the headers and indexes every fragment', () {
      final joined = join(
        concatFmp4([
          clip([List.filled(30, 3000)]),
          clip([List.filled(30, 3000)]),
          clip([List.filled(10, 3000)]),
        ]),
      );
      final total = 70 * 3000;
      final moov = topLevel(joined).firstWhere((b) => b.type == 'moov');
      expect(u32At(joined, find(joined, moov, 'mvhd') + 16), total);
      expect(u32At(joined, find(joined, moov, 'tkhd') + 20), total);
      expect(u32At(joined, find(joined, moov, 'mdhd') + 16), total);
      expect(u32At(joined, find(joined, moov, 'mehd') + 4), total);

      final sidx = topLevel(joined).firstWhere((b) => b.type == 'sidx');
      expect(u32At(joined, sidx.start + 12), 1, reason: 'reference id = track id');
      expect(u32At(joined, sidx.start + 16), timescale);
      expect(joined[sidx.start + 30] << 8 | joined[sidx.start + 31], 3);
      final fragments = topLevel(joined).where((b) => b.type == 'moof' || b.type == 'mdat').toList();
      for (var i = 0; i < 3; i++) {
        final ref = sidx.start + 32 + 12 * i;
        expect(u32At(joined, ref), fragments[2 * i].size + fragments[2 * i + 1].size);
      }
      expect([for (var i = 0; i < 3; i++) u32At(joined, sidx.start + 36 + 12 * i)], [90000, 90000, 30000]);
    });

    test('a single clip still plays whole', () {
      final a = clip([List.filled(30, 3000)]);
      expect(FrameTimeline.parse(join(concatFmp4([a]))).length, 30);
    });

    test('uses the trex default duration when trun has none', () {
      final joined = join(
        concatFmp4([
          clip([List.filled(4, 3000)], perSampleDuration: false),
          clip([List.filled(4, 3000)], perSampleDuration: false),
        ]),
      );
      expect(FrameTimeline.parse(joined).start(4), const Duration(microseconds: 133333));
    });

    test('refuses clips recorded with other video settings', () {
      expect(
        () => concatFmp4([
          clip([List.filled(3, 3000)]),
          clip([List.filled(3, 3000)], width: 1280),
        ]),
        throwsA(isA<IncompatibleClipsException>()),
      );
    });

    test('rejects a file that is not a Camera clip', () {
      expect(() => concatFmp4([Uint8List(3)]), throwsFormatException);
      expect(() => concatFmp4(const []), throwsArgumentError);
    });
  });

  group('zipClips', () {
    test('stores each clip under its own name', () {
      final zip = zipClips([
        (name: 'Gol · 12:41.mp4', bytes: Uint8List.fromList([1, 2, 3])),
        (name: 'Gol · 12:41.mp4', bytes: Uint8List.fromList([4, 5])),
        (name: 'Clip.mp4', bytes: Uint8List.fromList([6])),
      ]);
      final archive = ZipDecoder().decodeBytes(zip);
      expect(archive.files.map((f) => f.name), ['Gol · 12:41.mp4', 'Gol · 12:41 (2).mp4', 'Clip.mp4']);
      expect(archive.files[1].content, [4, 5]);
      expect(archive.files.every((f) => f.compression == CompressionType.none), isTrue);
    });
  });
}

Uint8List join(List<Uint8List> parts) => Uint8List.fromList([for (final p in parts) ...p]);

typedef TopBox = ({String type, int start, int size});

List<TopBox> topLevel(Uint8List bytes) {
  final out = <TopBox>[];
  for (var at = 0; at < bytes.length;) {
    final size = u32At(bytes, at);
    out.add((type: String.fromCharCodes(bytes.sublist(at + 4, at + 8)), start: at, size: size));
    at += size;
  }
  return out;
}

/// Offset of the payload (version and flags) of the first [type] box inside [parent].
int find(Uint8List bytes, TopBox parent, String type) {
  final pattern = type.codeUnits;
  for (var i = parent.start + 8; i < parent.start + parent.size - 4; i++) {
    if (List.generate(4, (k) => bytes[i + k]).join(',') == pattern.join(',')) return i + 4;
  }
  throw StateError('no $type');
}

int u32At(Uint8List b, int at) => b[at] << 24 | b[at + 1] << 16 | b[at + 2] << 8 | b[at + 3];

/// A clip laid out like the Camera's (Fmp4.kt): ftyp, moov (with stsd and mehd), sidx, then
/// moof+mdat per fragment. [startTicks] is the first fragment's decode time (the Camera rebases
/// to 0, but the joiner must not rely on it).
Uint8List clip(
  List<List<int>> fragments, {
  int width = 1920,
  int fill = 0xAB,
  int startTicks = 0,
  bool perSampleDuration = true,
}) {
  final total = fragments.fold(0, (n, f) => n + f.fold(0, (a, b) => a + b));
  final out = <int>[
    ...box('ftyp', [...ascii('isom'), ...u32(0x200), ...ascii('isom')]),
    ...box('moov', [
      ...box('mvhd', [...u32(0), ...u32(0), ...u32(0), ...u32(timescale), ...u32(total), ...List.filled(80, 0)]),
      ...box('trak', [
        ...box('tkhd', [...u32(3), ...u32(0), ...u32(0), ...u32(1), ...u32(0), ...u32(total), ...List.filled(60, 0)]),
        ...box('mdia', [
          ...box('mdhd', [...u32(0), ...u32(0), ...u32(0), ...u32(timescale), ...u32(total), ...u32(0)]),
          ...box('minf', [
            ...box('stbl', [
              ...box('stsd', [
                ...u32(0),
                ...u32(1),
                ...box('avc1', [...List.filled(24, 0), ...u16(width), ...u16(1080), ...List.filled(50, 0)]),
              ]),
            ]),
          ]),
        ]),
      ]),
      ...box('mvex', [
        ...box('mehd', [...u32(0), ...u32(total)]),
        ...box('trex', [...u32(0), ...u32(1), ...u32(1), ...u32(3000), ...u32(0), ...u32(0)]),
      ]),
    ]),
    ...box('sidx', [...u32(0), ...List.filled(20, 0)]),
  ];
  var decode = startTicks;
  for (final (seq, durations) in fragments.indexed) {
    final flags = 0x001 | (perSampleDuration ? 0x100 : 0) | 0x200 | 0x400;
    out.addAll(
      box('moof', [
        ...box('mfhd', [...u32(0), ...u32(seq + 1)]),
        ...box('traf', [
          ...box('tfhd', [...u32(0x020000), ...u32(1)]),
          ...box('tfdt', [...u32(0x01000000), ...u64(decode)]),
          ...box('trun', [
            ...u32(flags),
            ...u32(durations.length),
            ...u32(0),
            for (final d in durations) ...[if (perSampleDuration) ...u32(d), ...u32(4), ...u32(0)],
          ]),
        ]),
      ]),
    );
    out.addAll(box('mdat', List.filled(4 * durations.length, fill)));
    decode += durations.fold(0, (a, b) => a + b);
  }
  return Uint8List.fromList(out);
}

List<int> box(String type, List<int> body) => [...u32(8 + body.length), ...ascii(type), ...body];
List<int> ascii(String s) => s.codeUnits;
List<int> u16(int v) => [v >> 8 & 0xFF, v & 0xFF];
List<int> u32(int v) => [v >> 24 & 0xFF, v >> 16 & 0xFF, v >> 8 & 0xFF, v & 0xFF];
List<int> u64(int v) => [...u32(v >> 32), ...u32(v & 0xFFFFFFFF)];
