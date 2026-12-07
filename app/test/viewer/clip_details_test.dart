import 'package:flutter_test/flutter_test.dart';
import 'package:instant_replay/features/viewer/tags/tags.dart';

void main() {
  test('ClipDetails.of trims and turns blank text into null', () {
    expect(ClipDetails.of(player: '  Samuel ', note: '   '), const ClipDetails(player: 'Samuel'));
    expect(ClipDetails.of(player: '', note: null).isEmpty, isTrue);
  });

  test('rankPlayers: one per name (case ignored), most used first, then A–Z', () {
    expect(rankPlayers(['Bruno', 'samuel', null, 'Samuel', ' ', 'Ana', 'SAMUEL', 'bruno']), ['Samuel', 'Bruno', 'Ana']);
    // A tie between spellings: the capitalized one.
    expect(rankPlayers(['samuel', 'Samuel']), ['Samuel']);
  });

  test('matchPlayers: any word starting with what is typed; nothing once it is exact', () {
    const players = ['Samuel', 'Bruno', 'Ana Sánchez', 'Sara'];
    expect(matchPlayers(players, ''), players);
    expect(matchPlayers(players, 's'), ['Samuel', 'Ana Sánchez', 'Sara']);
    expect(matchPlayers(players, 'SA'), ['Samuel', 'Ana Sánchez', 'Sara']);
    expect(matchPlayers(players, 'sam'), ['Samuel']);
    expect(matchPlayers(players, 'samuel'), isEmpty);
    expect(matchPlayers(players, 'x'), isEmpty);
    expect(matchPlayers(['Álvaro', 'Íñigo'], 'alv'), ['Álvaro']);
    expect(matchPlayers(['Álvaro', 'Íñigo'], 'inigo'), isEmpty, reason: 'exact, accents aside');
  });

}
