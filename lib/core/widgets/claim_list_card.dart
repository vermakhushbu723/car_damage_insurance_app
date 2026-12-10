import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ClaimListCard extends StatelessWidget {
  const ClaimListCard({
    super.key,
    required this.insurerName,
    required this.claimNumber,
    required this.registrationNumber,
    required this.insuredName,
    required this.status,
    required this.onViewDetails,
  });

  final String insurerName;
  final String claimNumber;
  final String registrationNumber;
  final String insuredName;
  final String status;
  final VoidCallback onViewDetails;

  bool get _isCompleted => status == 'Completed';

  @override
  Widget build(BuildContext context) {
    final badgeGradient = _isCompleted
        ? const LinearGradient(colors: [Color(0xFF16A34A), Color(0xFF22C55E)])
        : const LinearGradient(colors: [Color(0xFFE11D2A), Color(0xFFF0603A)]);
    final badgeGlow = _isCompleted ? const Color(0xFF22C55E) : const Color(0xFFF0603A);
    final badgeIcon = _isCompleted ? Icons.check_circle : Icons.hourglass_empty;

    final rows = <(IconData, String, String)>[
      (Icons.person_outline, 'Insurer Name', insurerName),
      (Icons.description_outlined, 'Claim Number', claimNumber),
      (Icons.calendar_today_outlined, 'Registration Number', registrationNumber),
      (Icons.person_outline, 'Insured Name', insuredName),
    ];

    return GestureDetector(
      onTap: onViewDetails,
      child: Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF103A72), Color(0xFF0A2550)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E8BF0), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2CB7FF).withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status badge at top right
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: badgeGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: badgeGlow.withValues(alpha: 0.45),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(badgeIcon, color: Colors.white, size: 13),
                  const SizedBox(width: 5),
                  Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Car icon circle
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFF123B73), Color(0xFF0B2550)],
                  ),
                  border: Border.all(color: const Color(0xFF2CB7FF), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2CB7FF).withValues(alpha: 0.55),
                      blurRadius: 14,
                      spreadRadius: -1,
                    ),
                  ],
                ),
                child: const Icon(Icons.car_repair, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final row in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          children: [
                            Icon(row.$1, size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            SizedBox(
                              width: 108,
                              child: Text(
                                row.$2,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                row.$3,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Full-width View Details button
          GestureDetector(
            onTap: onViewDetails,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1256A0), Color(0xFF1E6FCC)],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF2CB7FF), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2CB7FF).withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.remove_red_eye_outlined, color: Colors.white, size: 15),
                  SizedBox(width: 6),
                  Text(
                    'View Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, color: Colors.white, size: 15),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
