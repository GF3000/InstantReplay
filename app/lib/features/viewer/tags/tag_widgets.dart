import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/ir_colors.dart';
import '../../../core/ui/ir_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/library_providers.dart';
import 'tag_editor_page.dart';
import 'tags.dart';

/// One tag as a tappable bordered button with its colour square. Selected: amber border and
/// fill, like every selection in the app.
class TagButton extends StatelessWidget {
  const TagButton({super.key, required this.tag, required this.onPressed, this.selected = false, this.large = false});

  final ViewerTag tag;
  final VoidCallback onPressed;
  final bool selected;

  /// Bigger target and text.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.ir;
    return Semantics(
      selected: selected,
      child: Material(
        key: ValueKey('tag-${tag.id}'),
        color: selected ? c.signalSoft : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: selected ? c.signal : c.lineStrong, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: large ? 56 : 48, minWidth: large ? 112 : 72),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: large ? 18 : 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ColourBar(colour: tag.colour, width: 6, height: large ? 24 : 20),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      tag.label(AppLocalizations.of(context)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: large ? 18 : 16, color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tag's colour as a small glowing bar (the "LED" of a tag key).
class _ColourBar extends StatelessWidget {
  const _ColourBar({required this.colour, required this.width, required this.height});

  final Color colour;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: colour,
      borderRadius: BorderRadius.circular(1),
      boxShadow: [BoxShadow(color: colour.withValues(alpha: 0.7), blurRadius: 8)],
    ),
  );
}

/// Sheet to choose the tag of clip [requestId] (or none) and to note who the play is about and
/// what happened. [choices] replaces the active session's tags and players for a clip of another
/// session (library review); that template is not editable from here.
///
/// Picking a tag closes it, like "Done"; what was typed is kept however it closes.
/// [focusPlayer] puts the cursor in the player field (the live panel's "Player / note").
Future<void> showClipTagPicker(
  BuildContext context,
  String requestId, {
  ClipLabelChoices? choices,
  bool focusPlayer = false,
}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      builder: (context) => _ClipSheet(requestId: requestId, choices: choices, focusPlayer: focusPlayer),
    );

class _ClipSheet extends ConsumerStatefulWidget {
  const _ClipSheet({required this.requestId, required this.choices, required this.focusPlayer});

  final String requestId;
  final ClipLabelChoices? choices;
  final bool focusPlayer;

  @override
  ConsumerState<_ClipSheet> createState() => _ClipSheetState();
}

class _ClipSheetState extends ConsumerState<_ClipSheet> {
  late final ClipDetailsNotifier _details;
  late final ClipDetails _initial;
  late final TextEditingController _player;
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    _details = ref.read(clipDetailsProvider.notifier);
    _initial = ref.read(clipDetailsOfProvider(widget.requestId));
    _player = TextEditingController(text: _initial.player)..addListener(() => setState(() {}));
    _note = TextEditingController(text: _initial.note);
  }

  @override
  void dispose() {
    // Saved however the sheet closes: a tag, Done, a swipe down or Back. Providers cannot change
    // while the tree is being torn down, so just after.
    final details = ClipDetails.of(player: _player.text, note: _note.text);
    if (details != _initial) {
      final (notifier, requestId) = (_details, widget.requestId);
      Future.microtask(() => notifier.set(requestId, details));
    }
    _player.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setTag(String? id) {
    ref.read(clipTagsProvider.notifier).set(widget.requestId, id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.ir;
    final choices = widget.choices;
    final List<ViewerTag> tags = choices?.tags ?? ref.watch(tagsProvider);
    final current = ref.watch(clipTagsProvider.select((m) => m[widget.requestId]));
    final List<String> players = choices?.players ?? ref.watch(livePlayersProvider);
    final suggestions = matchPlayers(players, _player.text).take(12).toList();
    // Scrolls when a big template does not fit (a phone in landscape), and above the keyboard.
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(child: Text(l10n.viewerClipChangeTag, style: Theme.of(context).textTheme.titleLarge)),
              TextButton(
                key: const ValueKey('clip-sheet-done'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.clipSheetDone),
              ),
            ]),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in tags) TagButton(tag: t, selected: t.id == current, onPressed: () => _setTag(t.id)),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(72, 48),
                    side: BorderSide(color: current == null ? c.signal : c.lineStrong, width: current == null ? 2 : 1),
                    backgroundColor: current == null ? c.signalSoft : null,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  onPressed: () => _setTag(null),
                  icon: Icon(Icons.label_off_outlined, color: c.muted),
                  label: Text(l10n.viewerClipNoTag),
                ),
              ],
            ),
            if (choices == null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    navigator.pop();
                    navigator.push(TagEditorPage.route());
                  },
                  icon: const Icon(Icons.edit),
                  label: Text(l10n.viewerTagsEdit),
                ),
              )
            else
              const SizedBox(height: 16),
            TextField(
              key: const ValueKey('clip-player'),
              controller: _player,
              autofocus: widget.focusPlayer,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: l10n.clipPlayer,
                prefixIcon: const Icon(Icons.person_outline),
                counterText: '',
                suffixIcon: _player.text.isEmpty
                    ? null
                    : IconButton(tooltip: l10n.clipClear, icon: const Icon(Icons.clear), onPressed: _player.clear),
              ),
            ),
            // The session's players that fit what is typed: a tap fills the field.
            if (suggestions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in suggestions)
                      ActionChip(
                        key: ValueKey('clip-player-suggestion-$p'),
                        avatar: const Icon(Icons.person, size: 18),
                        label: Text(p),
                        onPressed: () => _player.value = TextEditingValue(
                          text: p,
                          selection: TextSelection.collapsed(offset: p.length),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('clip-note'),
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 3,
              maxLength: 140,
              decoration: InputDecoration(labelText: l10n.clipNote, prefixIcon: const Icon(Icons.notes)),
            ),
          ],
        ),
      ),
    );
  }
}

