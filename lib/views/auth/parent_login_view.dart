import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/config/api_config.dart';
import '../../core/network/api_result.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../main_shell.dart';
import '../../services/api_service.dart';
import '../../services/biometric_service.dart';
import '../../services/secure_storage_service.dart';

class ParentLoginView extends StatefulWidget {
  const ParentLoginView({super.key});

  @override
  State<ParentLoginView> createState() => _ParentLoginViewState();
}

class _ParentLoginViewState extends State<ParentLoginView> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _canUseBiometricUnlock = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricStatus();
  }

  Future<void> _checkBiometricStatus() async {
    final hasActiveBio = await BiometricService().isBiometricUnlockActive();
    final token = await SecureStorageService().getAuthToken();
    if (mounted && hasActiveBio && token != null && token.isNotEmpty) {
      setState(() => _canUseBiometricUnlock = true);
    }
  }

  Future<void> _unlockWithBiometrics() async {
    final success = await BiometricService().authenticate(
      localizedReason: 'Unlock Brightside Parent to view your family space.',
    );
    if (success && mounted) {
      setState(() => _isLoading = true);
      final appState = Provider.of<AppState>(context, listen: false);
      final restored = await appState.restoreSession();
      if (mounted) setState(() => _isLoading = false);

      if (restored && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please sign in with your credentials.'),
            backgroundColor: Color(0xFFBE123C),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showAuthErrorSnackBar(AppState appState, String fallback) {
    final isConnectionFailure = appState.networkState == NetworkState.noInternet ||
        appState.networkState == NetworkState.timeout ||
        appState.networkState == NetworkState.serverUnavailable;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(appState.apiError ?? fallback),
        backgroundColor: const Color(0xFFBE123C),
        action: isConnectionFailure
            ? SnackBarAction(
                label: 'Server',
                textColor: Colors.white,
                onPressed: _showServerSettingsDialog,
              )
            : null,
      ),
    );
  }

  Future<void> _showServerSettingsDialog() async {
    final controller = TextEditingController(
      text: ApiConfig.hasCustomBaseUrl ? ApiConfig.baseUrl : '',
    );
    String? statusText;
    bool statusOk = false;
    bool isTesting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Brightside Server Connection',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active URL: ${ApiConfig.baseUrl}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Default: ${ApiConfig.defaultBaseUrl}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: 'Custom Server URL (optional)',
                        hintText: ApiConfig.defaultBaseUrl,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    if (statusText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        statusText!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusOk ? const Color(0xFF15803D) : const Color(0xFFBE123C),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isTesting
                      ? null
                      : () async {
                          await ApiConfig.saveRuntimeBaseUrl(null);
                          controller.clear();
                          setDialogState(() {
                            statusOk = true;
                            statusText = 'Reset to ${ApiConfig.baseUrl}';
                          });
                        },
                  child: const Text('Reset Default'),
                ),
                TextButton(
                  onPressed: isTesting
                      ? null
                      : () async {
                          setDialogState(() {
                            isTesting = true;
                            statusText = 'Testing connection...';
                            statusOk = false;
                          });
                          final previous = ApiConfig.hasCustomBaseUrl ? ApiConfig.baseUrl : null;
                          final input = controller.text.trim();
                          if (input.isNotEmpty) {
                            ApiConfig.setRuntimeBaseUrl(ApiConfig.normalizeBaseUrl(input));
                          }
                          final res = await ApiService().checkHealth();
                          if (input.isNotEmpty && previous != null) {
                            ApiConfig.setRuntimeBaseUrl(previous);
                          } else if (input.isNotEmpty) {
                            ApiConfig.setRuntimeBaseUrl(null);
                          }
                          setDialogState(() {
                            isTesting = false;
                            if (res.isSuccess) {
                              statusOk = true;
                              final db = res.data?['database'] ?? 'ok';
                              statusText = 'Connected (database: $db)';
                            } else {
                              statusOk = false;
                              statusText = res.errorMessage ?? 'Connection failed';
                            }
                          });
                        },
                  child: Text(isTesting ? 'Testing...' : 'Test'),
                ),
                ElevatedButton(
                  onPressed: isTesting
                      ? null
                      : () async {
                          final input = controller.text.trim();
                          await ApiConfig.saveRuntimeBaseUrl(input.isEmpty ? null : input);
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }

  void _submitLogin() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text.trim();

    if (identifier.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email or phone and password.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final appState = Provider.of<AppState>(context, listen: false);
    final success = await appState.login(identifier, password);

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      } else {
        _showAuthErrorSnackBar(
          appState,
          'Unable to connect to clinic server. Please check your credentials.',
        );
      }
    }
  }

  void _quickDemoLogin() async {
    setState(() => _isLoading = true);
    final appState = Provider.of<AppState>(context, listen: false);
    final success = await appState.quickDemoLogin();
    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      } else {
        _showAuthErrorSnackBar(appState, 'Unable to connect to clinic server.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top bar: Server settings & language switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: _showServerSettingsDialog,
                        tooltip: 'Server Connection (${ApiConfig.baseUrl})',
                        icon: Icon(Icons.dns_outlined, size: 18, color: textMuted),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 4),
                      OutlinedButton.icon(
                        onPressed: () {
                          final next = appState.language == AppLanguage.english
                              ? AppLanguage.amharic
                              : AppLanguage.english;
                          appState.setLanguage(next);
                        },
                        icon: const Icon(Icons.translate, size: 14),
                        label: Text(
                          appState.language == AppLanguage.english ? 'አማርኛ' : 'English',
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.accentDark,
                          side: BorderSide(color: borderCol),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Official Brand Emblem (3D Isometric Cube Logo)
                  Container(
                    width: 84,
                    height: 84,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderCol, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 42),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Brightside Educational Center',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Parent & Family Care Companion',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textMuted,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Form Container Card
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderCol, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sign In to Your Child\'s Portal',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrim,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Identifier
                        Text(
                          'Email or Phone Number',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _identifierController,
                          style: GoogleFonts.plusJakartaSans(fontSize: 13.5, color: textPrim),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.person_outline, size: 18, color: AppColors.accentDark),
                            hintText: 'e.g. parent@example.com or 09...',
                            filled: true,
                            fillColor: surfaceSubtle,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderCol)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderCol)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accentDark, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Password
                        Text(
                          'Password',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: GoogleFonts.plusJakartaSans(fontSize: 13.5, color: textPrim),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppColors.accentDark),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, size: 18, color: textMuted),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            hintText: 'Enter account password',
                            filled: true,
                            fillColor: surfaceSubtle,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderCol)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderCol)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accentDark, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text(
                                    'Sign In',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        if (_canUseBiometricUnlock) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _isLoading ? null : _unlockWithBiometrics,
                              icon: const Icon(Icons.fingerprint_rounded, size: 22, color: AppColors.accentDark),
                              label: Text(
                                'Unlock with Biometrics',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentDark,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.accentDark, width: 1.2),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),

                        // Quick Demo Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _quickDemoLogin,
                            icon: const Icon(Icons.bolt, size: 18, color: AppColors.accentDark),
                            label: Text(
                              '⚡ One-Tap Parent Demo Login',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accentDark,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.accentDark, width: 1.2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Privacy Compliance Notice
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shield_outlined, size: 14, color: Color(0xFF15803D)),
                      const SizedBox(width: 6),
                      Text(
                        'Secure institutional encryption & student privacy safeguards',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

