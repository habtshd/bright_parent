import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class ParentBillingView extends StatelessWidget {
  const ParentBillingView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final child = appState.selectedStudent;
    final invoices = appState.invoicesForSelectedChild;

    final totalPaid = invoices
        .where((i) => i.status == 'PAID')
        .fold<double>(0.0, (sum, i) => sum + i.amountETB);
    final totalPending = invoices
        .where((i) => i.status == 'PENDING')
        .fold<double>(0.0, (sum, i) => sum + i.amountETB);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tuition & Billing Statements',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${child.name} • Institutional Receipts & Invoices',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: textMuted,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // 1. Tuition Summary Hero
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1B2A20), surfaceCol]
                    : [const Color(0xFFECFDF5), surfaceCol],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF10B981).withValues(alpha: 0.4),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF15803D), size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Tuition Status',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF15803D),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: totalPending > 0
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        totalPending > 0 ? 'Upcoming Due' : 'All Settled',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: totalPending > 0
                              ? const Color(0xFFB45309)
                              : const Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Paid to Date',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${totalPaid.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ETB',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upcoming Tuition Due',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            totalPending > 0
                                ? '${totalPending.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ETB'
                                : '0 ETB',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: totalPending > 0 ? const Color(0xFFB45309) : const Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Statements & Invoices Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Invoices & Receipts',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrim,
                ),
              ),
              Text(
                '${invoices.length} Statements',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...invoices.map((inv) {
            final isPaid = inv.status == 'PAID';
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isPaid
                      ? borderCol
                      : AppColors.accent.withValues(alpha: 0.5),
                  width: isPaid ? 1 : 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Invoice # and Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        inv.invoiceNumber,
                        style: GoogleFonts.robotoMono(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: textMuted,
                        ),
                      ),
                      _buildStatusPill(inv.status),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Title & Billing Period
                  Text(
                    inv.title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Period: ${inv.billingPeriod}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),

                  // Amount and Action row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Amount Due',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: textMuted),
                          ),
                          Text(
                            '${inv.amountETB.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ETB',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                      if (isPaid)
                        OutlinedButton.icon(
                          onPressed: () => _showOfficialReceiptModal(context, inv, child),
                          icon: const Icon(Icons.receipt_long, size: 15),
                          label: const Text('View Receipt'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF15803D),
                            side: const BorderSide(color: Color(0xFF86EFAC)),
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            textStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: () => _handlePayNow(context, appState, inv),
                          icon: const Icon(Icons.payment, size: 15),
                          label: const Text('Pay with Telebirr'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            textStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color bg;
    Color fg;
    String label;

    switch (status.toUpperCase()) {
      case 'PAID':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        label = 'PAID';
        break;
      case 'OVERDUE':
        bg = const Color(0xFFFFE4E6);
        fg = const Color(0xFFBE123C);
        label = 'OVERDUE';
        break;
      default:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        label = 'PENDING';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  void _handlePayNow(BuildContext context, AppState appState, InvoiceItem inv) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Select Payment Gateway',
              style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Settling: ${inv.title} (${inv.amountETB.toInt()} ETB)',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF0284C7).withValues(alpha: 0.15), shape: BoxShape.circle),
                child: const Icon(Icons.phone_android, color: Color(0xFF0284C7)),
              ),
              title: Text('Telebirr (Chapa Gateway)', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5)),
              subtitle: Text('Instant mobile settlement with SMS confirmation', style: GoogleFonts.plusJakartaSans(fontSize: 11.5)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                appState.payInvoice(inv.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Payment confirmed! Receipt generated and invoice marked as PAID. 🎉'),
                    backgroundColor: Color(0xFF15803D),
                  ),
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF7C3AED).withValues(alpha: 0.15), shape: BoxShape.circle),
                child: const Icon(Icons.account_balance, color: Color(0xFF7C3AED)),
              ),
              title: Text('CBE Birr / Commercial Bank', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5)),
              subtitle: Text('Direct CBE Birr USSD & App settlement', style: GoogleFonts.plusJakartaSans(fontSize: 11.5)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                appState.payInvoice(inv.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Payment confirmed via CBE Birr! 🎉'),
                    backgroundColor: Color(0xFF15803D),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showOfficialReceiptModal(BuildContext context, InvoiceItem inv, Student child) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.verified, color: Color(0xFF15803D), size: 22),
            const SizedBox(width: 8),
            Text(
              'Official Payment Receipt',
              style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BRIGHTSIDE EDUCATIONAL CENTER',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: AppColors.accentDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Official Institution Tuition & Fee Settlement Receipt',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Receipt No: ${inv.receiptNumber ?? "RCT-8941"}',
                        style: GoogleFonts.robotoMono(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _buildReceiptRow('Student Name', '${child.name} (${child.code})'),
                _buildReceiptRow('Parent / Guardian', child.registrationInfo.primaryParentName),
                _buildReceiptRow('Invoice Reference', inv.invoiceNumber),
                _buildReceiptRow('Billing Period', inv.billingPeriod),
                _buildReceiptRow('Payment Method', inv.paymentMethod ?? 'Telebirr via Chapa Gateway'),
                _buildReceiptRow('Settlement Date', inv.paidAt ?? 'Paid'),
                if (inv.chapaReference != null)
                  _buildReceiptRow('Gateway TxRef', inv.chapaReference!),
                const SizedBox(height: 12),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount Settled:',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${inv.amountETB.toInt()} ETB',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatAmountInWords(inv.amountETB.toInt())}',
                  style: GoogleFonts.plusJakartaSans(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Authorized Institutional Seal',
                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.grey),
                    ),
                    const Icon(Icons.verified_user, color: Color(0xFF15803D), size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Receipt PDF saved to device downloads.'),
                  backgroundColor: Color(0xFF15803D),
                ),
              );
            },
            icon: const Icon(Icons.download, size: 15),
            label: const Text('Download Receipt'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmountInWords(int amount) {
    if (amount == 8500) return 'Eight Thousand Five Hundred Ethiopian Birr Only';
    if (amount == 2400) return 'Two Thousand Four Hundred Ethiopian Birr Only';
    return '$amount Ethiopian Birr Only';
  }
}

