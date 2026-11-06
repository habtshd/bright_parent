import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'secure_storage_service.dart';

/// Optional Biometric Authentication Service.
///
/// Provides fingerprint / face recognition unlocking for Brightside Parent
/// with device passcode/PIN fallback.
class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  /// Checks if the device has biometric hardware and enrolled biometrics
  Future<bool> canCheckBiometrics() async {
    try {
      final isDeviceSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return isDeviceSupported && canCheck;
    } on PlatformException catch (e) {
      debugPrint('[BiometricService] Platform exception checking biometrics: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Lists available biometric hardware types (e.g. fingerprint, face)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return const [];
    }
  }

  /// Authenticates user using biometrics or secure device fallback (PIN / pattern)
  Future<bool> authenticate({
    String localizedReason = 'Unlock Brightside Parent to view your family space.',
  }) async {
    try {
      final canAuth = await canCheckBiometrics();
      if (!canAuth) return false;

      return await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: false, // Fallback to PIN / Passcode if biometric fails
        persistAcrossBackgrounding: true,
      );
    } on PlatformException catch (e) {
      debugPrint('[BiometricService] Authentication exception: ${e.code}');
      return false;
    } catch (e) {
      debugPrint('[BiometricService] Unexpected error: $e');
      return false;
    }
  }

  /// Whether biometric unlock is both supported and enabled by user in settings
  Future<bool> isBiometricUnlockActive() async {
    final enabledInSettings = await SecureStorageService().isBiometricsEnabled();
    if (!enabledInSettings) return false;
    return await canCheckBiometrics();
  }
}
