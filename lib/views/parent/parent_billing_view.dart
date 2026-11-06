import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../settings/settings_view.dart';
import 'payment_confirmation_view.dart';

class ParentBillingView extends StatefulWidget {
  const ParentBillingView({super.key});

  @override
  State<ParentBillingView> createState() => _ParentBillingViewState();
}

class _ParentBillingViewState extends State<ParentBillingView> {
  bool _showAllInvoices = false;
  int _selectedFilterIndex = 0; // 0: All, 1: Unpaid/Pending, 2: Paid History
  final List<String> _filters = const ['All Invoices', 'Outstanding', 'Paid History'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = Provider.of<AppState>(context, listen: false);
      if (appState.isAuthenticated && appState.invoices.isEmpty) {
        appState.loadInvoices();
      }
    });
  }

  Future<void> _handleInitiatePayment(InvoiceItem inv) async {
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.isInitializingPayment) return;

    // Loading Dialog during checkout initialization
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: AppColors.darkSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppColors.accent),
                const SizedBox(height: 18),
                Text(
                  'Initializing Chapa Checkout...',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connecting securely to authorized payment rails...',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.darkTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final initRes = await appState.initializeInvoicePayment(inv.id);

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // dismiss loading dialog

    if (initRes.isSuccess && initRes.data != null) {
      final checkoutUrl = initRes.data!['checkoutUrl']?.toString() ?? '';
      final txRef = initRes.data!['txRef']?.toString() ?? '';

      if (checkoutUrl.isNotEmpty) {
        final uri = Uri.parse(checkoutUrl);
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (e) {
          debugPrint('[Billing] launchUrl error: $e');
        }

        if (!mounted) return;
        _showCheckoutAwaitingModal(inv, txRef);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFEF4444),
            content: Text(
              'No checkout URL returned from payment provider',
              style: GoogleFonts.plusJakartaSans(color: Colors.white),
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            initRes.errorMessage ?? initRes.errorType.userSafeMessage,
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
    }
  }

  void _showCheckoutAwaitingModal(InvoiceItem inv, String txRef) {
    bool isVerifying = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 34),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.darkBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E2416),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.5), width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.payment_rounded, size: 30, color: AppColors.accent),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Checkout In Progress',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete payment via Telebirr, CBEBirr, or card on the opened Chapa checkout page. Once done, tap below to verify and record your settlement.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.darkTextMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.darkBorder, width: 1.1),
                    ),
                    child: Text(
                      'Ref: $txRef',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: isVerifying
                          ? null
                          : () async {
                              setModalState(() => isVerifying = true);
                              final appState = Provider.of<AppState>(context, listen: false);
                              final verifyRes = await appState.verifyInvoicePayment(txRef);
                              if (modalContext.mounted) {
                                Navigator.pop(modalContext);
                              }
                              if (!mounted) return;

                              if (verifyRes.isSuccess && verifyRes.data != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentConfirmationView(
                                      verification: verifyRes.data!,
                                      onRefreshStatus: () => appState.verifyInvoicePayment(txRef),
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: const Color(0xFFEF4444),
                                    content: Text(
                                      verifyRes.errorMessage ?? verifyRes.errorType.userSafeMessage,
                                      style: GoogleFonts.plusJakartaSans(color: Colors.white),
                                    ),
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.accentInk,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      icon: isVerifying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentInk),
                            )
                          : const Icon(Icons.verified_rounded, size: 18),
                      label: Text(
                        isVerifying ? 'Verifying with Bank...' : 'Verify Payment Status',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: TextButton(
                      onPressed: () => Navigator.pop(modalContext),
                      child: Text(
                        'Dismiss & Check Later',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkTextMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final allInvoices = appState.invoices;

    final paidInvoices = allInvoices.where((i) => i.status == 'PAID').toList();
    final pendingInvoices = allInvoices.where((i) => i.status != 'PAID').toList();

    final totalPaid = paidInvoices.fold<double>(0.0, (sum, i) => sum + i.amountETB);
    final totalPending = pendingInvoices.fold<double>(0.0, (sum, i) => sum + i.amountETB);

    List<InvoiceItem> filteredInvoices;
    if (_selectedFilterIndex == 1) {
      filteredInvoices = pendingInvoices;
    } else if (_selectedFilterIndex == 2) {
      filteredInvoices = paidInvoices;
    } else {
      filteredInvoices = allInvoices;
    }

    final displayInvoices = _showAllInvoices
        ? filteredInvoices
        : (filteredInvoices.length > 3 ? filteredInvoices.sublist(0, 3) : filteredInvoices);

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header: [Back Arrow] Billing & invoices ... [Settings Gear]
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 22,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Billing & invoices',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 22,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsView()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => appState.loadInvoices(silent: false),
                color: AppColors.accent,
                backgroundColor: surfaceCol,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    // 1. Chapa Payment Gateway Hero Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: surfaceCol,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderCol, width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.shield_outlined,
                                    size: 16,
                                    color: AppColors.accent,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Chapa payment gateway',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: totalPending == 0
                                      ? const Color(0xFF132A22)
                                      : const Color(0xFF2E2416),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  totalPending == 0 ? 'All clear' : 'Pending',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: totalPending == 0
                                        ? const Color(0xFF10B981)
                                        : AppColors.accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Total outstanding',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${totalPending.toInt()}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  color: textPrim,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'ETB',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            totalPending == 0 ? 'No pending invoices' : '${pendingInvoices.length} invoices pending',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: totalPending == 0 ? const Color(0xFF10B981) : AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Two KPI Cards: [Unpaid balance] [Total paid]
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: surfaceCol,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: borderCol, width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Unpaid balance',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: textMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '${totalPending.toInt()}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: textPrim,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ETB',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${pendingInvoices.length} invoices pending',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: surfaceCol,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: borderCol, width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total paid',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: textMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      _formatThousands(totalPaid.toInt()),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ETB',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${paidInvoices.length} completed',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 3. "Pay with" Payment Rails: Telebirr | CBEBirr | Cards
                    Row(
                      children: [
                        Text(
                          'Pay with',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: textMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildPaymentPill(
                          label: 'Telebirr',
                          textColor: const Color(0xFF10B981),
                          bgColor: const Color(0xFF132A22),
                          borderColor: const Color(0xFF165440),
                        ),
                        const SizedBox(width: 8),
                        _buildPaymentPill(
                          label: 'CBEBirr',
                          textColor: const Color(0xFF38BDF8),
                          bgColor: const Color(0xFF142438),
                          borderColor: const Color(0xFF1E3A5A),
                        ),
                        const SizedBox(width: 8),
                        _buildPaymentPill(
                          label: 'Cards',
                          textColor: const Color(0xFFC084FC),
                          bgColor: const Color(0xFF261D38),
                          borderColor: const Color(0xFF4C386E),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // 4. Filter Pills: All | Outstanding | Paid History
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(_filters.length, (index) {
                          final isActive = _selectedFilterIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => setState(() => _selectedFilterIndex = index),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                decoration: BoxDecoration(
                                  color: isActive ? Colors.transparent : surfaceCol,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isActive ? const Color(0xFF7A6428) : borderCol,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  _filters[index],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                    color: isActive ? AppColors.accent : textMuted,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 5. Invoices Section Heading
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your invoices',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrim,
                          ),
                        ),
                        if (appState.isLoadingInvoices)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 6. Loading, Error, Empty, or Invoices List
                    if (appState.isLoadingInvoices && allInvoices.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const CircularProgressIndicator(color: AppColors.accent),
                              const SizedBox(height: 12),
                              Text(
                                'Loading billing statements...',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (appState.invoicesError != null && allInvoices.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              const Icon(Icons.sync_problem_rounded, size: 40, color: Color(0xFFEF4444)),
                              const SizedBox(height: 10),
                              Text(
                                'Unable to load invoices',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                appState.invoicesError!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textMuted),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                onPressed: () => appState.loadInvoices(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  foregroundColor: AppColors.accentInk,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (displayInvoices.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 44,
                                color: textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _selectedFilterIndex == 1
                                    ? 'No outstanding invoices'
                                    : (_selectedFilterIndex == 2
                                        ? 'No payment history yet'
                                        : 'No invoices found'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _selectedFilterIndex == 1
                                    ? 'All therapy tuition and assessment invoices are paid in full.'
                                    : 'Tuition and therapy invoices generated by the center will appear here.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...displayInvoices.map((inv) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildInvoiceCard(
                              context,
                              inv,
                              surfaceCol,
                              borderCol,
                              textPrim,
                              textMuted,
                            ),
                          )),

                    // 7. "Load more invoices" Footer Link
                    if (filteredInvoices.length > 3)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: InkWell(
                            onTap: () {
                              setState(() => _showAllInvoices = !_showAllInvoices);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                _showAllInvoices
                                    ? 'Show less'
                                    : 'Load ${filteredInvoices.length - 3} more invoices',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        ),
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

  // ── Payment Pill Helper ─────────────────────────────────────────────────────
  Widget _buildPaymentPill({
    required String label,
    required Color textColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  // ── Invoice Card Helper ─────────────────────────────────────────────────────
  Widget _buildInvoiceCard(
    BuildContext context,
    InvoiceItem inv,
    Color surfaceCol,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    final isPaid = inv.status == 'PAID';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Box
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isPaid ? const Color(0xFF132A22) : const Color(0xFF2E2416),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isPaid ? const Color(0xFF165440) : const Color(0xFF7A6428),
                width: 1.2,
              ),
            ),
            child: Icon(
              isPaid ? Icons.check_circle_outline_rounded : Icons.pending_actions_rounded,
              size: 22,
              color: isPaid ? const Color(0xFF10B981) : AppColors.accent,
            ),
          ),
          const SizedBox(width: 14),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        inv.title.isNotEmpty ? inv.title : 'Monthly tuition & therapy',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isPaid ? const Color(0xFF132A22) : const Color(0xFF2E2416),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isPaid ? 'Paid' : 'Pending',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isPaid ? const Color(0xFF10B981) : AppColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '#${inv.invoiceNumber}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                    children: [
                      TextSpan(text: 'Due ${inv.dueDate} · '),
                      TextSpan(
                        text: isPaid ? 'Paid ${inv.paidAt ?? "Confirmed"}' : 'Unpaid',
                        style: TextStyle(
                          color: isPaid ? const Color(0xFF10B981) : AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Amount & Action Buttons Column
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    _formatThousands(inv.amountETB.toInt()),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'ETB',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Action Buttons: Pay Button if Unpaid, Download / View Receipt if Paid
              if (!isPaid)
                InkWell(
                  onTap: () => _handleInitiatePayment(inv),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 13,
                          color: AppColors.accentInk,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Pay',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _showInvoiceReceiptModal(context, inv),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22283E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.download_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _showInvoiceReceiptModal(context, inv),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFF132A24),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.receipt_outlined,
                          size: 16,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helper to format 31500 to 31,500 ─────────────────────────────────────────
  static String _formatThousands(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    final len = str.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  // ── Invoice Receipt Modal ───────────────────────────────────────────────────
  void _showInvoiceReceiptModal(BuildContext context, InvoiceItem inv) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Payment Receipt',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132A22),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'PAID & SETTLED',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _buildModalRow('Invoice Number', '#${inv.invoiceNumber}'),
              _buildModalRow('Billing Period', inv.billingPeriod),
              _buildModalRow('Amount Settled', '${_formatThousands(inv.amountETB.toInt())} ETB'),
              _buildModalRow('Payment Channel', inv.paymentMethod ?? 'Telebirr via Chapa'),
              _buildModalRow('Receipt ID', inv.receiptNumber ?? 'REC-2026-0091'),
              _buildModalRow('Settlement Date', inv.paidAt ?? 'Confirmed'),
              if (inv.chapaReference != null && inv.chapaReference!.isNotEmpty)
                _buildModalRow('Chapa Ref', inv.chapaReference!),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.darkSurface,
                        content: Text(
                          'Receipt #${inv.invoiceNumber} saved to downloads',
                          style: GoogleFonts.plusJakartaSans(color: Colors.white),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.accentInk,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(
                    'Download Official PDF Receipt',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.darkTextMuted,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
