import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';

class CreateEditProjectState {
  final formKey         = GlobalKey<FormState>();
  final nameController        = TextEditingController();
  final descriptionController = TextEditingController();
  final sprintController      = TextEditingController();

  final startDate        = DateTime.now().obs;
  final endDate          = DateTime.now().obs;
  final selectedColorIndex = 0.obs;
  final isLoading        = false.obs;
  final isFormValid      = false.obs;
  final hasChanges       = false.obs;

  final List<Color> labelColors = const [
    AppColors.info,
    AppColors.danger,
    AppColors.primary,
    AppColors.warning,
  ];

  final List<String> months = const [
    'Januari', 'Februari', 'Maret',    'April',   'Mei',      'Juni',
    'Juli',    'Agustus',  'September','Oktober',  'November', 'Desember',
  ];

  bool get isEndDateValid =>
      !endDate.value.isBefore(startDate.value) &&
          !endDate.value.isBefore(
            DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
          );
}