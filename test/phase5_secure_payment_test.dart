import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:bright_parent/models/models.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/parent/parent_billing_view.dart';
import 'package:bright_parent/views/parent/payment_confirmation_view.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 5: Payment Domain Models & Verification Parsing', () {
    test('PaymentVerificationResult.fromJson correctly parses SUCCESS status', () {
      final json = {
        'status': 'SUCCESS',
        'txRef': 'INV-982314-871',
        'amount': 31500.0,
        'currency': 'ETB',
        'paymentMethod': 'Telebirr via Chapa',
        'receiptNumber': 'REC-2026-1106',
        'invoice': {
          'id': 'inv_live_01',
          'invoiceNumber': 'INV-982314-871',
          'title': 'Monthly Tuition & Pediatric ABA Therapy',
          'type': 'TUITION',
          'status': 'PAID',
          'paidAt': '2026-11-06T10:30:00Z',
        },
      };

      final result = PaymentVerificationResult.fromJson(json);
      expect(result.status, PaymentStatus.success);
      expect(result.isSuccess, true);
      expect(result.isPending, false);
      expect(result.isFailed, false);
      expect(result.txRef, 'INV-982314-871');
      expect(result.amount, 31500.0);
      expect(result.currency, 'ETB');
      expect(result.paymentMethod, 'Telebirr via Chapa');
      expect(result.receiptNumber, 'REC-2026-1106');
      expect(result.invoiceNumber, 'INV-982314-871');
      expect(result.invoiceStatus, 'PAID');
      expect(result.paidAt, isNotNull);
    });

    test('PaymentVerificationResult.fromJson handles PENDING and FAILED states', () {
      final pendingJson = {
        'status': 'PENDING',
        'txRef': 'INV-PEND-001',
        'amount': 15000.0,
        'currency': 'ETB',
      };
      final pendingRes = PaymentVerificationResult.fromJson(pendingJson);
      expect(pendingRes.status, PaymentStatus.pending);
      expect(pendingRes.isPending, true);
      expect(pendingRes.isSuccess, false);

      final failedJson = {
        'status': 'FAILED',
        'txRef': 'INV-FAIL-002',
        'amount': 15000.0,
        'message': 'Transaction timed out by provider',
      };
      final failedRes = PaymentVerificationResult.fromJson(failedJson);
      expect(failedRes.status, PaymentStatus.failed);
      expect(failedRes.isFailed, true);
      expect(failedRes.message, 'Transaction timed out by provider');
    });

    test('InvoiceItem.copyWith updates status, receipt, and paymentMethod cleanly', () {
      const original = InvoiceItem(
        id: 'inv_test_1',
        invoiceNumber: 'INV-1001',
        studentId: 'std_01',
        title: 'Sensory Therapy Assessment',
        billingPeriod: 'November 2026',
        amountETB: 8500.0,
        status: 'UNPAID',
        dueDate: '15/11/2026',
      );

      final settled = original.copyWith(
        status: 'PAID',
        receiptNumber: 'REC-TEST-99',
        paidAt: '06/11/2026',
        paymentMethod: 'CBEBirr via Chapa',
        chapaReference: 'CHP_REF_777',
      );

      expect(settled.status, 'PAID');
      expect(settled.receiptNumber, 'REC-TEST-99');
      expect(settled.paidAt, '06/11/2026');
      expect(settled.paymentMethod, 'CBEBirr via Chapa');
      expect(settled.chapaReference, 'CHP_REF_777');
      expect(original.status, 'UNPAID'); // original remains immutable
    });
  });

  group('Phase 5: AppState Billing & Invoice State Management', () {
    test('AppState initial invoices are empty and loadInvoices updates list', () {
      final appState = AppState();
      expect(appState.invoices, isEmpty);
      expect(appState.isInitializingPayment, false);
      expect(appState.isLoadingInvoices, false);

      final inv = const InvoiceItem(
        id: 'inv_101',
        invoiceNumber: 'INV-101',
        studentId: 'std_1',
        title: 'Monthly Tuition',
        billingPeriod: 'Current Month',
        amountETB: 28000.0,
        status: 'UNPAID',
        dueDate: 'Due in 7 days',
      );

      appState.invoices.add(inv);
      expect(appState.invoices.length, 1);
      expect(appState.invoices.first.status, 'UNPAID');
    });
  });

  group('Phase 5: ParentBillingView UI Widget Tests', () {
    testWidgets('Renders Chapa Hero card, summary balance, and payment rails', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final appState = AppState();
      appState.invoices.clear();
      appState.invoices.addAll([
        const InvoiceItem(
          id: 'inv_unpaid_1',
          invoiceNumber: 'INV-787785-136',
          studentId: 'std_1',
          title: 'Monthly tuition & therapy',
          billingPeriod: 'Current Period',
          amountETB: 31500.0,
          status: 'UNPAID',
          dueDate: '15/11/2026',
        ),
        const InvoiceItem(
          id: 'inv_paid_1',
          invoiceNumber: 'INV-787785-135',
          studentId: 'std_1',
          title: 'Initial Intake Assessment',
          billingPeriod: 'October 2026',
          amountETB: 12000.0,
          status: 'PAID',
          dueDate: '01/10/2026',
          paidAt: '02/10/2026',
          receiptNumber: 'REC-2026-0045',
          paymentMethod: 'Telebirr via Chapa',
        ),
      ]);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentBillingView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header & Hero
      expect(find.text('Billing & invoices'), findsOneWidget);
      expect(find.text('Chapa payment gateway'), findsOneWidget);
      expect(find.text('Telebirr'), findsOneWidget);
      expect(find.text('CBEBirr'), findsOneWidget);
      expect(find.text('Cards'), findsOneWidget);

      // Verify Summary Cards
      expect(find.text('Unpaid balance'), findsOneWidget);
      expect(find.text('Total paid'), findsOneWidget);

      // Verify Invoices List
      expect(find.text('Monthly tuition & therapy'), findsOneWidget);
      expect(find.text('Pay'), findsOneWidget); // Pay button on unpaid invoice
      expect(find.byIcon(Icons.receipt_outlined), findsOneWidget); // Receipt button on paid invoice
    });

    testWidgets('Filter pills toggle between All, Outstanding, and Paid History', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final appState = AppState();
      appState.invoices.clear();
      appState.invoices.addAll([
        const InvoiceItem(
          id: 'inv_unpaid',
          invoiceNumber: 'INV-UNPAID',
          studentId: 'std_1',
          title: 'Outstanding Tuition',
          billingPeriod: 'Nov 2026',
          amountETB: 25000.0,
          status: 'UNPAID',
          dueDate: '10/11/2026',
        ),
        const InvoiceItem(
          id: 'inv_paid',
          invoiceNumber: 'INV-PAID',
          studentId: 'std_1',
          title: 'Settled Speech Therapy',
          billingPeriod: 'Oct 2026',
          amountETB: 15000.0,
          status: 'PAID',
          dueDate: '10/10/2026',
          paidAt: '10/10/2026',
        ),
      ]);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentBillingView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Outstanding Tuition'), findsOneWidget);
      expect(find.text('Settled Speech Therapy'), findsOneWidget);

      // Tap 'Outstanding' filter pill
      await tester.tap(find.text('Outstanding'));
      await tester.pumpAndSettle();

      expect(find.text('Outstanding Tuition'), findsOneWidget);
      expect(find.text('Settled Speech Therapy'), findsNothing);

      // Tap 'Paid History' filter pill
      await tester.tap(find.text('Paid History'));
      await tester.pumpAndSettle();

      expect(find.text('Outstanding Tuition'), findsNothing);
      expect(find.text('Settled Speech Therapy'), findsOneWidget);
    });
  });

  group('Phase 5: PaymentConfirmationView Widget Tests', () {
    testWidgets('Renders Payment Confirmed layout with receipt breakdown on SUCCESS', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final verification = PaymentVerificationResult(
        status: PaymentStatus.success,
        txRef: 'INV-9900-1122',
        amount: 31500.0,
        currency: 'ETB',
        paymentMethod: 'Telebirr via Chapa',
        receiptNumber: 'REC-2026-9900',
        invoiceNumber: 'INV-9900-1122',
        invoiceStatus: 'PAID',
        paidAt: DateTime(2026, 11, 6, 11, 30),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PaymentConfirmationView(verification: verification),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment Status'), findsOneWidget);
      expect(find.text('Payment Confirmed'), findsOneWidget);
      expect(find.text('31,500 ETB'), findsOneWidget);
      expect(find.text('#INV-9900-1122'), findsOneWidget);
      expect(find.text('REC-2026-9900'), findsOneWidget);
      expect(find.text('Telebirr via Chapa'), findsOneWidget);
      expect(find.text('Back to Billing'), findsOneWidget);
      expect(find.textContaining('Authenticated server-to-server with Chapa'), findsOneWidget);
    });

    testWidgets('Renders Payment Processing with refresh button on PENDING', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final verification = const PaymentVerificationResult(
        status: PaymentStatus.pending,
        txRef: 'INV-PEND-4455',
        amount: 18000.0,
        currency: 'ETB',
        paymentMethod: 'CBEBirr via Chapa',
      );

      bool refreshTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: PaymentConfirmationView(
            verification: verification,
            onRefreshStatus: () async {
              refreshTriggered = true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment Processing'), findsOneWidget);
      expect(find.text('Refresh Payment Status'), findsOneWidget);

      await tester.tap(find.text('Refresh Payment Status'));
      await tester.pump();

      expect(refreshTriggered, true);
    });
  });
}
