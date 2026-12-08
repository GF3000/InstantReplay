import 'package:flutter/foundation.dart';

/// A non-destructive trim (SPEC D13, §5.3): the part of a clip to play and export, in ms from the
/// start of its file. The file itself is never changed; resetting the trim gives the whole clip
/// back.
///
/// [endMs] null means "to the end of the clip".
@immutable
class ClipTrim {
  const ClipTrim({this.startMs = 0, this.endMs});

  /// The stored columns as a trim; null when the clip is not trimmed.
  static ClipTrim? fromColumns(int? startMs, int? endMs) {
    final trim = ClipTrim(startMs: startMs ?? 0, endMs: endMs);
    return trim.isWhole ? null : trim;
  }

  /// Shortest trim allowed: a few frames, so a range never collapses to nothing.
  static const minLengthMs = 200;

  final int startMs;
  final int? endMs;

  /// Keeps the whole clip.
  bool get isWhole => startMs <= 0 && endMs == null;

  Duration get start => Duration(milliseconds: startMs);

  /// Where the range ends in a clip of [total] length.
  Duration endIn(Duration total) {
    final end = endMs;
    return end == null || end > total.inMilliseconds ? total : Duration(milliseconds: end);
  }

  /// How long the trimmed clip lasts, in a clip of [total] length.
  Duration lengthIn(Duration total) {
    final length = endIn(total) - start;
    return length.isNegative ? Duration.zero : length;
  }

  /// The trimmed length of a clip of [totalMs], or null when its length is unknown.
  int? lengthMs(int? totalMs) {
    if (totalMs == null) return endMs == null ? null : endMs! - startMs;
    return lengthIn(Duration(milliseconds: totalMs)).inMilliseconds;
  }

  /// The range starts at [ms] in a clip of [total] length. A start at or past the end (less than
  /// [minLengthMs] before it) drops the end: the range then runs to the end of the clip.
  ClipTrim withStart(int ms, Duration total) {
    final totalMs = total.inMilliseconds;
    final start = ms.clamp(0, (totalMs - minLengthMs).clamp(0, totalMs));
    final end = endMs;
    return ClipTrim(startMs: start, endMs: end != null && end - start >= minLengthMs ? end : null);
  }

  /// The range ends at [ms] in a clip of [total] length (the clip's own end is stored as "to the
  /// end"). An end at or before the start (less than [minLengthMs] after it) drops the start: the
  /// range then begins at the start of the clip.
  ClipTrim withEnd(int ms, Duration total) {
    final totalMs = total.inMilliseconds;
    final end = ms.clamp(minLengthMs.clamp(0, totalMs), totalMs);
    return ClipTrim(startMs: end - startMs >= minLengthMs ? startMs : 0, endMs: end >= totalMs ? null : end);
  }

  @override
  bool operator ==(Object other) => other is ClipTrim && other.startMs == startMs && other.endMs == endMs;

  @override
  int get hashCode => Object.hash(startMs, endMs);

  @override
  String toString() => 'ClipTrim($startMs..${endMs ?? 'end'})';
}
