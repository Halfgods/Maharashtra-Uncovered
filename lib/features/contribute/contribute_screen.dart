import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/data/user_profile.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:maharashtra_uncovered/features/contributions/contributions_screen.dart';
import 'package:material_ui/material_ui.dart';

const _maxUploadBytes = 10 * 1024 * 1024;

class ContributeScreen extends StatefulWidget {
  const ContributeScreen({super.key, this.client, this.placesLoader});

  final ApiClient? client;
  final Future<List<HeritagePlace>> Function()? placesLoader;

  @override
  State<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends State<ContributeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _textController = TextEditingController();
  final _picker = ImagePicker();

  List<HeritagePlace> _sites = const [];
  bool _sitesLoading = true;
  HeritagePlace? _site;
  XFile? _media;
  Uint8List? _previewBytes;
  bool _pickingMedia = false;
  String? _mediaError;
  bool _submitting = false;
  double? _uploadProgress;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _nameController.text = UserProfile.instance.username;
    _loadSites();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadSites() async {
    try {
      final loader = widget.placesLoader;
      final sites = loader != null
          ? await loader()
          : await HeritageRepository.instance.sites();
      if (!mounted) return;
      setState(() {
        _sites = sites;
        _sitesLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _sitesLoading = false);
    }
  }

  Future<void> _pickSite() async {
    if (_sitesLoading) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Loading heritage sites…')),
        );
      return;
    }
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.creamSoft,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SitePickerSheet(sites: _sites),
    );
    if (result == null) return;
    if (result == 'none') {
      setState(() => _site = null);
    } else if (result is HeritagePlace) {
      setState(() => _site = result);
    }
  }

  Future<void> _showMediaSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.creamSoft,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add your media', style: AppText.heading(size: 20)),
              const SizedBox(height: 4),
              Text(
                'A clear photo or a short video works best.',
                style: AppText.body(size: 12.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              _MediaOption(
                icon: Icons.photo_library_outlined,
                title: 'Choose a photo',
                subtitle: 'Pick from your gallery (compressed automatically)',
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              _MediaOption(
                icon: Icons.photo_camera_outlined,
                title: 'Take a photo',
                subtitle: 'Capture the heritage site right now',
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              _MediaOption(
                icon: Icons.videocam_outlined,
                title: 'Choose a video',
                subtitle: 'Up to 30 seconds, max 10 MB',
                onTap: () {
                  Navigator.of(context).pop();
                  _pickVideo();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_pickingMedia) return;
    setState(() {
      _pickingMedia = true;
      _mediaError = null;
    });
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
      );
      if (file == null) return;
      final length = await file.length();
      final bytes = await file.readAsBytes();
      if (length > _maxUploadBytes || bytes.length > _maxUploadBytes) {
        if (!mounted) return;
        setState(() {
          _mediaError =
              'That photo is larger than 10 MB. Pick a smaller image.';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _media = file;
        _previewBytes = bytes;
        _mediaError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mediaError = 'Could not open the camera or gallery on this device.';
      });
    } finally {
      if (mounted) setState(() => _pickingMedia = false);
    }
  }

  Future<void> _pickVideo() async {
    if (_pickingMedia) return;
    setState(() {
      _pickingMedia = true;
      _mediaError = null;
    });
    try {
      final file = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 30),
      );
      if (file == null) return;
      final length = await file.length();
      if (length > _maxUploadBytes) {
        if (!mounted) return;
        setState(() {
          _mediaError =
              'That video is larger than 10 MB. Choose a shorter clip.';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _media = file;
        _previewBytes = null;
        _mediaError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mediaError = 'Could not open the gallery on this device.';
      });
    } finally {
      if (mounted) setState(() => _pickingMedia = false);
    }
  }

  void _removeMedia() {
    setState(() {
      _media = null;
      _previewBytes = null;
      _mediaError = null;
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    if (_media == null) {
      setState(() => _mediaError = 'Add a photo or video of the site.');
    }
    if (!formOk || _media == null) return;

    setState(() {
      _submitting = true;
      _uploadProgress = null;
      _submitError = null;
    });
    try {
      if (!UserProfile.instance.hasUsername) {
        await UserProfile.instance.setUsername(_nameController.text.trim());
      }
      final bytes = await _media!.readAsBytes();
      if (bytes.length > _maxUploadBytes) {
        throw ApiException(
          'Your file is larger than 10 MB. Please choose a smaller one.',
          statusCode: 422,
        );
      }
      final api = widget.client ?? ApiClient.instance;
      await api.submitContribution(
        contributorName: _nameController.text.trim(),
        contributorEmail: _emailController.text.trim(),
        text: _textController.text.trim(),
        fileName: _media!.name,
        fileBytes: bytes,
        siteId: _site?.id,
        siteName: _site?.name,
        onProgress: (sent, total) {
          if (!mounted || total <= 0) return;
          final progress = (sent / total).clamp(0.0, 1.0);
          if (progress == _uploadProgress) return;
          setState(() => _uploadProgress = progress);
        },
      );
      HeritageRepository.instance.invalidateContributions();
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _textController.clear();
      setState(() {
        _site = null;
        _media = null;
        _previewBytes = null;
        _mediaError = null;
        _submitting = false;
        _uploadProgress = null;
      });
      await _showSuccess();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _uploadProgress = null;
      });
      await _showRejection(error);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _uploadProgress = null;
        _submitError =
            'Could not reach the server. Check your connection and try again.';
      });
    }
  }

  Future<void> _showSuccess() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: Color(0x1F3F8F5B),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_rounded,
            color: AppColors.green,
            size: 32,
          ),
        ),
        title: const Text('Thank you for sharing!'),
        content: const Text(
          'Your story passed AI verification and is now live in Visitor Voices.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ContributionsScreen(),
                ),
              );
            },
            child: const Text('View feed'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRejection(ApiException error) async {
    final reasons = _describeRejection(error);
    final isValidation =
        error.payload is Map &&
        (error.payload as Map)['detail'] is List &&
        ((error.payload as Map)['detail'] as List).isNotEmpty &&
        ((error.payload as Map)['detail'] as List).first is Map &&
        ((error.payload as Map)['detail'] as List).first['loc'] != null;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: Color(0x1FB3261E),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFB3261E),
            size: 32,
          ),
        ),
        title: Text(
          isValidation ? 'Please check your details' : 'Could not publish yet',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final reason in reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: Icon(
                        Icons.circle,
                        size: 5,
                        color: AppColors.maroon,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        reason,
                        style: AppText.body(
                          size: 13,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (!isValidation) ...[
              const SizedBox(height: 4),
              Text(
                'Nothing was published. You can edit your entry and try again.',
                style: AppText.body(size: 12, color: AppColors.textMuted),
              ),
            ],
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Edit & try again'),
          ),
        ],
      ),
    );
  }

  List<String> _describeRejection(ApiException error) {
    final payload = error.payload;
    Object? detail = payload is Map ? payload['detail'] : payload;
    if (detail == null && payload is Map && payload['checks'] is Map) {
      detail = payload;
    }
    final reasons = <String>[];

    void addCheckList(Object? failed) {
      if (failed is List) {
        for (final item in failed) {
          if (item is String && item.trim().isNotEmpty) {
            reasons.add(_friendlyCheck(item));
          } else if (item is Map) {
            final text = item['reason'] ?? item['msg'] ?? item['message'];
            if (text is String && text.trim().isNotEmpty) {
              reasons.add(text);
            }
          }
        }
      }
    }

    if (detail is String && detail.trim().isNotEmpty) {
      reasons.add(detail);
    } else if (detail is List) {
      for (final item in detail) {
        if (item is String && item.trim().isNotEmpty) {
          reasons.add(item);
        } else if (item is Map) {
          final msg = item['msg'];
          final loc = item['loc'];
          if (msg is String) {
            if (loc is List && loc.isNotEmpty) {
              final field = loc.last.toString();
              final label = _fieldLabels[field];
              reasons.add(label == null ? msg : '$label: $msg');
            } else {
              reasons.add(msg);
            }
          }
        }
      }
    } else if (detail is Map) {
      final checks = detail['checks'];
      final failed =
          detail['failed'] ?? (checks is Map ? checks['failed'] : null);
      addCheckList(failed);
      for (final key in ['reason', 'message', 'msg']) {
        final value = detail[key];
        if (value is String && value.trim().isNotEmpty) reasons.add(value);
      }
      final nested = detail['detail'];
      if (reasons.isEmpty && nested != null) {
        if (nested is String && nested.isNotEmpty) {
          reasons.add(nested);
        } else if (nested is List) {
          for (final item in nested) {
            if (item is Map && item['msg'] is String) {
              reasons.add(item['msg'] as String);
            }
          }
        }
      }
    }
    if (reasons.isEmpty) {
      reasons.add(
        error.message.trim().isNotEmpty
            ? error.message
            : 'The submission could not be verified. Please try again.',
      );
    }
    return reasons.toSet().toList();
  }

  static const _fieldLabels = {
    'contributor_name': 'Name',
    'contributor_email': 'Email',
    'text': 'Your story',
    'file': 'Photo or video',
    'site_id': 'Heritage site',
    'site_name': 'Heritage site',
  };

  String _friendlyCheck(String check) {
    final normalized = check.toLowerCase();
    if (normalized.contains('blur')) {
      return 'The photo is too blurry. Please upload a sharper image.';
    }
    if (normalized.contains('resolution')) {
      return 'The image resolution is too low. Choose a clearer photo.';
    }
    if (normalized.contains('place') || normalized.contains('vision')) {
      return 'We could not confirm this media was taken at the selected site.';
    }
    if (normalized.contains('vulgar') || normalized.contains('abuse')) {
      return 'The content contains language or imagery that is not allowed.';
    }
    if (normalized.contains('text')) {
      return 'Your description does not seem relevant to this heritage site.';
    }
    if (normalized.contains('experience')) {
      return 'Please add a little more detail about your visit.';
    }
    return check.replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFBF3EB), AppColors.background],
            stops: [0, 0.35],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: SizedBox(
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CircleIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          background: AppColors.surface,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 56),
                        child: Text(
                          'Contribute',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.heading(
                            size: 22,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _IntroBanner(),
                        const SizedBox(height: 18),
                        _SectionCard(
                          title: 'About you',
                          icon: Icons.person_outline_rounded,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: _fieldDecoration(
                                  hint: 'Your name',
                                  icon: Icons.badge_outlined,
                                ),
                                validator: (value) =>
                                    (value == null || value.trim().isEmpty)
                                    ? 'Please enter your name.'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: _fieldDecoration(
                                  hint: 'Email address',
                                  icon: Icons.mail_outline_rounded,
                                ),
                                validator: (value) {
                                  final email = value?.trim() ?? '';
                                  if (email.isEmpty) {
                                    return 'Please enter your email.';
                                  }
                                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch(email)) {
                                    return 'Enter a valid email address.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 12,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      'Used only to contact you about this submission — never shown publicly.',
                                      style: AppText.body(
                                        size: 10.5,
                                        color: AppColors.textMuted,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'Heritage site',
                          icon: Icons.place_outlined,
                          trailing: _site != null
                              ? TextButton(
                                  onPressed: () => setState(() => _site = null),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 30),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    textStyle: AppText.body(
                                      size: 12,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  child: const Text('Clear'),
                                )
                              : null,
                          child: _SiteSelector(
                            site: _site,
                            loading: _sitesLoading,
                            onTap: _pickSite,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'Your experience',
                          icon: Icons.edit_note_rounded,
                          child: TextFormField(
                            controller: _textController,
                            minLines: 4,
                            maxLines: 6,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: _fieldDecoration(
                              hint: 'What did you see, feel or learn here? Share a memory or a detail about the place...',
                            ),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                ? 'Please share your experience.'
                                : null,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'Photo or video',
                          icon: Icons.add_photo_alternate_outlined,
                          child: _MediaPicker(
                            media: _media,
                            previewBytes: _previewBytes,
                            picking: _pickingMedia,
                            error: _mediaError,
                            onPick: _showMediaSheet,
                            onRemove: _removeMedia,
                          ),
                        ),
                        if (_submitError != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0x14B3261E),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0x33B3261E),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.wifi_off_rounded,
                                  size: 18,
                                  color: Color(0xFF8C1D18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _submitError!,
                                    style: AppText.body(
                                      size: 12.5,
                                      color: const Color(0xFF8C1D18),
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _submit,
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 30),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    textStyle: AppText.body(
                                      size: 12,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 13,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Every submission is automatically checked for clarity, place match and safety before publishing.',
                                style: AppText.body(
                                  size: 11,
                                  color: AppColors.textMuted,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? _UploadProgress(progress: _uploadProgress)
                : const Text('Submit Contribution'),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    IconData? icon,
  }) => InputDecoration(
    hintText: hint,
    hintMaxLines: 3,
    prefixIcon: icon == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(left: 14, top: 2),
            child: Icon(icon, size: 19),
          ),
    prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 24),
    fillColor: AppColors.creamSoft,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.maroon, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFB3261E)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.5),
    ),
  );
}

