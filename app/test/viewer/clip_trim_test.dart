import 'package:flutter_test/flutter_test.dart';
import 'package:instant_replay/features/viewer/clips/clip_trim.dart';

void main() {
  const total = Duration(seconds: 15);

  test('no columns, or a start of 0 and no end, is the whole clip', () {
    expect(ClipTrim.fromColumns(null, null), isNull);
    expect(ClipTrim.fromColumns(0, null), isNull);
    expect(ClipTrim.fromColumns(5000, null), const ClipTrim(startMs: 5000));
    expect(ClipTrim.fromColumns(null, 9000), const ClipTrim(endMs: 9000));
  });

  test('length and end inside a clip of a given length', () {
    const trim = ClipTrim(startMs: 5000);
    expect(trim.endIn(total), total);
    expect(trim.lengthIn(total), const Duration(seconds: 10));
    expect(trim.lengthMs(15000), 10000);
    expect(trim.lengthMs(null), isNull);
    expect(const ClipTrim(startMs: 2000, endMs: 12000).lengthMs(null), 10000);
    // An end past the clip (a shorter file than recorded) stops at the clip's end.
    expect(const ClipTrim(endMs: 20000).endIn(total), total);
  });

  test('marking a start keeps the end while it is after it, else runs to the end', () {
    const trim = ClipTrim(startMs: 1000, endMs: 11000);
    expect(trim.withStart(5000, total), const ClipTrim(startMs: 5000, endMs: 11000));
    expect(trim.withStart(12000, total), const ClipTrim(startMs: 12000));
    // Never closer to the clip's end than the minimum length.
    expect(trim.withStart(15000, total).startMs, 15000 - ClipTrim.minLengthMs);
    expect(trim.withStart(-5, total).startMs, 0);
  });

  test('marking an end keeps the start while it is before it, else starts at 0', () {
    const trim = ClipTrim(startMs: 5000);
    expect(trim.withEnd(12000, total), const ClipTrim(startMs: 5000, endMs: 12000));
    expect(trim.withEnd(3000, total), const ClipTrim(endMs: 3000));
    // The clip's own end is stored as "to the end".
    expect(trim.withEnd(15000, total), const ClipTrim(startMs: 5000));
    expect(const ClipTrim().withEnd(0, total).endMs, ClipTrim.minLengthMs);
  });
}
