import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import '../home/feed_repository.dart';
import '../home/home_repository.dart';
import '../rank/rank_model.dart';
import '../rank/rank_repository.dart';
import '../rank/rank_widgets.dart';
import 'photo_crop_screen.dart';
import 'profile_repository.dart';

enum _PhotoAction { camera, gallery, remove }

/// Uprava udaju profilu (jmeno, vaha, cele jmeno, fotka URL).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _weightController;
  late final TextEditingController _photoUrlController;
  RankSex? _sex;
  bool _loading = false;
  bool _uploadingPhoto = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _fullNameController = TextEditingController();
    _weightController = TextEditingController();
    _photoUrlController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _fullNameController.dispose();
    _weightController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _initControllers(ProfileData profile) {
    if (_initialized) return;
    _initialized = true;
    _usernameController.text = profile.username;
    _fullNameController.text = profile.fullName ?? '';
    _weightController.text = profile.bodyWeightKg != null
        ? '${profile.bodyWeightKg}'
        : '';
    _photoUrlController.text = profile.profilePhotoUrl ?? '';
    _sex = profile.sex;
  }

  /// Nabidka: vyfotit / vybrat z galerie / odstranit.
  Future<void> _changePhoto() async {
    if (_uploadingPhoto) return;
    final hasPhoto = _photoUrlController.text.trim().isNotEmpty;
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(sheetContext, _PhotoAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, _PhotoAction.gallery),
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.danger,
                ),
                title: const Text(
                  'Remove photo',
                  style: TextStyle(color: AppTheme.danger),
                ),
                onTap: () => Navigator.pop(sheetContext, _PhotoAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == _PhotoAction.remove) {
      setState(_photoUrlController.clear);
      return;
    }
    await _pickAndCrop(
      action == _PhotoAction.camera ? ImageSource.camera : ImageSource.gallery,
    );
  }

  Future<void> _pickAndCrop(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
    } catch (_) {
      _showMessage(
        source == ImageSource.camera
            ? 'Could not open the camera.'
            : 'Could not open your photos.',
      );
      return;
    }
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final cropped = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PhotoCropScreen(imageBytes: bytes),
      ),
    );
    if (cropped == null || !mounted) return;

    setState(() => _uploadingPhoto = true);
    final result = await uploadProfilePhoto(cropped);
    if (!mounted) return;
    setState(() => _uploadingPhoto = false);

    if (result.error != null) {
      _showMessage(result.error!);
      return;
    }
    // URL se do profilu ulozi az tlacitkem Save.
    setState(() => _photoUrlController.text = result.url!);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(ProfileData profile) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final username = _usernameController.text.trim();
    final fullName = _fullNameController.text.trim();
    final photoUrl = _photoUrlController.text.trim();
    final weightText = _weightController.text.trim().replaceAll(',', '.');

    double? weight;
    if (weightText.isNotEmpty) {
      weight = double.tryParse(weightText);
      if (weight == null || weight < 30 || weight > 300) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Weight must be 30-300 kg.')),
        );
        return;
      }
    }

    final error = await updateProfile(
      username: username != profile.username ? username : null,
      bodyWeightKg: weight != profile.bodyWeightKg ? weight : null,
      sex: _sex != profile.sex ? _sex : null,
      fullName: fullName != (profile.fullName ?? '') ? fullName : null,
      profilePhotoUrl: photoUrl != (profile.profilePhotoUrl ?? '')
          ? photoUrl
          : null,
    );

    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ref.invalidate(profileProvider);
    ref.invalidate(rankReportProvider);
    // Jmeno a fotka jsou vlozene ve feedu, workoutech a komentarich.
    ref.invalidate(feedProvider);
    ref.invalidate(userFeedProvider);
    ref.invalidate(myWorkoutsProvider);
    ref.invalidate(workoutCommentsProvider);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final profileAsync = ref.watch(profileProvider(userId));

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(
            friendlyError(err),
            style: const TextStyle(color: AppTheme.textMuted),
          ),
        ),
        data: (profile) {
          _initControllers(profile);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _photoUrlController,
                        _usernameController,
                      ]),
                      builder: (context, _) => Row(
                        children: [
                          GestureDetector(
                            onTap: _changePhoto,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                _AvatarPreview(
                                  photoUrl: _photoUrlController.text.trim(),
                                  username: _usernameController.text.trim(),
                                  busy: _uploadingPhoto,
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppTheme.surface,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.photo_camera_rounded,
                                      size: 12,
                                      color: Colors.white,
                                    ),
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
                                  _usernameController.text.trim().isEmpty
                                      ? 'Your profile'
                                      : _usernameController.text.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                TextButton(
                                  onPressed: _uploadingPhoto
                                      ? null
                                      : _changePhoto,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    alignment: Alignment.centerLeft,
                                  ),
                                  child: Text(
                                    _uploadingPhoto
                                        ? 'Uploading...'
                                        : 'Change photo',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.length < 3 || v.length > 20) {
                      return 'Username must be 3-20 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Body weight (kg)',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'STANDARDS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                RankSexSelector(
                  value: _sex,
                  onChanged: (sex) => setState(() => _sex = sex),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Picks the men\'s or women\'s Strength Level table used for '
                  'your ranks.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _loading ? null : () => _save(profile),
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Nahled profilovky podle zadaneho URL / uzivatelskeho jmena.
class _AvatarPreview extends StatelessWidget {
  const _AvatarPreview({
    required this.photoUrl,
    required this.username,
    this.busy = false,
  });

  final String photoUrl;
  final String username;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl.isNotEmpty;
    final initial = username.isEmpty ? '?' : username[0].toUpperCase();
    final safe = username.isEmpty ? '?' : username;

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.accentGradient,
      ),
      child: CircleAvatar(
        radius: 27,
        backgroundColor: AppTheme.avatarColor(safe),
        backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
        onBackgroundImageError: hasPhoto ? (_, _) {} : null,
        child: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : hasPhoto
            ? null
            : Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}