class _IntroBanner extends StatelessWidget {
  const _IntroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8E9E2), Color(0xFFF1E6F2)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 26,
              color: Color(0xFF7A3B2E),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share a Story',
                  style: AppText.heading(size: 21, weight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  'Help us uncover more hidden stories of Maharashtra!',
                  style: AppText.body(
                    size: 12,
                    color: AppColors.textMuted,
                    height: 1.4,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D3D2B22),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.maroon),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _SiteSelector extends StatelessWidget {
  const _SiteSelector({
    required this.site,
    required this.loading,
    required this.onTap,
  });

  final HeritagePlace? site;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = site;
    return Material(
      color: AppColors.creamSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              if (selected != null)
                PlaceImage(
                  selected.image,
                  width: 46,
                  height: 46,
                  borderRadius: BorderRadius.circular(10),
                )
              else
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    loading
                        ? Icons.hourglass_top_rounded
                        : Icons.place_outlined,
                    size: 21,
                    color: AppColors.maroon,
                  ),
                ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected?.name ?? 'Select a heritage site',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w600,
                        color: selected == null
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selected == null
                          ? 'Optional, but helps verify your media'
                          : '${selected.category} • ${selected.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.maroon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaPicker extends StatelessWidget {
  const _MediaPicker({
    required this.media,
    required this.previewBytes,
    required this.picking,
    required this.error,
    required this.onPick,
    required this.onRemove,
  });

  final XFile? media;
  final Uint8List? previewBytes;
  final bool picking;
  final String? error;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final file = media;
    final isVideo =
        file != null &&
        (file.mimeType?.startsWith('video') == true ||
            RegExp(
              r'\.(mp4|mov|webm|mkv|avi)$',
              caseSensitive: false,
            ).hasMatch(file.name));
    final bytes = previewBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file == null)
          Material(
            color: AppColors.creamSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: error != null
                    ? const Color(0xFFB3261E)
                    : AppColors.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: picking ? null : onPick,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    if (picking)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.maroon,
                        ),
                      )
                    else
                      Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: AppColors.cream,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo_outlined,
                          size: 21,
                          color: AppColors.maroon,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      picking ? 'Opening picker…' : 'Add a photo or video',
                      style: AppText.body(size: 13.5, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'JPG, PNG, MP4 or MOV • Max 10 MB',
                      style: AppText.body(
                        size: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.creamSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isVideo)
                  Container(
                    height: 130,
                    color: const Color(0xFF2B211D),
                    child: const Center(
                      child: Icon(
                        Icons.videocam_rounded,
                        size: 42,
                        color: Colors.white70,
                      ),
                    ),
                  )
                else if (bytes != null)
                  SizedBox(
                    height: 160,
                    child: Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 130,
                        color: AppColors.cream,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.image_outlined,
                          size: 36,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  child: Row(
                    children: [
                      Icon(
                        isVideo
                            ? Icons.videocam_outlined
                            : Icons.image_outlined,
                        size: 18,
                        color: AppColors.maroon,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 12.5,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onPick,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: AppText.body(
                            size: 12,
                            weight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Replace'),
                      ),
                      IconButton(
                        tooltip: 'Remove media',
                        onPressed: onRemove,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 14,
                color: Color(0xFFB3261E),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  error!,
                  style: AppText.body(
                    size: 11.5,
                    color: const Color(0xFFB3261E),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SitePickerSheet extends StatefulWidget {
  const _SitePickerSheet({required this.sites});

  final List<HeritagePlace> sites;

  @override
  State<_SitePickerSheet> createState() => _SitePickerSheetState();
}

class _SitePickerSheetState extends State<_SitePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final site in widget.sites)
        if (query.isEmpty ||
            site.name.toLowerCase().contains(query) ||
            site.category.toLowerCase().contains(query))
          site,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Select a heritage site',
                    style: AppText.heading(size: 20),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: _fieldDecoration(
                hint: 'Search sites...',
                icon: Icons.search_rounded,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(
                Icons.not_listed_location_outlined,
                color: AppColors.maroon,
              ),
              title: Text(
                'No specific site',
                style: AppText.body(size: 14, weight: FontWeight.w600),
              ),
              onTap: () => Navigator.of(context).pop('none'),
            ),
            const Divider(),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                ),
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          'No matching heritage sites.',
                          textAlign: TextAlign.center,
                          style: AppText.body(
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final site = filtered[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            onTap: () => Navigator.of(context).pop(site),
                            leading: PlaceImage(
                              site.image,
                              width: 44,
                              height: 44,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            title: Text(
                              site.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 13.5,
                                weight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${site.category} • ${site.location}',
                              style: AppText.body(
                                size: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.maroon,
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaOption extends StatelessWidget {
  const _MediaOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.cream,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 19, color: AppColors.maroon),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.body(
                          size: 13.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: AppText.body(
                          size: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.maroon,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration({required String hint, IconData? icon}) =>
    InputDecoration(
      hintText: hint,
      hintMaxLines: 3,
      prefixIcon: icon == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 14, top: 2),
              child: Icon(icon, size: 19),
            ),
      prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 24),
      fillColor: AppColors.creamSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.maroon, width: 1.5),
      ),
    );

class _UploadProgress extends StatelessWidget {
  const _UploadProgress({this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) {
    final value = progress;
    final label = value != null && value < 1
        ? 'Uploading ${(value * 100).round()}%'
        : 'Verifying & submitting…';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: Colors.white,
            value: value != null && value < 1 ? value : null,
          ),
        ),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}
