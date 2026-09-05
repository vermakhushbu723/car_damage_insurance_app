import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:car_damage_insurance_app/app.dart';

void main() {
  testWidgets('App boots to the ClaimWorkshop login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CarDamageInsuranceApp()));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Claim'), findsOneWidget);
    expect(find.text('Pre-Inspection'), findsOneWidget);
  });
}
