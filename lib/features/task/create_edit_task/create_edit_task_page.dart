import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';
import '../../../themes/style.dart';
import '../../../utils/base_page.dart';
import 'create_edit_task_logic.dart';
import 'create_edit_task_state.dart';

class CreateEditTaskPage extends BasePage<CreateEditTaskLogic> {
  const CreateEditTaskPage({super.key});

  @override
  String get title =>
      controller.state.isEdit.value ? 'Edit Task' : 'Create Task';

  @override
  Widget buildBody(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(),
        SliverToBoxAdapter(
          child: Form(
            key: controller.state.formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama Task
                  _buildLabel('Nama Task'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    ctrl: controller.state.namaController,
                    hint: 'Masukkan nama task',
                    validator: controller.validateNama,
                  ),
                  const SizedBox(height: 16),

                  // Deskripsi
                  _buildLabel('Deskripsi', isOptional: true),
                  const SizedBox(height: 8),
                  _buildTextField(
                    ctrl: controller.state.deskripsiController,
                    hint: 'Tulis deskripsi task...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),

                  // Penugasan
                  _buildLabel('Penugasan'),
                  const SizedBox(height: 8),
                  Obx(() => _buildAssigneeDropdown()),
                  const SizedBox(height: 16),

                  // Prioritas
                  _buildLabel('Prioritas'),
                  const SizedBox(height: 10),
                  Obx(() => _buildPrioritySelector()),
                  const SizedBox(height: 16),

                  // Tanggal Mulai
                  _buildLabel('Tanggal Mulai'),
                  const SizedBox(height: 8),
                  Obx(
                    () => _buildDateField(
                      label: controller.formatDate(
                        controller.state.tanggalMulai.value,
                      ),
                      onTap: () => controller.pickDate(context, isStart: true),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tanggal Selesai
                  _buildLabel('Tanggal Selesai'),
                  const SizedBox(height: 8),
                  Obx(
                    () => _buildDateField(
                      label: controller.formatDate(
                        controller.state.tanggalSelesai.value,
                      ),
                      onTap: () => controller.pickDate(context, isStart: false),
                      isHighlighted: true,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Submit
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _buildSubmitButton(),
          ),
        ),
      ],
    );
  }

  // ─── AppBar ──────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Icon(Icons.arrow_back),
      ),
      title: Text(
        controller.state.isEdit.value ? 'Edit Task' : 'Create Task',
        style: AppStyle.h1,
      ),
    );
  }

  // ─── Section Label ───────────────────────────────────
  Widget _buildLabel(String text, {bool isOptional = false}) {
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

  // ─── Text Field ──────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController ctrl,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.grey, fontSize: 13),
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

  // ─── Assignee Dropdown ───────────────────────────────
  Widget _buildAssigneeDropdown() {
    if (controller.state.assignees.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Memuat anggota...',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    final isOpen = controller.state.isAssigneeDropdownOpen.value;
    final selected = controller
        .state
        .assignees[controller.state.selectedAssigneeIndex.value];

    return Column(
      children: [
        GestureDetector(
          onTap: controller.toggleAssigneeDropdown,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    selected['initials']!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selected['name']!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        if (isOpen)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(controller.state.assignees.length, (i) {
                final a = controller.state.assignees[i];
                final isSelected =
                    controller.state.selectedAssigneeIndex.value == i;

                return GestureDetector(
                  onTap: () => controller.selectAssignee(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBg
                          : Colors.transparent,
                      borderRadius: i == 0
                          ? const BorderRadius.vertical(
                              top: Radius.circular(10),
                            )
                          : i == controller.state.assignees.length - 1
                          ? const BorderRadius.vertical(
                              bottom: Radius.circular(10),
                            )
                          : BorderRadius.zero,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            a['initials']!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          a['name']!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  // ─── Priority Selector ───────────────────────────────
  Widget _buildPrioritySelector() {
    return Row(
      children: List.generate(controller.state.priorities.length, (i) {
        final p = controller.state.priorities[i];
        final isSelected = controller.state.selectedPriority.value == i;
        final color = p['color'] as Color;
        final bg = p['bg'] as Color;

        return Expanded(
          child: GestureDetector(
            onTap: () => controller.selectPriority(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? bg : AppColors.bgWhite,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? color : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  p['label'] as String,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? color : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ─── Date Field ──────────────────────────────────────
  Widget _buildDateField({
    required String label,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isHighlighted ? AppColors.dangerBg : AppColors.bgWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isHighlighted ? AppColors.danger : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isHighlighted ? AppColors.danger : AppColors.textPrimary,
                fontWeight: isHighlighted ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            Icon(
              Icons.calendar_month_outlined,
              color: isHighlighted ? AppColors.danger : AppColors.grey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final isLoading = controller.state.isLoading.value;
      final isValid = controller.state.isFormValid.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: (isValid && !isLoading)
              ? () => controller.handleSubmit(
                  isEdit: controller.state.isEdit.value,
                )
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isValid ? AppColors.primary : AppColors.grey,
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
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.textWhite,
                  ),
                )
              : Text(
                  controller.state.isEdit.value ? 'Simpan Perubahan' : 'Simpan',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      );
    });
  }
}
