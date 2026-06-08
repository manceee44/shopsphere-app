import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/services/auth_storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../routes/app_routes.dart';
import '../../products/controller/favorite_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String _appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthStorageService>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfileHeader(
              name: auth.userName,
              email: auth.userEmail,
            ),
            const SizedBox(height: 24),
            _MenuSection(
              title: AppStrings.account,
              items: const [
                _MenuItemData(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                ),
                _MenuItemData(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                ),
                _MenuItemData(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MenuSection(
              title: AppStrings.legal,
              items: const [
                _MenuItemData(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                ),
                _MenuItemData(
                  icon: Icons.description_outlined,
                  title: 'Terms & Conditions',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MenuSection(
              title: AppStrings.support,
              items: const [
                _MenuItemData(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                ),
                _MenuItemData(
                  icon: Icons.star_outline_rounded,
                  title: 'Rate App',
                ),
                _MenuItemData(
                  icon: Icons.info_outline_rounded,
                  title: 'About App',
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              '${AppStrings.version} $_appVersion',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: AppStrings.logout,
              isOutlined: true,
              icon: Icons.logout_rounded,
              onPressed: () async {
                await auth.logout();
                Get.offAllNamed(AppRoutes.login);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;

  const _ProfileHeader({
    required this.name,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.secondary.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Text(
                initial,
                style: AppTextStyles.displayMedium.copyWith(
                  color: Colors.white,
                  fontSize: 34,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(name, style: AppTextStyles.headlineMedium),
          const SizedBox(height: 4),
          Text(email, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 16),
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.favorite,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${AppStrings.favorites}: ${Get.find<FavoriteController>().favoriteIds.length}',
                    style: AppTextStyles.labelLarge,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String title;

  const _MenuItemData({required this.icon, required this.title});
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItemData> items;

  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                _MenuTile(item: items[i]),
                if (i < items.length - 1)
                  const Divider(height: 1, indent: 56),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final _MenuItemData item;

  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {},
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(item.icon, color: AppColors.primary, size: 20),
      ),
      title: Text(item.title, style: AppTextStyles.titleMedium.copyWith(fontSize: 15)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
