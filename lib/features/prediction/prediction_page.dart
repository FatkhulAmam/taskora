import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../themes/colors.dart';
import '../../themes/style.dart';
import '../../utils/base_page.dart';
import 'prediction_logic.dart';

class PredictionPage extends BasePage<PredictionLogic> {
  const PredictionPage({super.key});

  @override
  String get title => 'Hasil Prediksi Risiko';

  @override
  Widget buildBody(BuildContext context) {
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Obx(() {
                final p = controller.state.prediction.value;
                if (p == null) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 100),
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRiskCard(),
                      const SizedBox(height: 16),
                      _buildFactorCard(),
                      const SizedBox(height: 16),
                      _buildRecommendationCard(),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
        Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomBar()),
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
      title: Text('Hasil Prediksi Risiko', style: AppStyle.h1),
    );
  }

  Widget _buildRiskCard() {
    final p = controller.state.prediction.value!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.projectName,
                  style: AppStyle.h3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(_timeAgo(p.predictedAt), style: AppStyle.subText),
            ],
          ),
          const SizedBox(height: 20),

          const Text('Risiko Keterlambatan', style: AppStyle.subText),
          const SizedBox(height: 6),

          Text(
            controller.riskLabelUpper,
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: controller.riskColor,
              letterSpacing: 2,
              fontFamily: AppStyle.fontFamily,
            ),
          ),
          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: controller.confidenceValue),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: AppColors.greyLight,
                valueColor: AlwaysStoppedAnimation<Color>(controller.riskColor),
              ),
            ),
          ),
          const SizedBox(height: 14),

          Text(controller.confidenceLabel, style: AppStyle.subText),
        ],
      ),
    );
  }

  Widget _buildFactorCard() {
    return Obx(() {
      final factors = controller.state.factors;
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FAKTOR PENYEBAB',
              style: AppStyle.bodyMedium.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            if (factors.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'Tidak ada faktor risiko terdeteksi',
                    style: AppStyle.subText,
                  ),
                ),
              )
            else
              ...List.generate(factors.length, (i) {
                final f = factors[i];
                final color = controller.factorColor(f.level);
                final label = controller.factorLabel(f.level);
                final isLast = i == factors.length - 1;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(f.description, style: AppStyle.body),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: AppStyle.bodyMedium.copyWith(color: color),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, color: AppColors.border),
                  ],
                );
              }),
          ],
        ),
      );
    });
  }

  Widget _buildRecommendationCard() {
    return Obx(() {
      final recs = controller.state.recommendations;
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'REKOMENDASI',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            if (recs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'Tidak ada rekomendasi saat ini',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ...List.generate(recs.length, (i) {
                final isLast = i == recs.length - 1;
                final number = (i + 1).toString().padLeft(2, '0');
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            number,
                            style: AppStyle.bodyMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              recs[i],
                              style: AppStyle.body.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, color: AppColors.border),
                  ],
                );
              }),
          ],
        ),
      );
    });
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: const BoxDecoration(color: AppColors.background),
      child: Obx(() {
        final isRefreshing = controller.state.isRefreshing.value;
        return SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: isRefreshing ? null : controller.revisedPrediction,
            icon: isRefreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.textWhite,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    size: 22,
                    color: AppColors.textWhite,
                  ),
            label: Text(
              isRefreshing ? 'Memproses...' : 'Prediksi Ulang',
              style: AppStyle.button.copyWith(fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primaryLight,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        );
      }),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}
