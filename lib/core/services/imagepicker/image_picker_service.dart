import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/utils/utils.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class ImagePickerService {
  static final ImagePicker _picker = ImagePicker();

  /// Pick → crop → upload (Supabase via your provider) → update local user.
  /// Success: shows Utils success toast.
  /// Failure: throws (no error toast here).
  static Future<void> pickAndUploadAvatar(BuildContext context) async {
    final userProvider = context.read<UserProvider>();
    if (userProvider.isLoading) return;

    final isDark = context.read<SettingsProvider>().isDark;
    bool showedProgress = false;

    try {
      final user = userProvider.currentUser;
      if (user == null) {
        throw StateError('No user logged in');
      }

      final source = await _showSourceSelection(context, isDark);
      if (source == null) return;

      HapticFeedback.selectionClick();

      XFile? pickedFile;
      try {
        pickedFile = await _picker.pickImage(
          source: source,
          imageQuality: 85,
          maxWidth: 1024,
          maxHeight: 1024,
        );
      } on PlatformException catch (e) {
        throw PlatformException(
          code: e.code,
          message: 'Image picker error: ${e.message}',
        );
      }
      if (pickedFile == null) return;

      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        maxWidth: 800,
        maxHeight: 800,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Profile Image',
            toolbarColor: AppTheme.primary,
            toolbarWidgetColor: AppTheme.backgroundWhite,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: false,
            activeControlsWidgetColor: AppTheme.primary,
          ),
        ],
      );
      if (cropped == null) return;

      if (!context.mounted) return;
      showedProgress = true;
      _showProgressDialog(context, null);

      await userProvider.updateUserProfileImage(cropped.path);

      if (!context.mounted) return;
      HapticFeedback.mediumImpact();
      Utils.showSuccessMessage('Profile image updated successfully!');
    } catch (e) {
      // Bubble up so the caller (e.g., your drawer handler) decides how to show errors.
      rethrow;
    } finally {
      if (showedProgress && context.mounted) {
        final nav = Navigator.of(context, rootNavigator: true);
        if (nav.canPop()) nav.pop();
      }
    }
  }

  static Future<ImageSource?> _showSourceSelection(
    BuildContext context,
    bool isDark,
  ) {
    final theme = Theme.of(context).textTheme;
    final hasAvatar =
        context.read<UserProvider>().currentUser?.imageUrl?.isNotEmpty == true;

    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: isDark
          ? AppTheme.backgroundDark
          : AppTheme.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.primary),
              title: Text('Choose from Gallery', style: theme.titleMedium),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: AppTheme.primary),
              title: Text('Take a Photo', style: theme.titleMedium),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            if (hasAvatar)
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.red),
                title: Text(
                  'Delete Profile Image',
                  style: theme.titleMedium!.copyWith(color: AppTheme.red),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _confirmDelete(context, isDark); // throws on failure
                },
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> _confirmDelete(BuildContext context, bool isDark) async {
    final theme = Theme.of(context).textTheme;

    return showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // FIX
        ),
        backgroundColor: isDark
            ? AppTheme.backgroundDark
            : AppTheme.backgroundWhite,
        title: Text(
          'Delete Profile Image',
          style: theme.titleLarge!.copyWith(color: AppTheme.red),
        ),
        content: Text(
          'Are you sure you want to delete your profile image?',
          style: theme.titleMedium!.copyWith(
            color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: Text(
              'Cancel',
              style: theme.titleMedium!.copyWith(color: AppTheme.primary),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dCtx);

              // Show progress — and guarantee it closes using try/finally
              _showProgressDialog(context, 'Deleting…');
              try {
                if (!context.mounted) return;

                await context.read<UserProvider>().deleteUserAvatar();
                HapticFeedback.mediumImpact();
                Utils.showSuccessMessage('Profile image deleted.');
              } catch (e) {
                // Close progress before surfacing error
                final nav = Navigator.of(context, rootNavigator: true);
                if (nav.canPop()) nav.pop();
                // Re-throw so upstream logs/handlers can catch it
                throw StateError('Failed to delete image: $e');
              } finally {
                if (context.mounted) {
                  final nav = Navigator.of(context, rootNavigator: true);
                  if (nav.canPop())
                    nav.pop(); // always close the progress dialog
                }
              }
            },
            child: Text(
              'Delete',
              style: theme.titleMedium!.copyWith(color: AppTheme.red),
            ),
          ),
        ],
      ),
    );
  }

  static void _showProgressDialog(BuildContext context, String? label) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32), // FIX
        ),
        backgroundColor: AppTheme.primary.withValues(alpha: .5),
        content: Row(
          children: [
            const CircularProgressIndicator(color: AppTheme.backgroundWhite),
            const SizedBox(width: 16),
            Text(
              label ?? 'Uploading…',
              style: theme.textTheme.titleMedium!.copyWith(
                color: AppTheme.backgroundWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
