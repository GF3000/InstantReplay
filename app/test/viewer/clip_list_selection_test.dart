import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instant_replay/core/preferences.dart';
import 'package:instant_replay/features/library/library_providers.dart';
import 'package:instant_replay/features/viewer/clips/clip_transfers.dart';
import 'package:instant_replay/features/viewer/ui/clip_list.dart';
import 'package:instant_replay/features/viewer/viewer_providers.dart';
import 'package:instant_replay/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

class _Clips extends ViewerClipsNotifier {
  @override
  List<SessionClip> build() => [
    for (final (i, id) in ['a', 'b'].indexed)
      SessionClip(
        requestId: id,
        clipId: 'c-$id',
        seconds: 10,
        requestedAt: DateTime(2026, 12, 2, 12, i),
        phase: SessionClipPhase.ready,
        stored: MemoryClip('c-$id', 10),
      ),
    SessionClip(requestId: 'c', seconds: 10, requestedAt: DateTime(2026, 12, 2, 12, 5), phase: SessionClipPhase.downloading),
  ];
}

/// The web Viewer (no library) selects session clips and exports them at once.
void main() {
  Future<void> pump(WidgetTester tester, {required bool library}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          libraryEnabledProvider.overrideWithValue(library),
          viewerClipsProvider.overrideWith(_Clips.new),
          // No library database here: no clip is trimmed.
          clipTrimsProvider.overrideWith((ref) => Stream.value(const {})),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ClipList()),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('selects ready clips and offers one video or a ZIP', (tester) async {
    await pump(tester, library: false);
    await tester.tap(find.byKey(const ValueKey('clips-select')));
    await tester.pump();
    expect(find.text('0 selected'), findsOneWidget);
    final export = find.byKey(const ValueKey('clips-export'));
    expect(tester.widget<ButtonStyleButton>(export).onPressed, isNull);

    // A tap on the row selects it; the clip still downloading cannot be selected.
    await tester.tap(find.byKey(const ValueKey('clip-row-a')));
    await tester.pump();
    expect(find.text('1 selected'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byKey(const ValueKey('clip-select-c'))).onChanged, isNull);

    await tester.tap(find.byKey(const ValueKey('clips-select-all')));
    await tester.pump();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(export);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('clips-export-joined')), findsOneWidget);
    expect(find.byKey(const ValueKey('clips-export-zip')), findsOneWidget);

    // Downloads exist only in the browser: here the export reports a failure instead of throwing.
    await tester.tap(find.byKey(const ValueKey('clips-export-zip')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 600)); // The "Exporting…" bar goes, the error comes.
    }
    expect(find.text("Couldn't export the clip"), findsOneWidget);
    expect(find.text('2 selected'), findsOneWidget, reason: 'a failed export keeps the selection');

    await tester.tap(find.byKey(const ValueKey('clips-select-cancel')));
    await tester.pump();
    expect(find.byKey(const ValueKey('clips-selection-bar')), findsNothing);
  });

  testWidgets('Android selects from the library instead', (tester) async {
    await pump(tester, library: true);
    expect(find.byKey(const ValueKey('clips-select')), findsNothing);
  });
}
