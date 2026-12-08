import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

import '../../../core/ui/ir_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../viewer/clips/clip_store.dart';
import '../../viewer/clips/clip_trim.dart';
import '../../viewer/tags/tags.dart';
import '../../viewer/viewer_providers.dart';
import '../data/library_database.dart';

/// The columns the session's clip table sorts by.
enum ClipColumn { time, tag, player, note }

/// Wide enough for one column per field; narrower, each row stacks them beside the thumbnail.
const clipTableWideFrom = 600.0;

/// The column headings: tap one to sort by it, again to reverse it.
class ClipTableHeader extends StatelessWidget {
  const ClipTableHeader({
    super.key,
    required this.wide,
    required this.sort,
    required this.ascending,
    required this.onSort,
  });

  final bool wide;
  final ClipColumn sort;
  final bool ascending;
  final ValueChanged<ClipColumn> onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.ir;
    Widget heading(ClipColumn column, String label, {double? width, bool expand = false}) {
      final active = sort == column;
      final button = InkWell(
        key: ValueKey('library-sort-${column.name}'),
        borderRadius: BorderRadius.circular(4),
        onTap: () => onSort(column),
        child: Semantics(
          button: true,
          selected: active,
          label: l10n.libSortBy(label),
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: irMono(11, weight: FontWeight.w700, color: active ? c.signal : c.muted),
                    ),
                  ),
                  if (active) Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward, size: 14, color: c.signal),
                ],
              ),
            ),
          ),
        ),
      );
      if (expand) {
        return Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: button));
      }
      return SizedBox(
        width: width,
        child: Align(alignment: AlignmentDirectional.centerStart, child: button),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 2),
      child: Row(
        children: [
          SizedBox(width: (wide ? 112 : 92) + 10),
          if (wide) ...[
            heading(ClipColumn.time, l10n.libColTime, width: 84),
            heading(ClipColumn.tag, l10n.libColTag, width: 132),
            heading(ClipColumn.player, l10n.libColPlayer, width: 132),
            heading(ClipColumn.note, l10n.libColNote, expand: true),
            const SizedBox(width: 48),
          ] else ...[
            heading(ClipColumn.time, l10n.libColTime),
            heading(ClipColumn.tag, l10n.libColTag),
            heading(ClipColumn.player, l10n.libColPlayer),
          ],
        ],
      ),
    );
  }
}

/// One clip of the table: thumbnail (hold it to preview the play), time, tag, player and note,
/// and a button for the sheet that edits them. Tap to review; long-press elsewhere to select.
class ClipTableRow extends StatelessWidget {
  const ClipTableRow({
    super.key,
    required this.entry,
    required this.stored,
    required this.tag,
    required this.wide,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onEdit,
  });

  final ClipEntry entry;
  final StoredClip stored;
  final ViewerTag? tag;
  final bool wide;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.ir;
    final clip = entry.clip;
    final time = DateFormat.Hms(l10n.localeName).format(clip.requestedAt);
    final tagText = Text(
      tag?.label(l10n) ?? l10n.viewerClipNoTag,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: tag == null ? c.muted : c.text),
    );
    final player = clip.player == null
        ? null
        : Text(
            clip.player!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.text),
          );
    final note = clip.notes == null
        ? null
        : Text(
            clip.notes!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, color: c.muted),
          );
    final timeText = Text(
      time,
      maxLines: 1,
      style: irMono(13, weight: FontWeight.w500, color: c.muted),
    );

    final Widget fields = wide
        ? Row(
            children: [
              SizedBox(width: 84, child: timeText),
              SizedBox(
                width: 132,
                child: Row(
                  children: [
                    _Swatch(color: tag?.colour ?? c.lineStrong),
                    const SizedBox(width: 8),
                    Flexible(child: tagText),
                  ],
                ),
              ),
              SizedBox(
                width: 132,
                child: Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: player),
              ),
              Expanded(child: note ?? const SizedBox()),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _Swatch(color: tag?.colour ?? c.lineStrong),
                  const SizedBox(width: 8),
                  Expanded(child: tagText),
                  const SizedBox(width: 8),
                  timeText,
                ],
              ),
              ?player,
              ?note,
            ],
          );

    return Semantics(
      selected: selecting ? selected : null,
      child: Material(
        color: selected ? c.signalSoft : c.surface,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: c.line),
                left: BorderSide(color: selected ? c.signal : Colors.transparent, width: 3),
              ),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(11, 8, 4, 8),
            child: Row(
              children: [
                ClipPreviewThumbnail(
                  key: ValueKey('library-thumb-${clip.id}'),
                  stored: stored,
                  durationMs: clip.durationMs,
                  trim: ClipTrim.fromColumns(clip.trimStartMs, clip.trimEndMs),
                  width: wide ? 112 : 92,
                  tagColor: tag?.colour ?? c.lineStrong,
                  checkbox: selecting ? selected : null,
                  onTap: onTap,
                ),
                const SizedBox(width: 10),
                Expanded(child: fields),
                if (selecting)
                  const SizedBox(width: 8)
                else
                  IconButton(
                    key: ValueKey('library-edit-${clip.id}'),
                    tooltip: l10n.libEditDetails,
                    icon: Icon(Icons.edit_note, color: c.muted),
                    onPressed: onEdit,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 4,
    height: 18,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1)),
  );
}

