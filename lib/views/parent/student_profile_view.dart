import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../avatar_picker_dialog.dart';

class StudentProfileView extends StatefulWidget {
  const StudentProfileView({super.key});

  @override
  State<StudentProfileView> createState() => _StudentProfileViewState();
}

class _StudentProfileViewState extends State<StudentProfileView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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

    if (!appState.hasChild) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Child Overview',
            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.favorite_rounded, color: AppColors.accent, size: 36),
                ),
                const SizedBox(height: 18),
                Text(
                  appState.translate('No Active Therapy Record', 'ምንም ንቁ የቴራፒ መረጃ አልተገኘም'),
                  style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800, color: textPrim),
                ),
                const SizedBox(height: 8),
                Text(
                  appState.translate(
                    'Contact BrightSide reception to connect your child\'s profile.',
                    'የልጅዎን መረጃ ለማገናኘት የብራይትሳይድ አስተናጋጆችን ያነጋግሩ።',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => appState.loadParentData(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                    appState.translate('Refresh Connection', 'እንደገና አድስ'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final child = appState.selectedStudent;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              child.name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${child.code} • ${child.registrationInfo.enrollmentStatus}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: textMuted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Privacy Avatar',
            onPressed: () => AvatarPickerDialog.show(context, child),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.accent,
          unselectedLabelColor: textMuted,
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5),
          tabs: const [
            Tab(text: 'Clinical Dossier', icon: Icon(Icons.medical_information_outlined, size: 18)),
            Tab(text: 'Registration Info', icon: Icon(Icons.app_registration_outlined, size: 18)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: Student Detailed Clinical Dossier
          _buildClinicalDossierTab(context, child, isDark, surfaceCol, surfaceSubtle, borderCol, textPrim, textMuted),

          // TAB 2: Student Registration Info
          _buildRegistrationInfoTab(context, child, isDark, surfaceCol, surfaceSubtle, borderCol, textPrim, textMuted),
        ],
      ),
    );
  }

  // --- TAB 1: Clinical Dossier ---
  Widget _buildClinicalDossierTab(
    BuildContext context,
    dynamic child,
    bool isDark,
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Profile Hero Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderCol),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => AvatarPickerDialog.show(context, child),
                child: Stack(
                  children: [
                    AvatarBadge(avatar: child.avatar, size: 56),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, size: 10, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: textPrim,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'DOB: ${child.dob} (${child.age}) • ${child.gender}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        child.supportLevel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Diagnosis & Clinical Focus
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology, color: Color(0xFF0284C7), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Clinical Diagnosis & Focus',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDossierRow('Primary Diagnosis', child.primaryDiagnosis, textMuted, textPrim),
              const SizedBox(height: 8),
              _buildDossierRow('Secondary Focus', child.secondaryDiagnosis, textMuted, textPrim),
              const SizedBox(height: 8),
              _buildDossierRow('Program Track', child.programName, textMuted, textPrim),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Medical Precautions & Allergies ⚠️ (High Visibility Alert)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2B1713) : const Color(0xFFFFF1F2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF43F5E).withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFFE11D48), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Medical Precautions & Allergies ⚠️',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFFFDA4AF) : const Color(0xFF9F1239),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'ALLERGIES:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFFF43F5E) : const Color(0xFFBE123C),
                ),
              ),
              const SizedBox(height: 4),
              ...child.allergies.map<Widget>((allergy) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.fiber_manual_record, size: 8, color: Color(0xFFE11D48)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            allergy,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFFFECDD3) : const Color(0xFF881337),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 10),
              Text(
                'CLINICAL PRECAUTIONS:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFFF43F5E) : const Color(0xFFBE123C),
                ),
              ),
              const SizedBox(height: 4),
              ...child.medicalPrecautions.map<Widget>((prec) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.fiber_manual_record, size: 8, color: Color(0xFFE11D48)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            prec,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: isDark ? const Color(0xFFFECDD3) : const Color(0xFF881337),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Sensory Profile & Accommodations
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.hearing_outlined, color: Color(0xFF8B5CF6), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Sensory Profile & Calming Strategies',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...child.sensoryProfile.map<Widget>((sp) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF8B5CF6)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            sp,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              height: 1.4,
                              color: textPrim,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Reinforcers & Preferences
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.star_outline_rounded, color: AppColors.accentDark, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Reinforcers & Preferred Items',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: child.reinforcers.map<Widget>((r) {
                  return Chip(
                    backgroundColor: AppColors.accent.withValues(alpha: 0.12),
                    side: BorderSide(color: AppColors.accent.withValues(alpha: 0.3)),
                    label: Text(
                      r,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentDark,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // --- TAB 2: Student Registration Info ---
  Widget _buildRegistrationInfoTab(
    BuildContext context,
    dynamic child,
    bool isDark,
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    final reg = child.registrationInfo;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Enrollment Status Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Enrollment Status',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      reg.enrollmentStatus,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDossierRow('Student Code', reg.studentCode, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Registration Date', reg.enrollmentDate, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Active Care Plan', reg.carePlanCycle, textMuted, textPrim),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Assigned Care Team
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.supervised_user_circle_outlined, color: AppColors.accentDark, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Assigned Care Team',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Contacting ${reg.leadTherapist}...'),
                          backgroundColor: AppColors.accentDark,
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline, size: 14),
                    label: const Text('Message Team'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accentDark,
                      textStyle: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildDossierRow('Lead Primary Therapist', reg.leadTherapist, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Supervising BCBA Director', reg.supervisingDirector, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Clinic Room / Suite', reg.room, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Prescribed Frequency', reg.weeklyFrequency, textMuted, textPrim),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Parent & Emergency Contacts
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.contact_phone_outlined, color: Color(0xFF0284C7), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Parent & Emergency Contacts',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildDossierRow('Primary Guardian', '${reg.primaryParentName} (${reg.parentRelationship})', textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Primary Phone', reg.parentPhone, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Primary Email', reg.parentEmail, textMuted, textPrim),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),
              _buildDossierRow('Emergency Contact', reg.emergencyContactName, textMuted, textPrim),
              const SizedBox(height: 10),
              _buildDossierRow('Emergency Phone', reg.emergencyContactPhone, textMuted, textPrim),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Consent & Legal Authorizations
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceCol,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF10B981), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Consents & Authorizations',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildConsentItem('Therapy Care Services Agreement', reg.consentFormSigned, textPrim),
              const SizedBox(height: 10),
              _buildConsentItem('Emergency Medical Release Form', reg.medicalReleaseSigned, textPrim),
              const SizedBox(height: 10),
              _buildConsentItem('Photography & Media Consent (Privacy Avatar)', reg.photoConsent, textPrim),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildDossierRow(String label, String value, Color labelColor, Color valueColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConsentItem(String label, bool isSigned, Color textPrim) {
    return Row(
      children: [
        Icon(
          isSigned ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 18,
          color: isSigned ? const Color(0xFF10B981) : Colors.grey,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: textPrim,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: isSigned ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            isSigned ? 'Signed' : 'Declined',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isSigned ? const Color(0xFF15803D) : Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }
}
