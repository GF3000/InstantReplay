import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/labels.dart';
import '../../library/library_providers.dart';

/// The tag the coach puts on a clip (UX §3.5), one per clip. Viewer-local: the Camera never sees
/// tags.
@immutable
class ViewerTag {
  const ViewerTag({required this.id, this.name, required this.color});

  factory ViewerTag.fromJson(Map<String, dynamic> j) =>
      ViewerTag(id: j['id'] as String, name: j['name'] as String?, color: j['color'] as int);

  final String id;

  /// What the user typed; null for an untouched default or built-in label, which shows its
  /// localized name.
  final String? name;

  /// ARGB.
  final int color;

  Color get colour => Color(color);

  String label(AppLocalizations l10n) => name ?? builtInLabel(l10n, id) ?? id;

  ViewerTag copyWith({String? name, int? color}) =>
      ViewerTag(id: id, name: name ?? this.name, color: color ?? this.color);

  Map<String, dynamic> toJson() => {'id': id, if (name != null) 'name': name, 'color': color};

  @override
  bool operator ==(Object other) => other is ViewerTag && other.id == id && other.name == name && other.color == color;

  @override
  int get hashCode => Object.hash(id, name, color);
}

/// Colours offered by the tag editor; readable on the dark theme.
const tagPalette = <int>[
  0xFF43A047, // green
  0xFFE53935, // red
  0xFF1E88E5, // blue
  0xFFFFB300, // amber
  0xFF8E24AA, // purple
  0xFF00ACC1, // cyan
  0xFFF4511E, // orange
  0xFFD81B60, // pink
  0xFF9E9E9E, // grey
];

/// The tag set, in display order. On Android with a library session these are the tags of the
/// session's template, kept in the library; otherwise (web) they live in shared_preferences
/// (localStorage on web).
class TagsNotifier extends Notifier<List<ViewerTag>> {
  static const storageKey = 'viewer.tags';
  static const good = 'good';
  static const bad = 'bad';
  static const other = 'other';
  static const defaults = [
    ViewerTag(id: good, color: 0xFF43A047),
    ViewerTag(id: bad, color: 0xFFE53935),
    ViewerTag(id: other, color: 0xFF1E88E5),
  ];

  @override
  List<ViewerTag> build() {
    if (ref.watch(activeSessionProvider) case final session?) return session.tags;
    final raw = ref.watch(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return defaults;
    try {
      return [for (final j in jsonDecode(raw) as List<dynamic>) ViewerTag.fromJson(j as Map<String, dynamic>)];
    } catch (_) {
      return defaults;
    }
  }

  ViewerTag? byId(String? id) => id == null ? null : state.where((t) => t.id == id).firstOrNull;

  /// Adds a tag at the end and returns it.
  ViewerTag add(String name, int color) {
    final tag = ViewerTag(id: const Uuid().v4(), name: name.trim(), color: color);
    _set([...state, tag]);
    return tag;
  }

  void update(String id, {String? name, int? color}) =>
      _set([for (final t in state) t.id == id ? t.copyWith(name: name?.trim(), color: color) : t]);

  void remove(String id) => _set([
        for (final t in state)
          if (t.id != id) t,
      ]);

  /// Undo of [remove]: clips keep the tag id, so they get their tag back.
  void restore(ViewerTag tag, int index) {
    if (state.any((t) => t.id == tag.id)) return;
    _set([...state]..insert(index.clamp(0, state.length), tag));
  }

  /// Moves the tag at [oldIndex] so it ends up at [newIndex].
  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    list.insert(newIndex, list.removeAt(oldIndex));
    _set(list);
  }

  void _set(List<ViewerTag> tags) {
    state = tags;
    if (ref.read(activeSessionProvider) != null) {
      ref.read(activeSessionProvider.notifier).setTags(tags);
      return;
    }
    // On web this is localStorage, which can be full or unavailable (private mode): keep working
    // with the in-memory tags rather than failing.
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(storageKey, jsonEncode([for (final t in tags) t.toJson()]))
          .catchError((Object e) {
        debugPrint('Could not save tags: $e');
        return false;
      }),
    );
  }
}

final tagsProvider = NotifierProvider<TagsNotifier, List<ViewerTag>>(TagsNotifier.new);

/// The tags a clip can be given when it does not belong to the active session: those of its own
/// session's template (a clip reviewed from the library), and the players its session has used.
@immutable
class ClipLabelChoices {
  const ClipLabelChoices({this.tags = const [], this.players = const []});

  final List<ViewerTag> tags;

  /// Player names already used in the clip's session, most used first ([rankPlayers]).
  final List<String> players;
}

/// Labels of clips outside the active template, by id: the library fills it before opening a
/// clip of another session, so its tag still shows in the review.
class KnownLabelsNotifier extends Notifier<Map<String, ViewerTag>> {
  @override
  Map<String, ViewerTag> build() => const {};

  void addAll(Map<String, ViewerTag> labels) => state = {...state, ...labels};
}

final knownLabelsProvider = NotifierProvider<KnownLabelsNotifier, Map<String, ViewerTag>>(KnownLabelsNotifier.new);

/// Tag of each clip of this session, keyed by requestId so a clip can be tagged while it is still
/// recording or downloading. Session-only on web, like the clips themselves (D15); on Android a
/// resumed session's earlier clips bring their tags back from the library.
class ClipTagsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void set(String requestId, String? tagId) => state = {
        for (final e in state.entries)
          if (e.key != requestId) e.key: e.value,
        requestId: ?tagId,
      };

  /// Adds the tags of clips this screen did not tag itself (the earlier clips of a resumed
  /// session), leaving any tag already set alone.
  void seed(Map<String, String> tags) {
    final add = {
      for (final e in tags.entries)
        if (!state.containsKey(e.key)) e.key: e.value,
    };
    if (add.isNotEmpty) state = {...state, ...add};
  }
}

