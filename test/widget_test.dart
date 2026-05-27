import 'package:flutter_test/flutter_test.dart';
import 'package:anterp/models/evaluation_model.dart';

void main() {
  test('readiness score uses the required weighted formula', () {
    final score = EvaluationModel.calculateOverall(
      technicalScore: 100,
      problemSolvingScore: 80,
      communicationScore: 70,
      teamworkScore: 60,
      creativityScore: 50,
    );
    expect(score, 81.5);
  });
}
