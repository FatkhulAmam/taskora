import 'package:cloud_firestore/cloud_firestore.dart';

class PredictionModel {
  final String id;
  final String assessmentId;
  final int delayRisk;
  final double riskProbability;
  final DateTime predictedAt;

  PredictionModel({
    required this.id,
    required this.assessmentId,
    required this.delayRisk,
    required this.riskProbability,
    required this.predictedAt,
  });

  factory PredictionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PredictionModel(
      id: doc.id,
      assessmentId: data['assessment_id'] ?? '',
      delayRisk: data['delay_risk'] ?? 0,
      riskProbability: (data['risk_probability'] ?? 0.0).toDouble(),
      predictedAt: (data['predicted_at'] as Timestamp).toDate(),
    );
  }
}

class RiskFactor {
  final String description;
  final String level; // 'tinggi' | 'sedang' | 'rendah'

  RiskFactor({required this.description, required this.level});
}