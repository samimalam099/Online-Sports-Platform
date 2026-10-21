import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/tournaments/presentation/utils/live_match_scoring_utils.dart';

void main() {
  group('LiveMatchScoringUtils.normalizeSport', () {
    test('normalizes common sport names', () {
      expect(LiveMatchScoringUtils.normalizeSport('CRICKET'), 'Cricket');
      expect(LiveMatchScoringUtils.normalizeSport('soccer'), 'Football');
      expect(LiveMatchScoringUtils.normalizeSport('Basketball'), 'Basketball');
      expect(LiveMatchScoringUtils.normalizeSport('table tennis'), 'Table Tennis');
    });

    test('trims labels and preserves the existing fallback', () {
      expect(LiveMatchScoringUtils.normalizeSport('  tennis  '), 'Tennis');
      expect(LiveMatchScoringUtils.normalizeSport('unknown sport'), 'Cricket');
    });
  });

  group('LiveMatchScoringUtils.sportEmoji', () {
    test('returns the matching sport emoji', () {
      expect(LiveMatchScoringUtils.sportEmoji('Cricket'), '🏏');
      expect(LiveMatchScoringUtils.sportEmoji('Football'), '⚽');
      expect(LiveMatchScoringUtils.sportEmoji('Tennis'), '🎾');
    });

    test('uses the existing fallback for unknown sports', () {
      expect(LiveMatchScoringUtils.sportEmoji('unknown sport'), '🎯');
    });
  });
}
