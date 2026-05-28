import 'package:flutter/material.dart';

import '../../../data/models/notif_model.dart';
import '../../../themes/colors.dart';

// ─────────────────────────────────────────────────────────
// MASTER ENTRY — pakai ini di mana saja, dia routing ke card
// yang sesuai berdasarkan NotifType
// ─────────────────────────────────────────────────────────
class NotifCardWidgt extends StatelessWidget {
  final NotifModel notif;
  final VoidCallback? onLihatDetail;

  const NotifCardWidgt({super.key, required this.notif, this.onLihatDetail});

  @override
  Widget build(BuildContext context) {
    switch (notif.type) {
      case NotifType.riskHigh:
        return NotifRiskCard(notif: notif, onLihatDetail: onLihatDetail);
      case NotifType.deadlineDekat:
        return NotifDeadlineCard(notif: notif);
      case NotifType.taskSelesai:
        return NotifTaskSelesaiCard(notif: notif);
      case NotifType.komentarBaru:
        return NotifKomentarCard(notif: notif);
    }
  }
}

// ─────────────────────────────────────────────────────────
// 1. RISK HIGH CARD  (merah, ada tombol Lihat Detail)
// ─────────────────────────────────────────────────────────
class NotifRiskCard extends StatelessWidget {
  final NotifModel notif;
  final VoidCallback? onLihatDetail;

  const NotifRiskCard({super.key, required this.notif, this.onLihatDetail});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notif.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TimeLabel(
                          label: notif.timeLabel,
                          isUnread: !notif.isRead,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notif.subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif.riskDetail ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Lihat Detail button
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: onLihatDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.textWhite,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Lihat Detail'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 2. DEADLINE CARD  (orange border)
// ─────────────────────────────────────────────────────────
class NotifDeadlineCard extends StatelessWidget {
  final NotifModel notif;

  const NotifDeadlineCard({super.key, required this.notif});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.warning,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notif.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _TimeLabel(
                      label: notif.timeLabel,
                      isUnread: !notif.isRead,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _RichSubtitle(text: notif.subtitle),
                const SizedBox(height: 8),
                _ProjectDot(name: notif.projectName),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 3. TASK SELESAI CARD  (border tipis, icon check teal)
// ─────────────────────────────────────────────────────────
class NotifTaskSelesaiCard extends StatelessWidget {
  final NotifModel notif;

  const NotifTaskSelesaiCard({super.key, required this.notif});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notif.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _TimeLabel(
                      label: notif.timeLabel,
                      isUnread: !notif.isRead,
                      isRead: notif.isRead,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _RichSubtitle(text: notif.subtitle),
                const SizedBox(height: 8),
                _ProjectDot(name: notif.projectName),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 4. KOMENTAR BARU CARD  (avatar inisial + bubble komentar)
// ─────────────────────────────────────────────────────────
class NotifKomentarCard extends StatelessWidget {
  final NotifModel notif;

  const NotifKomentarCard({super.key, required this.notif});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Center(
              child: Text(
                notif.authorInitials ?? '?',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notif.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _TimeLabel(
                      label: notif.timeLabel,
                      isUnread: !notif.isRead,
                      isRead: notif.isRead,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _RichSubtitle(text: notif.subtitle),
                if (notif.commentText != null) ...[
                  const SizedBox(height: 10),
                  _CommentBubble(text: notif.commentText!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// SHARED SUB-WIDGETS
// ─────────────────────────────────────────────────────────

/// Label waktu + dot unread di kanan
class _TimeLabel extends StatelessWidget {
  final String label;
  final bool isUnread;
  final bool isRead;

  const _TimeLabel({
    required this.label,
    this.isUnread = false,
    this.isRead = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        if (isUnread) ...[
          const SizedBox(width: 4),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.danger,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}

/// Teks subtitle dengan **bold** marker → bold teal
class _RichSubtitle extends StatelessWidget {
  final String text;

  const _RichSubtitle({required this.text});

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'\*\*(.*?)\*\*');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
            height: 1.4,
          ),
        ));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          height: 1.4,
        ),
      ));
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
          height: 1.4,
        ),
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }
}

/// Dot + nama project
class _ProjectDot extends StatelessWidget {
  final String name;

  const _ProjectDot({required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Bubble komentar teal
class _CommentBubble extends StatelessWidget {
  final String text;

  const _CommentBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryBg,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(12),
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        border: Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
          height: 1.4,
        ),
      ),
    );
  }
}