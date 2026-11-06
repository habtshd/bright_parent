import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';

class PaymentConfirmationView extends StatefulWidget {
  final PaymentVerificationResult verification;
  final Future<void> Function()? onRefreshStatus;

  const PaymentConfirmationView({
    super.key,
    required this.verification,
    this.onRefreshStatus,
  });

  @override
  State<PaymentConfirmationView> createState() => _PaymentConfirmationViewState();
}

class _PaymentConfirmationViewState extends State<PaymentConfirmationView> {
  late PaymentVerificationResult _currentVerification;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _currentVerification = widget.verification;
  }

  Future<void> _handleRefresh() async {
    if (widget.onRefreshStatus == null || _isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await widget.onRefreshStatus!();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final status = _currentVerification.status;
    final isSuccess = status == PaymentStatus.success;
    final isPending = status == PaymentStatus.pending;
    final isFailed = status == PaymentStatus.failed;

    Color statusColor = const Color(0xFF10B981);
    Color statusBg = const Color(0xFF132A22);
    IconData statusIcon = Icons.check_circle_rounded;
    String statusTitle = 'Payment Confirmed';
    String statusSubtitle = 'Your payment was verified by Brightside and settled securely via Chapa.';

    if (isPending) {
      statusColor = AppColors.accent;
      statusBg = const Color(0xFF2E2416);
      statusIcon = Icons.access_time_rounded;
      statusTitle = 'Payment Processing';
      statusSubtitle = 'Your payment was submitted to your bank/telebirr and is awaiting final confirmation.';
    } else if (isFailed) {
      statusColor = const Color(0xFFEF4444);
      statusBg = const Color(0xFF2E1717);
      statusIcon = Icons.error_outline_rounded;
      statusTitle = 'Payment Failed';
      statusSubtitle = _currentVerification.message.isNotEmpty
          ? _currentVerification.message
          : 'The transaction could not be verified by Chapa. Please try again.';
    } else if (status == PaymentStatus.cancelled) {
      statusColor = textMuted;
      statusBg = isDark ? const Color(0xFF232A31) : const Color(0xFFE2E8F0);
      statusIcon = Icons.cancel_outlined;
      statusTitle = 'Payment Cancelled';
      statusSubtitle = 'The checkout session was cancelled. No funds were debited from your account.';
    }

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        child: Column(
          children: [
            // Static Top Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Payment Status',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Summary Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // Status Hero Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: statusBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: statusColor.withValues(alpha: 0.5), width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Icon(statusIcon, size: 40, color: statusColor),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          statusTitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          statusSubtitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: textMuted,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: statusColor.withValues(alpha: 0.4), width: 1.2),
                          ),
                          child: Text(
                            '${_formatThousands(_currentVerification.amount.toInt())} ${_currentVerification.currency}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Receipt & Transaction Metadata Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transaction Details',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textPrim,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_currentVerification.invoiceNumber != null &&
                            _currentVerification.invoiceNumber!.isNotEmpty)
                          _buildDetailRow('Invoice Number', '#${_currentVerification.invoiceNumber}', textPrim, textMuted),
                        _buildDetailRow('Transaction Ref', _currentVerification.txRef, textPrim, textMuted),
                        if (_currentVerification.receiptNumber != null &&
                            _currentVerification.receiptNumber!.isNotEmpty)
                          _buildDetailRow('Receipt Number', _currentVerification.receiptNumber!, textPrim, textMuted),
                        _buildDetailRow('Payment Rail', _currentVerification.paymentMethod, textPrim, textMuted),
                        _buildDetailRow(
                          'Date & Time',
                          _currentVerification.paidAt != null
                              ? '${_currentVerification.paidAt!.day}/${_currentVerification.paidAt!.month}/${_currentVerification.paidAt!.year} ${_formatTime(_currentVerification.paidAt!)}'
                              : 'Pending settlement',
                          textPrim,
                          textMuted,
                        ),
                        _buildDetailRow('Status', statusTitle.toUpperCase(), statusColor, textMuted, isBoldValue: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Security Assurance Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF161E1A) : const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3), width: 1.1),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 20, color: Color(0xFF10B981)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Authenticated server-to-server with Chapa. Bank reference safely recorded.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Action Buttons
                  if (isPending && widget.onRefreshStatus != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _isRefreshing ? null : _handleRefresh,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.accentInk,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          icon: _isRefreshing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentInk),
                                )
                              : const Icon(Icons.refresh_rounded, size: 20),
                          label: Text(
                            _isRefreshing ? 'Checking Bank Settlement...' : 'Refresh Payment Status',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSuccess ? AppColors.accent : surfaceCol,
                        foregroundColor: isSuccess ? AppColors.accentInk : textPrim,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: isSuccess ? AppColors.accent : borderCol, width: 1.2),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isSuccess ? 'Back to Billing' : 'Return to Billing Hub',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valColor, Color labelColor, {bool isBoldValue = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: isBoldValue ? FontWeight.w800 : FontWeight.w600,
                color: valColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  static String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}