final clipTagsProvider = NotifierProvider<ClipTagsNotifier, Map<String, String>>(ClipTagsNotifier.new);

/// Who a play is about and a short note on it, both optional and typed freely.
@immutable
class ClipDetails {
  const ClipDetails({this.player, this.note});

  /// Trimmed; blank text becomes null.
  factory ClipDetails.of({String? player, String? note}) => ClipDetails(player: _clean(player), note: _clean(note));

  final String? player;
  final String? note;

  bool get isEmpty => player == null && note == null;

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  @override
  bool operator ==(Object other) => other is ClipDetails && other.player == player && other.note == note;

  @override
  int get hashCode => Object.hash(player, note);
}

/// Player and note of each clip of this session, keyed by requestId like [clipTagsProvider] and
/// written to the library the same way (Android).
class ClipDetailsNotifier extends Notifier<Map<String, ClipDetails>> {
  @override
  Map<String, ClipDetails> build() => const {};

  void set(String requestId, ClipDetails details) => state = {
    for (final e in state.entries)
      if (e.key != requestId) e.key: e.value,
    if (!details.isEmpty) requestId: details,
  };

  /// Adds the details of clips this screen did not edit itself, leaving any already set alone.
  void seed(Map<String, ClipDetails> details) {
    final add = {
      for (final e in details.entries)
        if (!state.containsKey(e.key) && !e.value.isEmpty) e.key: e.value,
    };
    if (add.isNotEmpty) state = {...state, ...add};
  }
}

final clipDetailsProvider = NotifierProvider<ClipDetailsNotifier, Map<String, ClipDetails>>(ClipDetailsNotifier.new);

/// The player and note of clip [requestId]; empty when it has none.
final clipDetailsOfProvider = Provider.family<ClipDetails, String>(
  (ref, requestId) => ref.watch(clipDetailsProvider.select((m) => m[requestId])) ?? const ClipDetails(),
);

/// Distinct player names (case ignored), most used first, then A–Z. Each is spelled as it was
/// most often; on a tie, capitalized wins, then the first seen.
List<String> rankPlayers(Iterable<String?> players) {
  final count = <String, int>{};
  final spellings = <String, Map<String, int>>{};
  for (final p in players) {
    final name = p?.trim();
    if (name == null || name.isEmpty) continue;
    final key = name.toLowerCase();
    count[key] = (count[key] ?? 0) + 1;
    final forms = spellings.putIfAbsent(key, () => {});
    forms[name] = (forms[name] ?? 0) + 1;
  }
  String spell(String key) {
    final forms = spellings[key]!.entries.toList();
    bool capital(String s) => s[0] != s[0].toLowerCase();
    var best = forms.first;
    for (final f in forms.skip(1)) {
      if (f.value > best.value || (f.value == best.value && capital(f.key) && !capital(best.key))) best = f;
    }
    return best.key;
  }

  final keys = count.keys.toList()
    ..sort((a, b) {
      final byCount = count[b]!.compareTo(count[a]!);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
  return [for (final k in keys) spell(k)];
}

/// The [players] a name being typed may be: any of whose words starts with [typed] (case and
/// accents ignored: "alv" finds "Álvaro"). All of them while nothing is typed; none once [typed]
/// is exactly one of them.
List<String> matchPlayers(List<String> players, String typed) {
  final t = foldText(typed.trim());
  if (t.isEmpty) return players;
  if (players.any((p) => foldText(p) == t)) return const [];
  return [
    for (final p in players)
      if (foldText(p).startsWith(t) || foldText(p).split(RegExp(r'\s+')).any((w) => w.startsWith(t))) p,
  ];
}

/// Lower case without accents, for matching names and searching.
String foldText(String s) {
  const from = 'áàäâãåéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaaeeeeiiiiooooouuuunc';
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}


/// The tag of clip [requestId], or null if untagged. A tag deleted from the template still shows
/// in a library session (Android), where the library keeps it.
final clipTagProvider = Provider.family<ViewerTag?, String>((ref, requestId) {
  final id = ref.watch(clipTagsProvider.select((m) => m[requestId]));
  if (id == null) return null;
  return ref.watch(tagsProvider).where((t) => t.id == id).firstOrNull ??
      ref.watch(knownLabelsProvider)[id] ??
      (ref.watch(activeSessionProvider) != null ? (ref.watch(libraryLabelsProvider).value ?? const {})[id] : null);
});

/// The post-save tag bar (UX §3.2): offers the tags for the newest save for [visibleFor], then fades.
/// State is the requestId being offered, or null when the bar is hidden.
class PostSaveTagBarNotifier extends Notifier<String?> {
  static const visibleFor = Duration(seconds: 6);

  Timer? _timer;

  @override
  String? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// A new save replaces the bar for the newest clip.
  void show(String requestId) {
    _timer?.cancel();
    state = requestId;
    _timer = Timer(visibleFor, dismiss);
  }

  void dismiss() {
    _timer?.cancel();
    _timer = null;
    state = null;
  }

  void pick(String tagId) {
    final requestId = state;
    if (requestId == null) return;
    ref.read(clipTagsProvider.notifier).set(requestId, tagId);
    dismiss();
  }
}

final postSaveTagBarProvider = NotifierProvider<PostSaveTagBarNotifier, String?>(PostSaveTagBarNotifier.new);