/// After a save, a panel over the live view for [PostSaveTagBarNotifier.visibleFor] with an amber
/// countdown and one key per tag (UX §3.2). [dropDown] (phone portrait): it drops from the top
/// of the live view; otherwise it slides in at its bottom-left corner. The keys wrap over the
/// panel and it scrolls, so long tag sets need no sideways scrolling; Save and the quick choices
/// stay free for the next play. Picking a tag (or "No tag") hides it.
class PostSaveTagPanel extends ConsumerWidget {
  const PostSaveTagPanel({super.key, this.dropDown = false});

  final bool dropDown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestId = ref.watch(postSaveTagBarProvider);
    final tags = ref.watch(tagsProvider);
    final show = requestId != null && tags.isNotEmpty;
    final still = MediaQuery.of(context).disableAnimations;
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: dropDown ? const Offset(0, -0.08) : const Offset(-0.06, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      layoutBuilder: (current, previous) => Stack(
        alignment: dropDown ? AlignmentDirectional.topStart : AlignmentDirectional.bottomStart,
        children: [...previous, ?current],
      ),
      child: show ? _Panel(key: ValueKey(requestId), tags: tags) : null,
    );
  }
}

class _Panel extends ConsumerWidget {
  const _Panel({super.key, required this.tags});

  final List<ViewerTag> tags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.ir;
    final bar = ref.read(postSaveTagBarProvider.notifier);
    return Material(
      key: const ValueKey('viewer-tag-panel'),
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: c.lineStrong),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shadowColor: Colors.black,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Time left before the panel goes away.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: PostSaveTagBarNotifier.visibleFor,
            builder: (_, v, _) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: v,
                child: Container(height: 3, color: c.signal),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 0),
            child: LayoutBuilder(
              builder: (context, box) {
                // The full sheet for this clip, cursor in the player field; the panel goes.
                void details() {
                  final requestId = ref.read(postSaveTagBarProvider);
                  if (requestId == null) return;
                  showClipTagPicker(context, requestId, focusPlayer: true);
                  bar.dismiss();
                }

                // A narrow panel (phone) keeps the room for the title: the button is an icon.
                final compact = box.maxWidth < 420;
                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.liveTagPanelTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (compact)
                      IconButton(
                        key: const ValueKey('viewer-tag-panel-details'),
                        tooltip: l10n.liveTagPanelDetails,
                        onPressed: details,
                        icon: const Icon(Icons.edit_note),
                      )
                    else
                      TextButton.icon(
                        key: const ValueKey('viewer-tag-panel-details'),
                        style: TextButton.styleFrom(foregroundColor: c.text),
                        onPressed: details,
                        icon: const Icon(Icons.edit_note, size: 22),
                        label: Text(
                          l10n.liveTagPanelDetails,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    TextButton(
                      key: const ValueKey('viewer-tag-panel-close'),
                      style: TextButton.styleFrom(foregroundColor: c.muted),
                      onPressed: bar.dismiss,
                      child: Text(
                        l10n.viewerClipNoTag,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              key: const ValueKey('viewer-tag-bar'),
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: LayoutBuilder(
                builder: (context, box) {
                  // Two keys a row on a phone, four on a wider panel.
                  final columns = box.maxWidth >= 400 ? 4 : 2;
                  const gap = 6.0;
                  final width = ((box.maxWidth - gap * (columns - 1)) / columns).floorToDouble();
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final t in tags)
                        SizedBox(
                          width: width,
                          child: _TagKey(tag: t, stacked: columns > 2, onPressed: () => bar.pick(t.id)),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tag as a hardware key with a glowing colour bar: beside the name ([stacked] false) or above it.
class _TagKey extends StatelessWidget {
  const _TagKey({required this.tag, required this.stacked, required this.onPressed});

  final ViewerTag tag;
  final bool stacked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      tag.label(AppLocalizations.of(context)),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: stacked ? TextAlign.center : TextAlign.start,
      style: TextStyle(fontSize: stacked ? 15 : 17, fontWeight: FontWeight.w700),
    );
    return IrKey(
      key: ValueKey('tag-${tag.id}'),
      onPressed: onPressed,
      minHeight: 56,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      // Fills the key: IrKey lays its child out from the top-left corner.
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: stacked
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ColourBar(colour: tag.colour, width: 26, height: 5),
                  const SizedBox(height: 6),
                  label,
                ],
              )
            : Row(
                children: [
                  _ColourBar(colour: tag.colour, width: 6, height: 26),
                  const SizedBox(width: 10),
                  Expanded(child: label),
                ],
              ),
      ),
    );
  }
}
