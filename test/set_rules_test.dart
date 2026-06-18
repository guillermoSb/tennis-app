import 'package:flutter_test/flutter_test.dart';
import 'package:tennis_pool_app/features/matches/domain/value_objects/set_sequence.dart';

void main() {
  group('SetRules.setsToWin', () {
    test('bo3 -> 2, bo5 -> 3', () {
      expect(SetRules.setsToWin(3), 2);
      expect(SetRules.setsToWin(5), 3);
    });
  });

  group('SetRules.validate (best of 5)', () {
    test('[1,2,1,1] is a valid 3-1 win for side 1', () {
      final r = SetRules.validate([1, 2, 1, 1], 5);
      expect(r.status, SequenceStatus.valid);
      expect(r.winner, MatchSide.one);
    });

    test('[1,1,1] is a valid 3-0', () {
      expect(SetRules.validate([1, 1, 1], 5).isValid, isTrue);
    });

    test('[1,1,1,2] is invalid — set 4 after a decided match', () {
      expect(SetRules.validate([1, 1, 1, 2], 5).isInvalid, isTrue);
    });

    test('[1,2,1,2] is incomplete — nobody reached 3', () {
      expect(SetRules.validate([1, 2, 1, 2], 5).isIncomplete, isTrue);
    });

    test('entries other than 1/2 are invalid', () {
      expect(SetRules.validate([1, 3], 5).isInvalid, isTrue);
    });
  });

  group('SetRules.validate (best of 3)', () {
    test('[2,1,2] is a valid 2-1 win for side 2', () {
      final r = SetRules.validate([2, 1, 2], 3);
      expect(r.isValid, isTrue);
      expect(r.winner, MatchSide.two);
    });

    test('[1,1,2] invalid — match over at set 2', () {
      expect(SetRules.validate([1, 1, 2], 3).isInvalid, isTrue);
    });
  });

  group('SetRules.decidedWinner / canAppend', () {
    test('partial sequence has no winner yet and can append', () {
      expect(SetRules.decidedWinner([1, 2], 5), isNull);
      expect(SetRules.canAppend([1, 2], 5), isTrue);
    });

    test('decided sequence cannot append more sets', () {
      expect(SetRules.decidedWinner([1, 1], 3), MatchSide.one);
      expect(SetRules.canAppend([1, 1], 3), isFalse);
    });
  });
}
