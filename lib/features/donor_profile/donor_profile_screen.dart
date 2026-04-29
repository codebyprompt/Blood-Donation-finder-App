// Donor Profile Screen
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_data.dart';

class DonorProfileScreen extends StatelessWidget {
  final String donorId;
  const DonorProfileScreen({super.key, required this.donorId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final donor = MockData.donors.firstWhere((d) => d.id == donorId, orElse: () => MockData.donors.first);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Back
            Row(children: [
              GestureDetector(onTap: () => context.pop(),
                child: Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: isDark ? AppColors.darkCard : Colors.grey.shade100, borderRadius: BorderRadius.circular(14)),
                  child: Icon(Icons.arrow_back_rounded, color: isDark ? AppColors.darkText : AppColors.lightText))),
              const SizedBox(width: 16),
              Text('Donor Profile', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkText : AppColors.lightText)),
            ]).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 32),

            // Avatar
            Hero(
              tag: 'donor-avatar-${donor.id}',
              child: Container(width: 100, height: 100,
                decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.primaryRed.withOpacity(0.4), blurRadius: 30)]),
                child: Center(child: Text(donor.bloodGroup,
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)))),
            ).animate().scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 500.ms, curve: Curves.easeOutBack),

            const SizedBox(height: 16),
            Text(donor.name, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkText : AppColors.lightText)).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 4),
            Text(donor.location, style: TextStyle(color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext, fontSize: 16))
              .animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 32),

            // Info cards
            _infoTile(Icons.bloodtype_rounded, 'Blood Group', donor.bloodGroup, isDark, 0),
            _infoTile(Icons.calendar_today_rounded, 'Last Donation', DateFormat('MMM dd, yyyy').format(donor.lastDonationDate), isDark, 1),
            _infoTile(Icons.location_on_rounded, 'Location', donor.location, isDark, 2),
            _infoTile(Icons.straighten_rounded, 'Distance', '${donor.distance} km away', isDark, 3),
            _infoTile(Icons.phone_rounded, 'Phone', donor.phone, isDark, 4),
            _infoTile(Icons.check_circle_rounded, 'Status', donor.isAvailable ? 'Available' : 'Unavailable', isDark, 5),

            const SizedBox(height: 32),

            // Request button with pulse
            _PulseButton(onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: const Text('Request sent successfully!'),
                backgroundColor: AppColors.safeGreen,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ));
            }),
          ]),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value, bool isDark, int i) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.15 : 0.04), blurRadius: 10)],
      ),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.primaryRed.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: AppColors.primaryRedLight, size: 22)),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkText : AppColors.lightText)),
        ]),
      ]),
    ).animate().fadeIn(delay: Duration(milliseconds: 300 + (i * 80)), duration: 400.ms).slideX(begin: 0.05, end: 0);
  }
}

class _PulseButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _PulseButton({required this.onPressed});
  @override
  State<_PulseButton> createState() => _PulseButtonState();
}

class _PulseButtonState extends State<_PulseButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _ctrl, builder: (context, child) {
      final scale = 1.0 + (_ctrl.value * 0.05);
      return Transform.scale(scale: scale, child: child);
    }, child: GestureDetector(
      onTap: widget.onPressed,
      child: Container(width: double.infinity, height: 56,
        decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.primaryRed.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))]),
        child: Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.water_drop_rounded, color: Colors.white),
          const SizedBox(width: 8),
          Text('Request Blood Now', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ])),
      ),
    ));
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;
  const AnimatedBuilder({super.key, required Animation<double> animation, required this.builder, this.child}) : super(listenable: animation);
  @override
  Widget build(BuildContext context) => builder(context, child);
}
