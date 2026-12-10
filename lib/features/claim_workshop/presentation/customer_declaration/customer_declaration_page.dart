import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/bottom_button.dart';
import '../../../../core/widgets/depth.dart';
import '../../state/claim_flow_provider.dart';

const _declarationText =
    'I confirm that the photos/videos submitted are genuine and captured today. The '
    'vehicle is in my possession, and its condition is fully and accurately shown. No '
    'undisclosed damages exist, and no any lapsed insurance period. I understand that '
    'any false declaration may lead to policy cancellation or claim rejection.';

/// Port of `CustomerDeclarationPage.jsx`. The web version never renders
/// `AppHeader` on this route (it's imported but unused in the JSX) --
/// matched here by simply not including it.
class CustomerDeclarationPage extends ConsumerStatefulWidget {
  const CustomerDeclarationPage({super.key});

  @override
  ConsumerState<CustomerDeclarationPage> createState() => _CustomerDeclarationPageState();
}

class _CustomerDeclarationPageState extends ConsumerState<CustomerDeclarationPage> {
  bool _agreed = false;

  void _continue() {
    ref.read(claimFlowProvider.notifier).setCustomerDeclarationAccepted(true);
    context.go(AppRoutes.vehicleInformation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'CUSTOMER DECLARATION',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1.1),
              ),
              const SizedBox(height: 32),
              Entrance(
                delay: const Duration(milliseconds: 120),
                child: Card3D(
                  padding: const EdgeInsets.all(18),
                  radius: 18,
                  child: const Text(
                    _declarationText,
                    style: TextStyle(fontSize: 15, height: 1.8, color: Colors.white),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _agreed = !_agreed),
                child: Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Row(
                    children: [
                      Checkbox(value: _agreed, onChanged: (v) => setState(() => _agreed = v ?? false)),
                      const SizedBox(width: 2),
                      const Text('I Agree', style: TextStyle(fontSize: 14, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: BottomButton(
                  label: 'Continue',
                  onPressed: _agreed ? _continue : null,
                  disabled: !_agreed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
