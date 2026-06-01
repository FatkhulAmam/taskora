import 'dart:convert';
import 'package:flutter/services.dart';
import '../data/models/prediction_model.dart';

class RuleEngine {
  static List<Map<String, dynamic>>? _rules;

  static Future<void> init() async {
    if (_rules != null) return;
    final raw   = await rootBundle.loadString('assets/recommendations.json');
    final json  = jsonDecode(raw) as Map<String, dynamic>;
    _rules      = List<Map<String, dynamic>>.from(json['rules']);
  }

  static Future<({List<RiskFactor> factors, List<String> recommendations})>
  evaluate(AssessmentData a, double riskProbability) async {
    await init();

    final factors         = <RiskFactor>[];
    final recommendations = <String>[];

    for (final rule in _rules!) {
      if (_matchesAll(rule['conditions'], a, riskProbability)) {
        final category = rule['category'] as String;
        final message  = rule['message']  as String;

        factors.add(RiskFactor(description: message, level: category));
        recommendations.add(_toRecommendation(message, category));
      }
    }

    return (factors: factors, recommendations: recommendations);
  }

  static bool _matchesAll(
      List<dynamic> conditions,
      AssessmentData a,
      double riskProbability,
      ) {
    for (final c in conditions) {
      final field    = c['field']    as String;
      final operator = c['operator'] as String;
      final value    = (c['value']   as num).toDouble();
      final actual   = _getField(field, a, riskProbability);

      if (!_evaluate(actual, operator, value)) return false;
    }
    return true;
  }

  static double _getField(String field, AssessmentData a, double riskProbability) {
    switch (field) {
      case 'total_tasks'          : return a.totalTasks;
      case 'completion_rate'      : return a.completionRate;
      case 'overdue_rate'         : return a.overdueRate;
      case 'in_progress_rate'     : return a.inProgressRate;
      case 'task_not_started_rate': return a.taskNotStartedRate;
      case 'days_remaining'       : return a.daysRemaining;
      case 'project_duration_days': return a.projectDurationDays;
      case 'team_size'            : return a.teamSize;
      case 'avg_task_duration_days': return a.avgTaskDurationDays;
      case 'time_elapsed_ratio'   : return a.timeElapsedRatio;
      case 'progress_gap'         : return a.progressGap;
      case 'risk_probability'     : return riskProbability;
      default                     : return 0;
    }
  }

  static bool _evaluate(double actual, String operator, double value) {
    switch (operator) {
      case '>' : return actual >  value;
      case '>=' : return actual >= value;
      case '<' : return actual <  value;
      case '<=' : return actual <= value;
      case '==' : return actual == value;
      default  : return false;
    }
  }

  static String _toRecommendation(String message, String category) {
    if (category == 'high') {
      return 'Segera tangani: $message';
    } else if (category == 'medium') {
      return 'Perhatikan: $message';
    } else {
      return 'Pertahankan: $message';
    }
  }
}