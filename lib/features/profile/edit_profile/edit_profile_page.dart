import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';
import '../../../themes/style.dart';
import '../../../utils/base_page.dart';
import 'edit_profile_logic.dart';

class EditProfilePage extends BasePage<EditProfileLogic> {
  const EditProfilePage({super.key});

  @override
  String get title => 'Edit Profile';

  @override
  Widget buildBody(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(),
        SliverToBoxAdapter(
          child: Form(
            key: controller.state.formKey,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildAvatar(),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Nama Lengkap'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          ctrl: controller.state.nameController,
                          hint: 'Masukkan nama lengkap',
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Nama tidak boleh kosong'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Email'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          ctrl: controller.state.emailController,
                          hint: 'Email',
                          readOnly: true,
                          fillColor: AppColors.greyLight,
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Kontak', subtitle: '(WA/Telegram)'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          ctrl: controller.state.contactController,
                          hint: 'Contoh: 081234567890',
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: controller.state.isLoading.value
                            ? null
                            : controller.save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: controller.state.isLoading.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.textWhite,
                                ),
                              )
                            : const Text(
                                'Simpan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: const Icon(Icons.arrow_back),
      ),
      title: Text('Edit Profile', style: AppStyle.h1),
    );
  }

  Widget _buildAvatar() {
    return Obx(() {
      final name = controller.state.nameObs.value;
      final initials = name.trim().split(' ')
          .map((e) => e.isNotEmpty ? e[0] : '')
          .take(2).join().toUpperCase();

      return Stack(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: AppColors.primary,
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: AppStyle.h1.copyWith(
                color: AppColors.textWhite,
                fontSize: 35,
              ),
            ),
          ),
          Positioned(
            bottom: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.textWhite, width: 3),
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 15,
                color: AppColors.textWhite,
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildLabel(String text, {String? subtitle}) {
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
        if (subtitle != null) ...[
          const SizedBox(width: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController ctrl,
    required String hint,
    bool readOnly = false,
    Color fillColor = AppColors.bgWhite,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        fontSize: 14,
        color: readOnly ? AppColors.textSecondary : AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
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
        filled: true,
        fillColor: fillColor,
      ),
    );
  }
}
