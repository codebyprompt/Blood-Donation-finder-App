// ============================================================
// Find Donor Screen - Search & filter donors
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/donor_provider.dart';
import '../../widgets/donor_card.dart';
import '../../widgets/shimmer_loading.dart';

class FindDonorScreen extends ConsumerStatefulWidget {
  const FindDonorScreen({super.key});

  @override
  ConsumerState<FindDonorScreen> createState() => _FindDonorScreenState();
}

class _FindDonorScreenState extends ConsumerState<FindDonorScreen> {
  final _locationController = TextEditingController();
  String? _selectedBloodGroup;

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final donorState = ref.watch(donorProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text('Find Donor',
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkText : AppColors.lightText))
                  .animate().fadeIn(duration: 400.ms).slideX(begin: -0.05, end: 0),
              const SizedBox(height: 4),
              Text('Search by blood group & location',
                style: GoogleFonts.poppins(fontSize: 14,
                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext))
                  .animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 20),

              // Filters row
              Row(
                children: [
                  // Blood group dropdown
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBloodGroup,
                          hint: Text('Blood Group', style: TextStyle(
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext, fontSize: 14)),
                          isExpanded: true,
                          dropdownColor: isDark ? AppColors.darkCard : AppColors.lightSurface,
                          icon: Icon(Icons.arrow_drop_down, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                          items: [
                            const DropdownMenuItem(value: '', child: Text('All')),
                            ...AppConstants.bloodGroups.map((g) =>
                              DropdownMenuItem(value: g, child: Text(g, style: TextStyle(
                                color: isDark ? AppColors.darkText : AppColors.lightText)))),
                          ],
                          onChanged: (val) {
                            setState(() => _selectedBloodGroup = val);
                            ref.read(donorProvider.notifier).filterByBloodGroup(val);
                          },
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                  ),
                  const SizedBox(width: 12),
                  // Location input
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200),
                      ),
                      child: TextField(
                        controller: _locationController,
                        style: TextStyle(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Location',
                          hintStyle: TextStyle(color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          suffixIcon: Icon(Icons.location_on_rounded, size: 20,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                        ),
                        onChanged: (val) => ref.read(donorProvider.notifier).filterByLocation(val),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Results count
              Text('${donorState.filteredDonors.length} donors found',
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext))
                  .animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 12),

              // Donor list
              Expanded(
                child: donorState.isLoading
                  ? const ShimmerLoading()
                  : donorState.filteredDonors.isEmpty
                    ? Center(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.search_off_rounded, size: 64,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                          const SizedBox(height: 16),
                          Text('No donors found', style: GoogleFonts.poppins(fontSize: 16,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
                        ]).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: donorState.filteredDonors.length,
                        itemBuilder: (context, i) {
                          final donor = donorState.filteredDonors[i];
                          return DonorCard(
                            donor: donor,
                            index: i,
                            onTap: () => context.push('/donor-profile/${donor.id}'),
                            onCall: () => _showCallDialog(context, donor.name, donor.phone, isDark),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCallDialog(BuildContext context, String name, String phone, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Call $name?', style: TextStyle(color: isDark ? AppColors.darkText : AppColors.lightText)),
        content: Text(phone, style: TextStyle(color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext, fontSize: 18)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.safeGreen),
            child: const Text('Call', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
