import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/features/notif/widget/notif_card_widget.dart';

import '../../data/models/notif_model.dart';
import '../../themes/colors.dart';
import '../../themes/style.dart';
import '../../utils/base_page.dart';
import 'notif_logic.dart';
import 'notif_state.dart';

class NotifPage extends BasePage<NotifLogic> {
  const NotifPage({super.key});

  @override
  String get title => 'Notifikasi';

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.state.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Obx(() => _buildFilterTabs()),
          Expanded(
            child: Obx(() {
              final today = controller.todayNotifs;
              final yesterday = controller.yesterdayNotifs;
              final older = controller.olderNotifs;
              final isEmpty =
                  today.isEmpty && yesterday.isEmpty && older.isEmpty;

              if (isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada notifikasi',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  if (today.isNotEmpty) ...[
                    _buildSectionHeader('Hari ini'),
                    const SizedBox(height: 10),
                    ...today.map((n) => _buildNotifItem(n)),
                  ],
                  if (yesterday.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _buildSectionHeader('Kemarin'),
                    const SizedBox(height: 10),
                    ...yesterday.map((n) => _buildNotifItem(n)),
                  ],
                  if (older.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _buildSectionHeader('Sebelumnya'),
                    const SizedBox(height: 10),
                    ...older.map((n) => _buildNotifItem(n)),
                  ],
                ],
              );
            }),
          ),
        ],
      );
    });
  }

  // ─── Header ──────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 52, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notifikasi',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Obx(
            () => Text(
              '${controller.unreadCount} notifikasi belum dibaca',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─── Filter Tabs ─────────────────────────────────────
  Widget _buildFilterTabs() {
    final filters = ['Semua', 'Belum dibaca', 'Sudah dibaca'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: List.generate(filters.length, (i) {
          final isSelected = controller.state.selectedFilter.value == i;

          return Padding(
            padding: EdgeInsets.only(right: i < filters.length - 1 ? 8 : 0),
            child: GestureDetector(
              onTap: () => controller.selectFilter(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  filters[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.textWhite
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ─── Section Header ──────────────────────────────────
  Widget _buildSectionHeader(String label) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
      ],
    );
  }

  Widget _buildNotifItem(NotifModel notif) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => controller.onSeeDetail(notif),
        child: NotifCardWidget(
          notif: notif,
          timeLabel: controller.timeLabel,
          onSeeDetail: notif.type == 'risk_alert'
              ? () => controller.onSeeDetail(notif)
              : null,
        ),
      ),
    );
  }
}
