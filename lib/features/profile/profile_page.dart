import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/themes/colors.dart';
import 'package:taskora/themes/style.dart';

import '../../utils/base_page.dart';
import 'profile_logic.dart';
import 'profile_state.dart';

class ProfilePage extends BasePage<ProfileLogic> {
  const ProfilePage({super.key});

  @override
  String get title => 'Profile';

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.state.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return CustomScrollView(
        slivers: [
          _sliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _profileCard(),
                  const SizedBox(height: 16),
                  _infoSection(),
                  const SizedBox(height: 16),
                  _preferenceSection(),
                  const SizedBox(height: 16),
                  _otherSection(),
                  const SizedBox(height: 16),
                  _logoutButton(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _sliverAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      title: Text('Profil', style: AppStyle.h1),
      actions: [
        GestureDetector(
          onTap: controller.goToEdit,
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.bgWhite,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.mode_edit_outline_outlined,
                size: 20,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileCard() {
    final user = controller.state.user.value;
    final name = user?.name ?? '';
    final initials = name
        .trim()
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();
    final roleLabel = _roleLabel(user?.role ?? '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 25),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: AppColors.primary,
            child: Text(
              initials,
              style: AppStyle.h1.copyWith(
                color: AppColors.textWhite,
                fontSize: 35,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(name, style: AppStyle.h1),
          Text(user?.email ?? '', style: AppStyle.subText),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '•',
                  style: AppStyle.h4.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  roleLabel,
                  style: AppStyle.h4.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stats
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.border),
              ),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const SizedBox(),
                    _StatItem(
                      title: 'Project',
                      value: controller.state.projectCount.value.toString(),
                    ),
                    const VerticalDivider(
                      color: AppColors.border,
                      thickness: 1.5,
                    ),
                    _StatItem(
                      title: 'Task Aktif',
                      value: controller.state.activeTaskCount.value.toString(),
                    ),
                    const SizedBox(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoSection() {
    final user = controller.state.user.value;
    return _SectionContainer(
      title: 'INFORMASI AKUN',
      children: [
        _Tile(
          icon: Icons.person_outline,
          title: 'Nama Lengkap',
          subtitle: user?.name ?? '-',
        ),
        const Divider(color: AppColors.border, thickness: 1),
        _Tile(
          icon: Icons.email_outlined,
          title: 'Email',
          subtitle: user?.email ?? '-',
        ),
        const Divider(color: AppColors.border, thickness: 1),
        _Tile(
          icon: Icons.phone_outlined,
          title: 'Kontak',
          subtitle: user?.phone ?? '-',
          isArrow: true,
          onTap: user?.phone != null
              ? () => controller.openContact(user!.phone!)
              : null,
        ),
      ],
    );
  }

  Widget _preferenceSection() {
    return _SectionContainer(
      title: 'PREFERENSI',
      children: [
        const SizedBox(height: 14),
        Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.notifications_none, color: AppColors.info),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifikasi Push',
                    style: AppStyle.subText.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textBlack,
                    ),
                  ),
                  Text('Peringatan risiko & deadline', style: AppStyle.caption),
                ],
              ),
            ),
            Obx(
              () => Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: controller.state.isNotifOn.value,
                  onChanged: (v) => controller.state.isNotifOn.value = v,
                  activeColor: AppColors.bgWhite,
                  activeTrackColor: AppColors.primaryDark,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.grey.shade300,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(color: AppColors.border, thickness: 1),
        const SizedBox(height: 12),
        _DisabledTile(
          icon: Icons.language,
          title: 'Bahasa',
          subtitle: 'Bahasa Indonesia',
        ),
        const SizedBox(height: 12),
        const Divider(color: AppColors.border, thickness: 1),
        const SizedBox(height: 12),
        _DisabledTile(
          icon: Icons.email_outlined,
          title: 'Ringkasan Email',
          subtitle: 'Dikirim setiap pagi pukul 08.00',
        ),
      ],
    );
  }

  Widget _otherSection() {
    return _SectionContainer(
      title: 'LAINNYA',
      children: [
        _OtherTile(icon: Icons.info_outline, title: 'Tentang TASKORA'),
        const Divider(color: AppColors.border, thickness: 1),
        _OtherTile(icon: Icons.lock_outline, title: 'Kebijakan Privasi'),
        const Divider(color: AppColors.border, thickness: 1),
        _OtherTile(
          icon: Icons.description_outlined,
          title: 'Syarat & Ketentuan',
        ),
      ],
    );
  }

  Widget _logoutButton() {
    return GestureDetector(
      onTap: controller.logout,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppColors.danger),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, color: AppColors.danger, size: 20),
              const SizedBox(width: 10),
              Text(
                'Log Out',
                style: AppStyle.body.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'pm':
        return 'Project Manager';
      case 'developer':
        return 'Developer';
      case 'stakeholder':
        return 'Stakeholder';
      default:
        return role;
    }
  }
}

// ─── Private Widgets ────────────────────────────────────

class _SectionContainer extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionContainer({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 25),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyle.body.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isArrow;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.isArrow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primaryDark),
      title: Text(
        title,
        style: AppStyle.subText.copyWith(color: AppColors.primaryDark),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: AppStyle.body.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
            )
          : null,
      trailing: isArrow ? const Icon(Icons.chevron_right) : null,
    );
  }
}

class _DisabledTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _DisabledTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 16),
        Icon(icon, color: AppColors.grey),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppStyle.subText.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.grey,
                ),
              ),
              Text(
                subtitle,
                style: AppStyle.caption.copyWith(color: AppColors.grey),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.greyLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Coming Soon',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

class _OtherTile extends StatelessWidget {
  final IconData icon;
  final String title;

  const _OtherTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(
        title,
        style: AppStyle.body.copyWith(
          color: AppColors.textBlack,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;

  const _StatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppStyle.h2),
        Text(
          title,
          style: AppStyle.caption.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
