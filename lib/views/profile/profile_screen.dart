// lib/views/profile/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:parkly/views/profile/payment_history_screen.dart';
import '../../config/app_theme.dart';
import '../../providers/app_providers.dart';
import 'edit_profile_screen.dart';
import '../admin/admin_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userAsync = ref.watch(currentUserProvider);
    final isDark = ref.watch(themeModeProvider);

    return Scaffold(
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) return const Center(child: Text('Not signed in'));

          return CustomScrollView(
            slivers: [
              // Profile Header
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: theme.scaffoldBackgroundColor,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryGreen, AppTheme.primaryDark],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Avatar
                          Hero(
                            tag: 'user-avatar',
                            child: CircleAvatar(
                              radius: 44,
                              backgroundColor: Colors.white.withValues(alpha:0.2),
                              backgroundImage: user.avatarUrl != null
                                  ? NetworkImage(user.avatarUrl!)
                                  : null,
                              child: user.avatarUrl == null
                                  ? Text(
                                      user.name.isNotEmpty
                                          ? user.name[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            user.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha:0.75),
                              fontSize: 14,
                            ),
                          ),
                          if (user.isAdmin) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '⚡ ADMIN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Vehicle Card
                      _buildVehicleCard(theme, user.carPlate).animate().fadeIn(),
                      const SizedBox(height: 20),

                      // Stats Row
                      _buildStatsRow(theme, ref).animate().fadeIn(delay: 100.ms),
                      const SizedBox(height: 20),

                      // Settings Sections
                      _buildSection(
                        theme,
                        title: 'Account',
                        items: [
                          _SettingItem(
                            icon: Icons.person_outline,
                            label: 'Edit Profile',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      EditProfileScreen(user: user)),
                            ),
                          ),
                          _SettingItem(
                            icon: Icons.receipt_long_outlined,
                            label: 'Payment History',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const PaymentHistoryScreen()),
                            ),
                          ),
                          _SettingItem(
                            icon: Icons.notifications_outlined,
                            label: 'Notifications',
                            trailing: Switch(
                              value: true,
                              activeThumbColor: AppTheme.primaryGreen,
                              onChanged: (_) {},
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 150.ms),
                      const SizedBox(height: 16),

                      // App Settings
                      _buildSection(
                        theme,
                        title: 'App Settings',
                        items: [
                          _SettingItem(
                            icon: Icons.dark_mode_outlined,
                            label: 'Dark Mode',
                            trailing: Switch(
                              value: isDark,
                              activeThumbColor: AppTheme.primaryGreen,
                              onChanged: (v) => ref
                                  .read(themeModeProvider.notifier)
                                  .state = v,
                            ),
                          ),
                          _SettingItem(
                            icon: Icons.language_outlined,
                            label: 'Language',
                            subtitle: 'English',
                            onTap: () {},
                          ),
                        ],
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 16),

                      // Admin Panel (if admin)
                      if (user.isAdmin) ...[
                        _buildSection(
                          theme,
                          title: 'Administration',
                          items: [
                            _SettingItem(
                              icon: Icons.admin_panel_settings_outlined,
                              label: 'Admin Panel',
                              iconColor: AppTheme.accentOrange,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminScreen()),
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 250.ms),
                        const SizedBox(height: 16),
                      ],

                      // Support
                      _buildSection(
                        theme,
                        title: 'Support',
                        items: [
                          _SettingItem(
                            icon: Icons.help_outline,
                            label: 'Help & FAQ',
                            onTap: () {},
                          ),
                          _SettingItem(
                            icon: Icons.privacy_tip_outlined,
                            label: 'Privacy Policy',
                            onTap: () {},
                          ),
                          _SettingItem(
                            icon: Icons.info_outline,
                            label: 'About ParkNairobi',
                            subtitle: 'Version 1.0.0',
                            onTap: () {},
                          ),
                        ],
                      ).animate().fadeIn(delay: 300.ms),
                      const SizedBox(height: 16),

                      // Sign Out
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmSignOut(context, ref),
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Sign Out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.errorRed,
                            side: BorderSide(color: AppTheme.errorRed.withValues(alpha:0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ).animate().fadeIn(delay: 350.ms),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVehicleCard(ThemeData theme, String plate) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue.withValues(alpha:0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentBlue.withValues(alpha:0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.directions_car, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Registered Vehicle', style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(
                plate.isEmpty ? 'No plate registered' : plate,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const Spacer(),
          Icon(Icons.verified, color: AppTheme.accentBlue, size: 20),
        ],
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme, WidgetRef ref) {
    final bookings = ref.watch(userBookingsProvider);
    final totalBookings = bookings.asData?.value.length ?? 0;
    final completedBookings = bookings.asData?.value
            .where((b) => b.status == 'completed')
            .length ??
        0;
    final totalSpent = bookings.asData?.value
            .fold<double>(0, (sum, b) => sum + b.totalAmount) ??
        0;

    return Row(
      children: [
        _buildStatCard(theme, 'Total\nBookings', '$totalBookings',
            Icons.bookmark, AppTheme.primaryGreen),
        const SizedBox(width: 12),
        _buildStatCard(theme, 'Completed', '$completedBookings',
            Icons.check_circle_outline, AppTheme.accentBlue),
        const SizedBox(width: 12),
        _buildStatCard(
          theme,
          'Total\nSpent',
          'KES ${totalSpent.toInt()}',
          Icons.payments_outlined,
          AppTheme.accentOrange,
        ),
      ],
    );
  }

  Widget _buildStatCard(ThemeData theme, String label, String value,
      IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(ThemeData theme,
      {required String title, required List<_SettingItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 1.2,
              color: AppTheme.primaryGreen,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (item.iconColor ?? AppTheme.primaryGreen)
                            .withValues(alpha:0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item.icon,
                        color: item.iconColor ?? AppTheme.primaryGreen,
                        size: 18,
                      ),
                    ),
                    title: Text(item.label, style: theme.textTheme.bodyMedium),
                    subtitle: item.subtitle != null
                        ? Text(item.subtitle!, style: theme.textTheme.bodySmall)
                        : null,
                    trailing: item.trailing ??
                        (item.onTap != null
                            ? const Icon(Icons.chevron_right, size: 20)
                            : null),
                    onTap: item.onTap,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                  if (i < items.length - 1)
                    const Divider(height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authServiceProvider).signOut();
    }
  }
}

class _SettingItem {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;

  _SettingItem({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor,
  });
}
