import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/prediction_model.dart';

class PredictionRepository {
  final _db = FirebaseFirestore.instance;

  Stream<PredictionModel?> listenPrediction(String projectId) {
    return _db
        .collection('projects')
        .doc(projectId)
        .collection('predictions')
        .doc('latest')
        .snapshots()
        .asyncMap((predSnap) async {
          if (!predSnap.exists) return null;

          final prediction = PredictionModel.fromFirestore(predSnap);

          final assessSnap = await _db
              .collection('projects')
              .doc(projectId)
              .collection('assessments')
              .doc('latest')
              .get();

          if (!assessSnap.exists) return prediction;

          return PredictionModel(
            id: prediction.id,
            projectId: prediction.projectId,
            assessmentId: prediction.assessmentId,
            delayRisk: prediction.delayRisk,
            riskProbability: prediction.riskProbability,
            predictedAt: prediction.predictedAt,
            assessment: AssessmentData.fromFirestore(assessSnap),
          );
        });
  }
}
