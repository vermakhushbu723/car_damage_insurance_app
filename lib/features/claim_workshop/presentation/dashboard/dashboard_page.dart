import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/claim_list_card.dart';
import '../../../../core/widgets/depth.dart';
import '../../data/demo_claims.dart';
import '../../domain/models/claim.dart';

enum _DashboardView { total, completed, pending, search }

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  _DashboardView _view = _DashboardView.total;
  final _searchController = TextEditingController();
  String _query = '';

  int get _totalCount => demoClaims.length;
  int get _completedCount =>
      demoClaims.where((c) => c.status == 'Completed').length;
  int get _pendingCount =>
      demoClaims.where((c) => c.status == 'Pending').length;

  List<Claim> get _filteredClaims {
    switch (_view) {
      case _DashboardView.completed:
        return demoClaims.where((c) => c.status == 'Completed').toList();
      case _DashboardView.pending:
        return demoClaims.where((c) => c.status == 'Pending').toList();
      case _DashboardView.search:
        final q = _query.trim().toLowerCase();
        if (q.isEmpty) return demoClaims;
        return demoClaims.where((c) {
          return [
            c.claimNumber,
            c.registrationNumber,
            c.insuredName,
            c.vehicle,
            c.location,
            c.insurerName,
          ].any((f) => f.toLowerCase().contains(q));
        }).toList();
      case _DashboardView.total:
        return demoClaims;
    }
  }

  String get _listTitle {
    switch (_view) {
      case _DashboardView.total:
        return 'All Claims';
      case _DashboardView.completed:
        return 'Completed Surveys';
      case _DashboardView.pending:
        return 'Pending Surveys';
      case _DashboardView.search:
        final count = _filteredClaims.length;
        return _query.isEmpty
            ? 'All Claims'
            : '$count result${count != 1 ? 's' : ''} found';
    }
  }

  Color get _listBadgeColor {
    switch (_view) {
      case _DashboardView.total:
        return AppColors.primary;
      case _DashboardView.completed:
        return AppColors.statusCompleted;
      case _DashboardView.pending:
        return AppColors.statusPending;
      case _DashboardView.search:
        return AppColors.iconClaim;
    }
  }

  void _selectView(_DashboardView view) {
    setState(() {
      _view = view;
      if (view != _DashboardView.search) {
        _query = '';
        _searchController.clear();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      systemNavigationBarColor: Color(0xFF071A30),
      systemNavigationBarIconBrightness: Brightness.light,
    ));
    final claims = _filteredClaims;

    return Scaffold(
      backgroundColor: const Color(0xFF071A3C),
      bottomNavigationBar: const _BottomNav(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF123E86), // vivid blue, blends with header image bottom
              Color(0xFF0C2C60),
              Color(0xFF071A3C),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
        children: [
          // ── Header (dual logos + welcome + car, baked design image) ────────
          SafeArea(
            bottom: false,
            child: Image.asset(
              'assets/images/hero/dashboard_header.png',
              width: double.infinity,
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 90,
                    ),
                    children: [
                      _StatCard(
                        icon: Icons.description_outlined,
                        count: _totalCount.toString().padLeft(2, '0'),
                        label: 'Total Claims',
                        accent: const Color(0xFF2CB7FF),
                        c1: const Color(0xFF2E7DF0),
                        c2: const Color(0xFF123E86),
                        selected: _view == _DashboardView.total,
                        onTap: () => _selectView(_DashboardView.total),
                      ),
                      _StatCard(
                        icon: Icons.task_alt,
                        count: _completedCount.toString().padLeft(2, '0'),
                        label: 'Survey Completed',
                        accent: const Color(0xFF26D07C),
                        c1: const Color(0xFF20B86E),
                        c2: const Color(0xFF0B6B43),
                        selected: _view == _DashboardView.completed,
                        onTap: () => _selectView(_DashboardView.completed),
                      ),
                      _StatCard(
                        icon: Icons.pending_actions,
                        count: _pendingCount.toString().padLeft(2, '0'),
                        label: 'Pending Survey',
                        accent: const Color(0xFFFF7A70),
                        c1: const Color(0xFFF07A3C),
                        c2: const Color(0xFFC13327),
                        selected: _view == _DashboardView.pending,
                        onTap: () => _selectView(_DashboardView.pending),
                      ),
                      _StatCard(
                        icon: Icons.search,
                        count: '',
                        label: 'Search Claim',
                        accent: const Color(0xFF9B8CFF),
                        c1: const Color(0xFF8A6EEA),
                        c2: const Color(0xFF5A3AC4),
                        selected: _view == _DashboardView.search,
                        onTap: () => _selectView(_DashboardView.search),
                      ),
                    ],
                  ),
                  if (_view == _DashboardView.search) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) => setState(() => _query = v),
                              decoration: const InputDecoration(
                                hintText: 'Search claim number, reg. no., name…',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                              onPressed: () => setState(() {
                                _query = '';
                                _searchController.clear();
                              }),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFF2CB7FF), Color(0xFF0183FE)],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _listTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _listBadgeColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          claims.length.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (claims.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'No claims match your search.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  else
                    EntranceList(
                      children: [
                        for (final claim in claims)
                          ClaimListCard(
                            insurerName: claim.insurerName,
                            claimNumber: claim.claimNumber,
                            registrationNumber: claim.registrationNumber,
                            insuredName: claim.insuredName,
                            status: claim.status,
                            onViewDetails: () => context.go(AppRoutes.claimStart),
                          ),
                      ],
                    ),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.accent,
    required this.c1,
    required this.c2,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String count;
  final String label;
  final Color accent;
  final Color c1;
  final Color c2;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable3D(
      onTap: onTap,
      borderRadius: 16,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c1, c2],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.9)
                : accent.withValues(alpha: 0.85),
            width: selected ? 2 : 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: selected ? 0.60 : 0.40),
              blurRadius: selected ? 26 : 16,
              offset: const Offset(0, 8),
              spreadRadius: -3,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.3),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (count.isNotEmpty)
                    Text(
                      count,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withValues(alpha: 0.9),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A2340), Color(0xFF071A30)],
        ),
        border: Border(top: BorderSide(color: Color(0x332CB7FF))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _NavItem(icon: Icons.home_filled, label: 'Home', active: true),
              _NavItem(icon: Icons.description_outlined, label: 'My Claims'),
              _NavItem(icon: Icons.notifications_outlined, label: 'Notifications', badge: '3'),
              _NavItem(icon: Icons.person_outline, label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, this.active = false, this.badge});
  final IconData icon;
  final String label;
  final bool active;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF2CB7FF) : Colors.white.withValues(alpha: 0.6);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: color, size: 24),
            if (badge != null)
              Positioned(
                right: -8,
                top: -6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Color(0xFFFF4D4D), shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  alignment: Alignment.center,
                  child: Text(badge!, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
      ],
    );
  }
}
