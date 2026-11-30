import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../auth/data/auth_repository.dart';
import '../../trust/data/trust_repository.dart';

class VerifyPendingScreen extends ConsumerStatefulWidget {
  const VerifyPendingScreen({super.key});

  @override
  ConsumerState<VerifyPendingScreen> createState() =>
      _VerifyPendingScreenState();
}

class _VerifyPendingScreenState extends ConsumerState<VerifyPendingScreen> {
  final _picker = ImagePicker();
  List<UserPhotoItem> _photos = const [];
  bool _verified = false;
  String? _kycStatus;
  bool _busy = false;
  String? _statusNote;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(trustRepositoryProvider);
      final results = await Future.wait([
        repo.myPhotos(),
        repo.isVerified(),
        repo.latestKycStatus(),
      ]);
      if (!mounted) return;
      setState(() {
        _photos = results[0] as List<UserPhotoItem>;
        _verified = results[1] as bool;
        _kycStatus = results[2] as String?;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = formatAppError(e));
    }
  }

  Future<void> _takeSelfie({ImageSource source = ImageSource.camera}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final status = await ref.read(trustRepositoryProvider).submitSelfie(bytes);
      await _load();
      setState(() {
        _statusNote = status == 'verified'
            ? 'Selfie verified!'
            : 'Selfie submitted for review. You can keep using Coople while we verify.';
      });
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAndUploadPhoto(int slot) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await ref
          .read(trustRepositoryProvider)
          .uploadPhoto(bytes: bytes, position: slot);
      setState(() => _statusNote = 'Uploaded photo $slot to private storage.');
      await _load();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startKyc() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final status = await ref.read(trustRepositoryProvider).startKycSession();
      await _load();
      setState(() {
        _statusNote = status == 'verified'
            ? 'Selfie & ID verified.'
            : 'KYC session started ($status).';
      });
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CoopleProgressBars(activeStep: 4, totalSteps: 4),
                    const SizedBox(height: 16),
                    const Text(
                      'Step 4 of 4',
                      style: TextStyle(fontSize: 12, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Verify it's really you",
                      style: theme.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Every Coople meetup has equal men and women. Verification keeps that fair and keeps everyone safe.',
                      style: TextStyle(
                        fontSize: 14,
                        color: CoopleColors.subtext,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'PHOTOS (3–6 · PRIVATE UNTIL VENUE)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CoopleColors.muted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 6,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.88,
                      ),
                      itemBuilder: (context, index) {
                        final slot = index + 1;
                        final existing = _photos
                            .where((p) => p.position == slot)
                            .toList();
                        final hasPhoto = existing.isNotEmpty;
                        return InkWell(
                          key: Key('photo_slot_$slot'),
                          onTap: _busy ? null : () => _pickAndUploadPhoto(slot),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            decoration: BoxDecoration(
                              color: hasPhoto
                                  ? CoopleColors.selectedBg
                                  : CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: hasPhoto
                                    ? CoopleColors.green
                                    : CoopleColors.border,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CoopleIcon(
                                  svgPath: hasPhoto
                                      ? CoopleSvgPaths.check
                                      : CoopleSvgPaths.plus,
                                  size: 20,
                                  color: hasPhoto
                                      ? CoopleColors.green
                                      : CoopleColors.muted,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hasPhoto ? 'Photo $slot' : 'Add $slot',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: CoopleColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const _VerifyRow(
                      title: 'Phone number',
                      subtitle: 'Verified with OTP',
                      iconPath: CoopleSvgPaths.check,
                      iconBg: CoopleColors.greenBg,
                      iconColor: CoopleColors.green,
                      highlight: false,
                    ),
                    const SizedBox(height: 10),
                    _VerifyRow(
                      title: 'Live selfie & ID check',
                      subtitle: _verified
                          ? 'Verified (age 18+ & gender locked)'
                          : _kycStatus == 'pending'
                              ? 'Selfie submitted · Under review'
                              : 'Take a quick front-camera selfie to verify.',
                      iconPath: _verified
                          ? CoopleSvgPaths.check
                          : CoopleSvgPaths.lock,
                      iconBg: _verified
                          ? CoopleColors.greenBg
                          : CoopleColors.border,
                      iconColor:
                          _verified ? CoopleColors.green : CoopleColors.peach,
                      highlight: !_verified,
                    ),
                    if (!_verified) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              key: const Key('verify_take_selfie_btn'),
                              onPressed: _busy
                                  ? null
                                  : () async {
                                      await context.push('/verify/selfie');
                                      if (mounted) await _load();
                                    },
                              icon: const Icon(Icons.camera_alt_outlined, size: 18),
                              label: const Text('Take live selfie'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CoopleColors.pink,
                                foregroundColor: CoopleColors.bg,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => _takeSelfie(source: ImageSource.gallery),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CoopleColors.text,
                              side: const BorderSide(color: CoopleColors.border),
                              minimumSize: const Size(0, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Gallery'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: CoopleColors.surfaceLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CoopleColors.border),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CoopleIcon(
                            svgPath: CoopleSvgPaths.lock,
                            size: 20,
                            color: CoopleColors.lavender,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'We keep only the result (verified, age, gender). Your ID number and photo are never stored or shown. Gender is locked after this step.',
                              style: TextStyle(
                                fontSize: 13,
                                color: CoopleColors.subtext,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_statusNote != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _statusNote!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CoopleColors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      CoopleErrorBanner(message: _error!),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CooplePrimaryButton(
                    key: const Key('verify_primary_btn'),
                    label: _verified ? 'Go to Home' : 'Start selfie check',
                    loading: _busy,
                    onPressed:
                        _verified ? () => context.go('/home') : _startKyc,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => context.go('/home'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          foregroundColor: CoopleColors.peach,
                        ),
                        child: const Text('Home'),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () async {
                          await ref.read(authRepositoryProvider).signOut();
                          if (context.mounted) context.go('/login');
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          foregroundColor: CoopleColors.muted,
                        ),
                        child: const Text('Sign out'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerifyRow extends StatelessWidget {
  const _VerifyRow({
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.iconBg,
    required this.iconColor,
    required this.highlight,
  });

  final String title;
  final String subtitle;
  final String iconPath;
  final Color iconBg;
  final Color iconColor;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? CoopleColors.selectedBg : CoopleColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? CoopleColors.pink : CoopleColors.border,
          width: highlight ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: CoopleIcon(
              svgPath: iconPath,
              size: 20,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: CoopleColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoopleColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
