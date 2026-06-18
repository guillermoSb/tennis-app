import 'package:flutter_test/flutter_test.dart';
import 'package:tennis_pool_app/features/predictions/domain/services/scoring.dart';

void main() {
  group('Scoring.points (best of 5)', () {
    test('exact ordered sequence scores 3', () {
      expect(
        Scoring.points(
          predictedSets: [1, 2, 1, 1],
          actualSets: [1, 2, 1, 1],
          bestOf: 5,
        ),
        3,
      );
    });

    test('right winner but different sequence scores 1', () {
      expect(
        Scoring.points(
          predictedSets: [1, 1, 1],
          actualSets: [1, 2, 1, 1],
          bestOf: 5,
        ),
        1,
      );
    });

    test('wrong winner scores 0', () {
      expect(
        Scoring.points(
          predictedSets: [2, 2, 2],
          actualSets: [1, 2, 1, 1],
          bestOf: 5,
        ),
        0,
      );
    });

    test('unfinished match (null actual) scores null', () {
      expect(
        Scoring.points(predictedSets: [1, 1, 1], actualSets: null, bestOf: 5),
        isNull,
      );
    });
  });
}
