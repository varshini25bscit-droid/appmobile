import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/supply_share_provider.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:rainwater_calculator/services/supply_repository.dart';

void main() {
  testWidgets('Preserved template shell renders navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });

  testWidgets('Splash screen auto-navigates to login with validation and create account', (tester) async {
    final provider = SupplyShareProvider(
      SupplyRepository(LocalStorageService.inMemory()),
    );

    await tester.pumpWidget(SupplyShareApp(provider: provider));

    expect(find.text('SupplyShare'), findsOneWidget);
    expect(find.text('Disaster Preparedness & Resource Sharing'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    // Verify validation rejects invalid email
    await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    // Enter valid email and sign in
    await tester.enterText(
      find.byType(TextFormField).first,
      'coordinator@supplyshare.org',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Total Relief Units'), findsOneWidget);
  });

  testWidgets('Registration screen validates fields, terms, and navigates home', (tester) async {
    final provider = SupplyShareProvider(
      SupplyRepository(LocalStorageService.inMemory()),
    );

    await tester.pumpWidget(SupplyShareApp(provider: provider));
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join SupplyShare'), findsOneWidget);

    // Fill fields with mismatched passwords and unchecked terms
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex Morgan');
    await tester.enterText(fields.at(1), 'alex@supplyshare.org');
    await tester.enterText(fields.at(2), '+1 555 014 8920');
    await tester.enterText(fields.at(3), 'relief123');
    await tester.enterText(fields.at(4), 'mismatch');

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(
      find.text('Please accept the terms and privacy policy to continue'),
      findsOneWidget,
    );

    // Fix confirm password and accept terms
    await tester.enterText(fields.at(4), 'relief123');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Total Relief Units'), findsOneWidget);
  });

  testWidgets('SupplyShare shell renders disaster relief navigation and KPIs', (tester) async {
    final provider = SupplyShareProvider(
      SupplyRepository(LocalStorageService.inMemory()),
    );

    await tester.pumpWidget(
      SupplyShareApp(provider: provider, skipSplash: true),
    );

    expect(find.text('SupplyShare'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Hubs'), findsOneWidget);
    expect(find.text('Total Relief Units'), findsOneWidget);

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Relief Inventory'), findsOneWidget);
    expect(find.text('Potable Water Jerrycans (20L)'), findsOneWidget);

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Field Requests'), findsOneWidget);
    expect(find.text('Clean Drinking Water & Purification Tablets'), findsOneWidget);
  });
}
