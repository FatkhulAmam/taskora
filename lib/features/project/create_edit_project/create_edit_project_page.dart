import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';
import '../../../themes/style.dart';
import '../../../utils/base_page.dart';
import 'create_edit_project_logic.dart';

class CreateEditProjectPage extends BasePage<CreateEditProjectLogic> {
  const CreateEditProjectPage({super.key});

  bool get isEdit => Get.arguments?['isEdit'] ?? false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final canPop = await controller.onWillPop(isEdit);
        if (canPop) Get.back();
      },
      child: super.build(context),
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _sliverAppBar(),
        SliverToBoxAdapter(
          child: Form(
            key: controller.state.formKey,
            child: Column(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel('Nama Project'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: controller.state.namaController,
                        hint: 'Masukkan nama project',
                        validator: (val) => val == null || val.isEmpty
                            ? 'Nama project tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Deskripsi
                      _buildSectionLabel('Deskripsi', isOptional: true),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: controller.state.deskripsiController,
                        hint: 'Tulis deskripsi project...',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 16),

                      // Nama Sprint
                      _buildSectionLabel('Nama Sprint'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: controller.state.sprintController,
                        hint: 'ex: Sprint 1...',
                      ),
                      const SizedBox(height: 16),

                      // Tanggal Mulai
                      _buildSectionLabel('Tanggal Mulai'),
                      const SizedBox(height: 8),
                      _buildDateField(
                        date: controller.state.tanggalMulai.value,
                        onTap: () =>
                            controller.pickDate(context, isStart: true),
                      ),
                      const SizedBox(height: 16),

                      // Tanggal Selesai
                      _buildSectionLabel('Tanggal Selesai'),
                      const SizedBox(height: 8),
                      _buildDateField(
                        date: controller.state.tanggalSelesai.value,
                        onTap: () =>
                            controller.pickDate(context, isStart: false),
                        isHighlighted: true,
                      ),
                      const SizedBox(height: 20),

                      // Warna Label
                      _buildSectionLabel('Warna Label'),
                      const SizedBox(height: 12),
                      _buildColorPicker(),
                      const SizedBox(height: 36),
                    ],
                  ),
                ),

                // Submit Button
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Obx(() {
                    final isValid = controller.state.isFormValid.value;
                    final isLoading = controller.state.isLoading.value;
                    return SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: (isValid && !isLoading)
                            ? () => controller.handleSubmit(isEdit: isEdit)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isValid
                              ? AppColors.primary
                              : AppColors.grey,
                          foregroundColor: AppColors.textWhite,
                          disabledBackgroundColor: AppColors.greyLight,
                          disabledForegroundColor: AppColors.grey,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: AppColors.textWhite,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isEdit ? 'Edit Project' : 'Buat Project',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  String get title => 'Create Project';

  Widget _sliverAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () async {
          final canPop = await controller.onWillPop(isEdit);
          if (canPop) Get.back();
        },
        child: Icon(Icons.arrow_back),
      ),
      title: Text(isEdit ? "Edit Project":"Buat Peoject", style: AppStyle.h1),
    );
  }

  Widget _buildSectionLabel(String text, {bool isOptional = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (isOptional) ...[
          const SizedBox(width: 4),
          const Text(
            '(Opsional)',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: maxLines > 1 ? 14 : 0,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        filled: true,
        fillColor: AppColors.bgWhite,
      ),
    );
  }

  Widget _buildDateField({
    required DateTime date,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    final borderColor = isHighlighted ? AppColors.danger : AppColors.border;
    final textColor = isHighlighted ? AppColors.danger : AppColors.textPrimary;
    final iconColor = isHighlighted ? AppColors.danger : AppColors.grey;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isHighlighted ? AppColors.dangerBg : AppColors.bgWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              controller.formatDate(date),
              style: TextStyle(
                fontSize: 14,
                color: textColor,
                fontWeight: isHighlighted ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            Icon(Icons.calendar_month_outlined, color: iconColor, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    return Obx(() {
      return Row(
        children: List.generate(controller.state.labelColors.length, (index) {
          final isSelected = controller.state.selectedColorIndex.value == index;
          final color = controller.state.labelColors[index];

          return GestureDetector(
            onTap: () {
              controller.state.selectedColorIndex.value = index;
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 14),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: color, width: 3)
                    : Border.all(color: Colors.transparent),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      color: AppColors.textWhite,
                      size: 20,
                    )
                  : null,
            ),
          );
        }),
      );
    });
  }
}
