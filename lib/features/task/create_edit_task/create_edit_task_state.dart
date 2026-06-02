import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';

class CreateEditTaskState {
  var isEdit = false.obs;
  final isFormValid = false.obs;

  final formKey         = GlobalKey<FormState>();
  final nameController  = TextEditingController();
  final descController  = TextEditingController();

  final selectedAssigneeIndex    = 0.obs;
  final selectedPriority         = 0.obs;
  final startDate                = DateTime.now().obs;
  final dueDate                  = DateTime.now().obs;
  final isLoading                = false.obs;
  final isAssigneeDropdownOpen   = false.obs;

  final projectStartDate = DateTime.now().obs;
  final projectEndDate   = DateTime.now().add(const Duration(days: 30)).obs;

  final assignees = <Map<String, dynamic>>[].obs;

  bool get isDueDateValid =>
      !dueDate.value.isBefore(startDate.value) &&
          !dueDate.value.isAfter(projectEndDate.value) &&
          !startDate.value.isBefore(projectStartDate.value);

  final priorities = [
    {'label': 'Tinggi', 'color': AppColors.danger,  'bg': AppColors.dangerBg},
    {'label': 'Sedang', 'color': AppColors.warning, 'bg': AppColors.warningBg},
    {'label': 'Rendah', 'color': AppColors.primary, 'bg': AppColors.primaryBg},
  ];

  final List<String> months = const [
    'Januari', 'Februari', 'Maret',    'April',    'Mei',      'Juni',
    'Juli',    'Agustus',  'September', 'Oktober',  'November', 'Desember',
  ];
}
