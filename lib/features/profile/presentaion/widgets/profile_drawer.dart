import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/services/imagepicker/image_picker_service.dart';
import 'package:planetic/core/utils/utils.dart';
import 'package:planetic/features/auth/presentation/pages/login_screen.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/features/profile/presentaion/widgets/profile_avatar.dart';
import 'package:planetic/features/profile/presentaion/widgets/profile_card.dart';
import 'package:planetic/features/profile/presentaion/widgets/profile_card_switch.dart';
import 'package:planetic/features/profile/presentaion/widgets/reset_password_sheet.dart';
import 'package:planetic/features/profile/presentaion/widgets/update_name_sheet.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class ProfileDrawer extends StatefulWidget {
  const ProfileDrawer({super.key});

  @override
  State<ProfileDrawer> createState() => _ProfileDrawerState();
}

class _ProfileDrawerState extends State<ProfileDrawer> {
  int? _expandedIndex;

  Future<void> _handleLogout(
    BuildContext context,
    UserProvider? userProvider,
    TextTheme textTheme,
    bool isDark,
  ) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: isDark
            ? AppTheme.backgroundDark
            : AppTheme.backgroundWhite,
        title: Text(
          'Confirm Logout',
          style: textTheme.titleLarge?.copyWith(color: AppTheme.primary),
        ),
        content: Text(
          'Are you sure you want to log out?',
          style: textTheme.titleMedium?.copyWith(
            color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(false),
            child: Text(
              'Cancel',
              style: textTheme.titleMedium?.copyWith(color: AppTheme.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(true),
            child: Text(
              'Logout',
              style: textTheme.titleMedium?.copyWith(color: AppTheme.red),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await _performLogout(context, userProvider);
    }
  }

  Future<void> _performLogout(
    BuildContext context,
    UserProvider? userProvider,
  ) async {
    final provider = userProvider ?? context.read<UserProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black26,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await provider.logout();
    } finally {
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    }

    if (!context.mounted) return;

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginScreen.routeName, (_) => false);
  }

  Future<void> _handleImagePick(BuildContext context) async {
    try {
      await ImagePickerService.pickAndUploadAvatar(context);
    } catch (e) {
      Utils.showErrorMessage('Failed to update image: $e');
    }
  }

  void _openProfilePanel(
    BuildContext context, {
    required String title,
    required Widget child,
    required bool isDark,
  }) {
    showModalBottomSheet(
      constraints: BoxConstraints(
        maxWidth: 520,
        minWidth: 300,
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark
          ? AppTheme.backgroundDark
          : AppTheme.backgroundWhite,
      barrierColor: AppTheme.primary.withValues(alpha: 0.1),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppTheme.backgroundWhite
                                : AppTheme.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: Icon(
                          Icons.close,
                          color: isDark
                              ? AppTheme.backgroundWhite
                              : AppTheme.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: SingleChildScrollView(child: child),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final textTheme = Theme.of(context).textTheme;
    final userProvider = context.watch<UserProvider>();
    final userModel = userProvider.currentUser;
    final isDark = context.watch<SettingsProvider>().isDark;

    return Drawer(
      width: (size.width * 0.8).clamp(300, 520),
      backgroundColor: isDark
          ? AppTheme.backgroundDark
          : AppTheme.backgroundWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final double headerH = (w * 0.45).clamp(180, 240);
              final double avatarR = (w * 0.12).clamp(36, 56);
              final double spacing = (w * 0.03).clamp(8, 16);

              return Container(
                width: double.infinity,
                height: headerH,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.primary.withValues(alpha: 0.5)
                      : AppTheme.primary,
                  gradient: isDark
                      ? null
                      : LinearGradient(
                          colors: [
                            AppTheme.primary,
                            AppTheme.primary.withValues(alpha: 0.85),
                            AppTheme.primary.withValues(alpha: 0.9),
                            AppTheme.primary.withValues(alpha: 0.9),
                            AppTheme.primary.withValues(alpha: 0.5),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing,
                      vertical: spacing,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () => _handleImagePick(context),
                          child: Stack(
                            children: [
                              ProfileAvatar(
                                radius: avatarR,
                                imageUrl: userModel!.imageUrl,
                              ),
                              // Camera badge always visible (clear affordance)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppTheme.backgroundDark
                                        : AppTheme.backgroundWhite,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.2,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.add_a_photo,
                                    size: avatarR * 0.4,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: spacing),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                userModel.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                userModel.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // ===== Menu Items =====
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildExpandableDrawerItem(
                  context,
                  index: 0,
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  isDark: isDark,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 380;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children:
                            [
                              ProfileCard(
                                icon: Icons.edit_outlined,
                                title: 'Update Name',
                                subtitle: 'Change your display name',
                                isDark: isDark,
                                onTap: () => _openProfilePanel(
                                  context,
                                  title: 'Update Name',
                                  child: const UpdateNameSheet(),
                                  isDark: isDark,
                                ),
                              ),
                              ProfileCard(
                                icon: Icons.lock_reset_outlined,
                                title: 'Reset Password',
                                subtitle: 'Change your account password',
                                isDark: isDark,
                                onTap: () => _openProfilePanel(
                                  context,
                                  title: 'Reset Password',
                                  child: const ResetPasswordSheet(),
                                  isDark: isDark,
                                ),
                              ),
                            ].map((w) {
                              return SizedBox(
                                width: isNarrow
                                    ? double.infinity
                                    : (constraints.maxWidth - 12) / 2,
                                child: w,
                              );
                            }).toList(),
                      );
                    },
                  ),
                ),

                _buildExpandableDrawerItem(
                  context,
                  index: 1,
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  isDark: isDark,
                  child: ProfileCardSwitch(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Theme',
                    subtitle: 'Reduce eye strain with a darker palette',
                    isDark: isDark,
                    value: isDark,
                    onChanged: (value) =>
                        context.read<SettingsProvider>().toggleTheme(),
                  ),
                ),

                _buildExpandableDrawerItem(
                  context,
                  index: 2,
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  isDark: isDark,
                  child: Column(
                    children: [
                      ProfileCard(
                        icon: Icons.article_outlined,
                        title: 'FAQ',
                        subtitle: 'Common questions and quick answers',
                        isDark: isDark,
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      ProfileCard(
                        icon: Icons.support_agent_outlined,
                        title: 'Contact Support',
                        subtitle: 'Get help from our team',
                        isDark: isDark,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                _buildExpandableDrawerItem(
                  context,
                  index: 3,
                  icon: Icons.info_outline,
                  title: 'About',
                  isDark: isDark,
                  child: Column(
                    children: [
                      ProfileCard(
                        icon: Icons.person_outline,
                        title: 'Developer',
                        subtitle: 'EssamTech',
                        isDark: isDark,
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      ProfileCard(
                        icon: Icons.mail_outline,
                        title: 'Email',
                        subtitle: 'essammetwally11@gmail.com',
                        isDark: isDark,
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      ProfileCard(
                        icon: Icons.verified_outlined,
                        title: 'Version',
                        subtitle: '1.0.0',
                        isDark: isDark,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                const Divider(),
                ListTile(
                  leading: Icon(Icons.logout, color: AppTheme.red, size: 24),
                  title: Text(
                    'Logout',
                    style: textTheme.titleMedium?.copyWith(
                      color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () =>
                      _handleLogout(context, userProvider, textTheme, isDark),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minLeadingWidth: 28,
                ),
              ],
            ),
          ),

          // ===== Footer =====
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '@EssamTeck',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.grey,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==== Expandable Item Builder ====
  Widget _buildExpandableDrawerItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String title,
    required Widget child,
    required bool isDark,
  }) {
    final bool isExpanded = _expandedIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isExpanded
            ? AppTheme.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(icon, color: AppTheme.primary, size: 24),
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: AppTheme.primary,
            ),
            onTap: () {
              setState(() {
                _expandedIndex = isExpanded ? null : index;
              });
            },
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            minLeadingWidth: 28,
          ),

          if (isExpanded)
            Container(
              margin: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.2),
                  width: 3,
                ),
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}
