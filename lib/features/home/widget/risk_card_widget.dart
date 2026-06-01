import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/themes/colors.dart';
import 'package:taskora/themes/style.dart';

import '../../../routes/app_routes.dart';
import '../home_logic.dart';

class RiskCardWidget extends StatelessWidget {
  const RiskCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final homeLogic = Get.find<HomeLogic>();

    return Obx(() {
      final alert = homeLogic.state.riskAlert.value;
      if (alert == null) return const SizedBox();

      return GestureDetector(
        onTap: () => Get.toNamed(
          Routes.PREDIC,
          arguments: {
            'projectId': alert.projectId,
            'projectName': alert.projectName,
          },
        ),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.bgWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.danger),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warning_amber, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Risiko Terdeteksi',
                      style: AppStyle.bodyMedium.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                    Text(
                      alert.projectName,
                      style: AppStyle.body.copyWith(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      alert.topFactor,
                      style: AppStyle.caption.copyWith(color: AppColors.danger),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  alert.riskLabel,
                  style: AppStyle.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
