class PredictionModel {
  final String projectName;
  final String timeAgo;
  final String riskLevel;     // 'tinggi' | 'sedang' | 'rendah'
  final double confidence;    // 0.0 - 1.0
  final String modelName;     // e.g. 'Random Forest'
  final List<RiskFactor> factors;
  final List<String> recommendations;

  PredictionModel({
    required this.projectName,
    required this.timeAgo,
    required this.riskLevel,
    required this.confidence,
    required this.modelName,
    required this.factors,
    required this.recommendations,
  });
}

class RiskFactor {
  final String description;
  final String level; // 'tinggi' | 'sedang' | 'rendah'

  RiskFactor({required this.description, required this.level});
}