/// A clip's thumbnail with its duration; holding it plays the end of the clip (where the play is)
/// large over the screen until the finger lifts. A [trim]med clip shows its trimmed length and
/// previews the end of its trimmed part. [checkbox] shows the selection state instead of
/// the play icon.
class ClipPreviewThumbnail extends ConsumerStatefulWidget {
  const ClipPreviewThumbnail({
    super.key,
    required this.stored,
    required this.durationMs,
    required this.width,
    required this.tagColor,
    required this.onTap,
    this.checkbox,
    this.trim,
  });

  final StoredClip stored;
  final int? durationMs;
  final ClipTrim? trim;
  final double width;
  final Color tagColor;
  final VoidCallback onTap;
  final bool? checkbox;

  @override
  ConsumerState<ClipPreviewThumbnail> createState() => _ClipPreviewThumbnailState();
}

class _ClipPreviewThumbnailState extends ConsumerState<ClipPreviewThumbnail> {
  OverlayEntry? _preview;

  void _show() {
    _hide();
    final entry = OverlayEntry(
      builder: (_) => _PreviewOverlay(stored: widget.stored, durationMs: widget.durationMs, trim: widget.trim),
    );
    Overlay.of(context).insert(entry);
    _preview = entry;
  }

  void _hide() {
    _preview?.remove();
    _preview = null;
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.ir;
    final image = ref.watch(clipThumbnailProvider(widget.stored)).value;
    final seconds = (((widget.trim?.lengthMs(widget.durationMs) ?? widget.durationMs) ?? 0) / 1000).round();
    final checkbox = widget.checkbox;
    return GestureDetector(
      onTap: widget.onTap,
      onLongPressStart: checkbox == null ? (_) => _show() : null,
      onLongPressEnd: checkbox == null ? (_) => _hide() : null,
      onLongPressCancel: _hide,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: widget.width,
          height: widget.width * 9 / 16,
          child: ColoredBox(
            color: Color.alphaBlend(widget.tagColor.withValues(alpha: 0.28), c.surfaceHigh),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image != null) Image.memory(image, fit: BoxFit.cover, gaplessPlayback: true),
                if (checkbox != null)
                  Center(
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: checkbox ? c.signal : c.bg.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: checkbox ? c.signal : c.text, width: 2),
                      ),
                      child: checkbox ? Icon(Icons.check, size: 18, color: c.onSignal) : null,
                    ),
                  )
                else if (image == null)
                  Icon(Icons.play_circle_outline, size: 28, color: c.text.withValues(alpha: 0.8)),
                PositionedDirectional(
                  end: 3,
                  top: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      l10n.viewerClipDuration(seconds),
                      style: irMono(10, weight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
                Positioned(left: 0, right: 0, bottom: 0, height: 3, child: ColoredBox(color: widget.tagColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The held clip, playing muted and looping over a dimmed screen. It starts a few seconds before
/// the end: a replay clip ends just after the play.
class _PreviewOverlay extends StatefulWidget {
  const _PreviewOverlay({required this.stored, required this.durationMs, this.trim});

  final StoredClip stored;
  final int? durationMs;
  final ClipTrim? trim;

  /// How much of the end of the clip it shows.
  static const tail = Duration(seconds: 5);

  @override
  State<_PreviewOverlay> createState() => _PreviewOverlayState();
}

class _PreviewOverlayState extends State<_PreviewOverlay> {
  VideoPlayerController? _player;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    final player = widget.stored.createPlayer();
    _player = player;
    try {
      await player.initialize();
      if (!mounted) return;
      await player.setVolume(0);
      final trim = widget.trim;
      final length = player.value.duration;
      final start = trim?.start ?? Duration.zero;
      final end = trim?.endIn(length) ?? length;
      final from = end - _PreviewOverlay.tail;
      final loopFrom = from > start ? from : start;
      if (trim == null) {
        await player.setLooping(true);
      } else {
        // Loops the end of the trimmed part (the player reports its position twice a second).
        var looping = false;
        player.addListener(() {
          final v = player.value;
          if (looping || !((v.isPlaying && v.position >= end) || v.isCompleted)) return;
          looping = true;
          unawaited(player.seekTo(loopFrom).then((_) => player.play()).whenComplete(() => looping = false));
        });
      }
      if (loopFrom > Duration.zero) await player.seekTo(loopFrom);
      await player.play();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Preview failed: $e');
    }
  }

  @override
  void dispose() {
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ir;
    final size = MediaQuery.sizeOf(context);
    final player = _player;
    final ready = player != null && player.value.isInitialized;
    final width = (size.width * 0.86).clamp(0.0, 640.0);
    return IgnorePointer(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.6),
        child: Center(
          child: Container(
            key: const ValueKey('library-preview'),
            width: width,
            decoration: BoxDecoration(
              color: c.surfaceHigh,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: c.lineStrong),
            ),
            clipBehavior: Clip.antiAlias,
            child: AspectRatio(
              aspectRatio: ready ? player.value.aspectRatio : 16 / 9,
              child: ready ? VideoPlayer(player) : const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ),
    );
  }
}
