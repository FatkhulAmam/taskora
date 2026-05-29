import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../themes/colors.dart';

class AddMemberSheet extends StatelessWidget {
  final List<QueryDocumentSnapshot> users;
  final Function(String uid, String name, String role) onAdd;

  const AddMemberSheet({
    super.key,
    required this.users,
    required this.onAdd,
  });

  static void show({
    required List<QueryDocumentSnapshot> users,
    required Function(String uid, String name, String role) onAdd,
  }) {
    Get.bottomSheet(
      AddMemberSheet(users: users, onAdd: onAdd),
      isScrollControlled: true,
    );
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
          const Text(
            'Tambah Anggota',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...users.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final name = data['name'] ?? '';
            final role = data['role'] ?? '';
            final initials = name.trim().split(' ')
                .map((e) => e.isNotEmpty ? e[0] : '')
                .take(2).join().toUpperCase();

            Color avatarColor;
            String roleLabel;
            switch (role) {
              case 'pm':
                avatarColor = AppColors.warning;
                roleLabel = 'PM';
                break;
              case 'developer':
                avatarColor = AppColors.info;
                roleLabel = 'DEV';
                break;
              default:
                avatarColor = AppColors.primary;
                roleLabel = 'SH';
            }

            return GestureDetector(
              onTap: () {
                Get.back();
                onAdd(doc.id, name, role);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: avatarColor.withOpacity(0.15),
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: avatarColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: avatarColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        roleLabel,
                        style: TextStyle(
                          color: avatarColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}