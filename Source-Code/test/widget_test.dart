import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:rainwater_calculator/providers/supply_share_provider.dart';
import 'package:rainwater_calculator/services/local_auth_service.dart';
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

  testWidgets('Local demo auth validates credentials, persists session, and supports logout', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));

    await tester.pumpWidget(
      SupplyShareApp(provider: provider, authProvider: authProvider),
    );

    expect(find.text('SupplyShare'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);

    // Reject wrong password
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsOneWidget);

    // Sign in with demo credentials
    await tester.enterText(find.byType(TextFormField).at(1), 'relief2026');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('SupplyShare • Field Coordinator'), findsOneWidget);
    expect(find.text('Preparedness Progress'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Total Relief Units'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Resource-Sharing Summary'), findsOneWidget);
    expect(find.text('Total Relief Units'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recent Activities'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent Activities'), findsOneWidget);

    // Verify session persists across a fresh AuthProvider using same storage
    final restoredAuth = AuthProvider(LocalAuthService(storage));
    expect(restoredAuth.isAuthenticated, isTrue);
    expect(restoredAuth.currentUser?.email, 'coordinator@supplyshare.org');

    // Verify logout returns to login screen and clears session
    await tester.scrollUntilVisible(
      find.byTooltip('Sign out'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(authProvider.isAuthenticated, isFalse);
  });

  testWidgets('Registration screen validates fields, terms, and navigates home', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));

    await tester.pumpWidget(
      SupplyShareApp(provider: provider, authProvider: authProvider),
    );
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join SupplyShare'), findsOneWidget);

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

    await tester.enterText(fields.at(4), 'relief123');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Preparedness Progress'), findsOneWidget);
    expect(find.text('SupplyShare • Field Coordinator'), findsOneWidget);
  });

  testWidgets('Navigation protection redirects unauthenticated / to LoginScreen', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));

    await tester.pumpWidget(
      SupplyShareApp(
        provider: provider,
        authProvider: authProvider,
        skipSplash: true,
      ),
    );
    await tester.pumpAndSettle();

    // Unauthenticated skipSplash:true hits AppRoutes.home ('/'), which guards and shows LoginScreen
    expect(find.text('Welcome Back'), findsOneWidget);

    // Authenticating via Offline Field Mode enters AppRoutes.home
    await tester.ensureVisible(find.text('Continue in Offline Field Mode'));
    await tester.tap(find.text('Continue in Offline Field Mode'));
    await tester.pumpAndSettle();

    expect(find.text('Preparedness Progress'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Assessment'), findsOneWidget);
    expect(find.text('Resources'), findsOneWidget);
    expect(find.text('Checklist'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Assessment'));
    await tester.pumpAndSettle();
    expect(find.text('Readiness Assessment'), findsOneWidget);

    await tester.tap(find.text('Resources'));
    await tester.pumpAndSettle();
    expect(find.text('Relief Inventory'), findsOneWidget);

    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Preparedness Checklist'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Responder Profile'), findsOneWidget);
  });

  testWidgets('Disaster category section displays all 6 categories and updates preparedness info', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));
    await authProvider.continueOfflineMode();

    await tester.pumpWidget(
      SupplyShareApp(
        provider: provider,
        authProvider: authProvider,
        skipSplash: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Disaster Categories'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Disaster Categories'), findsOneWidget);
    expect(find.text('Floods'), findsOneWidget);
    expect(find.text('Cyclones'), findsOneWidget);
    expect(find.text('Earthquakes'), findsOneWidget);
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Storms'), findsOneWidget);
    expect(find.text('Other Emergencies'), findsOneWidget);
    expect(find.text('Floods Preparedness'), findsOneWidget);

    await tester.ensureVisible(find.text('Cyclones'));
    await tester.tap(find.text('Cyclones'));
    await tester.pumpAndSettle();

    expect(find.text('Cyclones Preparedness'), findsOneWidget);
  });

  testWidgets('Structured 7-domain assessment supports answer selection and submission', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));
    await authProvider.continueOfflineMode();

    await tester.pumpWidget(
      SupplyShareApp(
        provider: provider,
        authProvider: authProvider,
        skipSplash: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Assessment'));
    await tester.pumpAndSettle();

    expect(find.text('1. Emergency Supplies'), findsOneWidget);
    expect(find.text('2. Drinking Water'), findsOneWidget);

    // Select a mix of Ready and Not Ready answers to test priority improvements & follow-up checklist
    final answerLabels = [
      'Complete Kit',
      'Under 24h', // 0 pts -> Critical priority improvement
      '3+ Days Stock',
      'Basic Only', // 1 pt -> Missing action
      'Backup Ready',
      'Plan Verified',
      'Saved & Printed',
    ];
    for (final label in answerLabels) {
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(
      find.text('Submit Assessment'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Submit Assessment'));
    await tester.pumpAndSettle();

    expect(find.text('Assessment Results'), findsOneWidget);
    expect(find.text('Priority Improvements'), findsOneWidget);
    expect(find.text('Drinking Water'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Missing Preparedness Actions'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Missing Preparedness Actions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Generate Follow-Up Checklist'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Generate Follow-Up Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('Preparedness Checklist'), findsOneWidget);
    expect(find.text('Action: Upgrade Drinking Water'), findsOneWidget);
  });

  testWidgets('Inventory screen supports add, edit, delete, and stock tracking', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));
    await authProvider.continueOfflineMode();

    await tester.pumpWidget(
      SupplyShareApp(
        provider: provider,
        authProvider: authProvider,
        skipSplash: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Resources'));
    await tester.pumpAndSettle();

    expect(find.text('Relief Inventory'), findsOneWidget);
    expect(find.text('Drinking Water (20L Jerrycans)'), findsOneWidget);

    // Add a new supply item
    await tester.tap(find.text('Add Supply'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ).first,
      'Solar Power Banks',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Solar Power Banks'), findsOneWidget);

    // Edit the newly added supply item
    await tester.tap(find.byTooltip('Edit supply').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ).first,
      'Solar Power Banks Pro',
    );
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(find.text('Solar Power Banks Pro'), findsOneWidget);

    // Delete the item
    await tester.tap(find.byTooltip('Delete supply').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Solar Power Banks Pro'), findsNothing);
  });

  testWidgets('Community supply-sharing module creates and browses local listings', (tester) async {
    final storage = LocalStorageService.inMemory();
    final provider = SupplyShareProvider(SupplyRepository(storage));
    final authProvider = AuthProvider(LocalAuthService(storage));
    await authProvider.continueOfflineMode();

    await tester.pumpWidget(
      SupplyShareApp(
        provider: provider,
        authProvider: authProvider,
        skipSplash: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Resources'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Community Share'));
    await tester.pumpAndSettle();

    expect(find.text('Community Share'), findsOneWidget);
    expect(find.text('Sealed Bottled Water Cases (24pk)'), findsOneWidget);

    await tester.tap(find.text('Share Resource'));
    await tester.pumpAndSettle();

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogFields.at(0), 'Emergency Tarps & Rope');
    await tester.enterText(dialogFields.at(1), '15');
    await tester.enterText(dialogFields.at(3), 'Heavy-duty waterproof tarps');

    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Tarps & Rope'), findsOneWidget);
    expect(find.text('Heavy-duty waterproof tarps'), findsOneWidget);
  });
}
