// ============================================================
// Home Screen - Dashboard with animated cards
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../data/mock_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, ${user?.name ?? 'Donor'} 👋',
                        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkText : AppColors.lightText)),
                      const SizedBox(height: 4),
                      Text('Ready to save lives today?',
                        style: GoogleFonts.poppins(fontSize: 14,
                          color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
                    ],
                  ),
                  // Profile avatar
                  GestureDetector(
                    onTap: () => context.go('/settings'),
                    child: Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: AppColors.primaryRed.withOpacity(0.3), blurRadius: 12)],
                      ),
                      child: Center(
                        child: Text(user?.name.substring(0, 1).toUpperCase() ?? 'D',
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.05, end: 0),

              const SizedBox(height: 24),

              // Quick stats banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF4D4D), Color(0xFFFF0000), Color(0xFFCC0000)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: AppColors.primaryRed.withOpacity(0.4), blurRadius: 25, offset: const Offset(0, 10))],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Your Blood Group', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(user?.bloodGroup ?? 'O+',
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Available to donate', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                        ),
                      ]),
                    ),
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.15),
                      ),
                      child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 40),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: 28),

              // Quick action cards
              Text('Quick Actions',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkText : AppColors.lightText))
                  .animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(child: _actionCard(context, 'Find\nDonor', Icons.search_rounded,
                    const [Color(0xFFFF6B6B), Color(0xFFEE5A24)], '/find-donor', isDark, 0)),
                  const SizedBox(width: 16),
                  Expanded(child: _actionCard(context, 'Request\nBlood', Icons.bloodtype_rounded,
                    const [Color(0xFFFF4D4D), Color(0xFFFF0000)], '/request-blood', isDark, 1)),
                ],
              ),

              const SizedBox(height: 16),

              _actionCard(context, 'Nearby Blood Donation Camps', Icons.local_hospital_rounded,
                const [Color(0xFF6C5CE7), Color(0xFFA29BFE)], '/map', isDark, 2, fullWidth: true),

              const SizedBox(height: 28),

              // Recent requests
              Text('Recent Requests',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkText : AppColors.lightText))
                  .animate().fadeIn(delay: 600.ms),

              const SizedBox(height: 16),

              ...List.generate(MockData.bloodRequests.length, (i) {
                final req = MockData.bloodRequests[i];
                return _requestCard(context, req.patientName, req.bloodGroup,
                  req.hospitalName, req.urgencyLevel, req.requestDate, isDark, i);
              }),

              const SizedBox(height: 28),

              // Blood camps
              Text('Upcoming Camps',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkText : AppColors.lightText))
                  .animate().fadeIn(delay: 800.ms),

              const SizedBox(height: 16),

              SizedBox(
                height: 170,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: MockData.bloodCamps.length,
                  itemBuilder: (context, i) {
                    final camp = MockData.bloodCamps[i];
                    return _campCard(camp, isDark, i);
                  },
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionCard(BuildContext context, String title, IconData icon,
      List<Color> colors, String route, bool isDark, int index, {bool fullWidth = false}) {
    return GestureDetector(
      onTap: () => context.go(route),
      child: Container(
        height: fullWidth ? 90 : 140,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: colors.first.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(title,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: fullWidth ? 16 : 18, fontWeight: FontWeight.w600)),
            ),
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
          ],
        ),
      ),
    ).animate()
        .fadeIn(delay: Duration(milliseconds: 350 + (index * 100)), duration: 400.ms)
        .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _requestCard(BuildContext context, String name, String bg,
      String hospital, String urgency, DateTime date, bool isDark, int i) {
    final urgencyColor = urgency == 'Critical' ? AppColors.urgentRed
        : urgency == 'Urgent' ? AppColors.warningOrange : AppColors.safeGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: urgencyColor.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(bg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15,
                color: isDark ? AppColors.darkText : AppColors.lightText)),
              const SizedBox(height: 2),
              Text(hospital, style: TextStyle(fontSize: 13,
                color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: urgencyColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(urgency, style: TextStyle(color: urgencyColor, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    ).animate()
        .fadeIn(delay: Duration(milliseconds: 650 + (i * 80)), duration: 400.ms)
        .slideX(begin: 0.05, end: 0);
  }

  Widget _campCard(Map<String, dynamic> camp, bool isDark, int i) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.local_hospital_rounded, color: Color(0xFF6C5CE7), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(camp['name'], style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14,
              color: isDark ? AppColors.darkText : AppColors.lightText), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.location_on_rounded, size: 14, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
            const SizedBox(width: 4),
            Expanded(child: Text(camp['location'], style: TextStyle(fontSize: 12,
              color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Icon(Icons.calendar_today_rounded, size: 14, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
            const SizedBox(width: 4),
            Text(DateFormat('MMM dd, yyyy').format(camp['date']),
              style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
          ]),
          const Spacer(),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (camp['registered'] as int) / (camp['slots'] as int),
              backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryRedLight),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text('${camp['registered']}/${camp['slots']} slots filled',
            style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
        ],
      ),
    ).animate()
        .fadeIn(delay: Duration(milliseconds: 900 + (i * 100)), duration: 400.ms)
        .slideX(begin: 0.1, end: 0);
  }
}
