// Notifications Screen
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Notifications', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkText : AppColors.lightText)),
              GestureDetector(
                onTap: () => ref.read(notificationProvider.notifier).markAllAsRead(),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.primaryRed.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text('Mark all read', style: TextStyle(color: AppColors.primaryRedLight, fontSize: 12, fontWeight: FontWeight.w600))),
              ),
            ]).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: notifications.length,
                itemBuilder: (context, i) {
                  final n = notifications[i];
                  return _notifTile(n, isDark, i, ref);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _notifTile(NotificationModel n, bool isDark, int i, WidgetRef ref) {
    final icon = switch (n.type) {
      NotificationType.request => Icons.bloodtype_rounded,
      NotificationType.match => Icons.people_rounded,
      NotificationType.camp => Icons.local_hospital_rounded,
      NotificationType.system => Icons.info_rounded,
    };
    final color = switch (n.type) {
      NotificationType.request => AppColors.urgentRed,
      NotificationType.match => AppColors.safeGreen,
      NotificationType.camp => const Color(0xFF6C5CE7),
      NotificationType.system => const Color(0xFF0984E3),
    };

    return GestureDetector(
      onTap: () => ref.read(notificationProvider.notifier).markAsRead(n.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? (n.isRead ? AppColors.darkCard : AppColors.darkCard.withOpacity(0.8))
            : (n.isRead ? AppColors.lightSurface : Colors.red.withOpacity(0.03)),
          borderRadius: BorderRadius.circular(18),
          border: n.isRead ? null : Border.all(color: color.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.15 : 0.03), blurRadius: 10)],
        ),
        child: Row(children: [
          Container(width: 48, height: 48,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700, fontSize: 14,
              color: isDark ? AppColors.darkText : AppColors.lightText)),
            const SizedBox(height: 4),
            Text(n.message, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
              maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(_timeAgo(n.timestamp), style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkSubtext.withOpacity(0.6) : AppColors.lightSubtext.withOpacity(0.6))),
          ])),
          if (!n.isRead) Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        ]),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 100 * i), duration: 400.ms)
        .slideX(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
