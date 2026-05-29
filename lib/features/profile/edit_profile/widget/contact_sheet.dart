import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../themes/colors.dart';
import '../../../../themes/style.dart';

class ContactSheet extends StatelessWidget {
  final String phone;

  const ContactSheet({super.key, required this.phone});

  static void show(String phone) {
    if (phone.isEmpty || phone == '-') return;
    Get.bottomSheet(
      ContactSheet(phone: phone),
      isScrollControlled: true,
    );
  }

  String get _cleanedPhone => phone.startsWith('0')
      ? '62${phone.substring(1)}'
      : phone;

  Future<void> _openWA() async {
    final url = Uri.parse('https://wa.me/$_cleanedPhone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openTelegram() async {
    final url = Uri.parse('https://t.me/+$_cleanedPhone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Hubungi via', style: AppStyle.h2),
          const SizedBox(height: 16),

          _ContactOption(
            label: 'WhatsApp',
            phone: phone,
            color: const Color(0xFF25D366),
            bgColor: const Color(0xFFECFDF5),
            borderColor: const Color(0xFF25D366),
            icon: Icons.chat,
            onTap: () {
              Get.back();
              _openWA();
            },
          ),
          const SizedBox(height: 8),

          _ContactOption(
            label: 'Telegram',
            phone: phone,
            color: const Color(0xFF0088CC),
            bgColor: const Color(0xFFEFF6FF),
            borderColor: const Color(0xFF0088CC),
            icon: Icons.send,
            onTap: () {
              Get.back();
              _openTelegram();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ContactOption extends StatelessWidget {
  final String label;
  final String phone;
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final IconData icon;
  final VoidCallback onTap;

  const _ContactOption({
    required this.label,
    required this.phone,
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )),
                  Text(phone, style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  )),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}