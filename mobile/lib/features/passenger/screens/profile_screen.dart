import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/features/auth/auth_provider.dart';
import 'package:angren_taxi/features/auth/widgets/account_legal_actions.dart';
import 'package:angren_taxi/features/incidents/screens/my_incidents_screen.dart';
import 'package:angren_taxi/features/lost_items/screens/lost_items_screen.dart';
import 'package:angren_taxi/features/passenger/screens/edit_profile_screen.dart';
import 'package:angren_taxi/features/superapp/screens/notifications_screen.dart';
import 'package:angren_taxi/features/superapp/screens/support_screen.dart';
import 'package:angren_taxi/features/superapp/screens/wallet_screen.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/utils/formatters.dart';
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PassengerProfileScreen extends StatelessWidget {
  const PassengerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.paxProfileTitle)),
      body: SafeArea(
        top: false,
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            final user = auth.currentUser;
            if (user == null) return const SizedBox.shrink();
  
            return SingleChildScrollView(
              padding: const EdgeInsets.all(kSpace5),
              child: Column(
                children: [
                  _buildAvatar(user.displayName),
                  const SizedBox(height: kSpace5),
                  Text(
                    user.displayName,
                    style: const TextStyle(
                      fontSize: kFontH1,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: kSpace1),
                  Text(
                    Formatters.formatPhone(user.phone),
                    style: const TextStyle(color: kInkMuted),
                  ),
                  if (user.rating != null) ...[
                    const SizedBox(height: kSpace2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Yorug' fonda ko'rinishi shart bo'lgan mint —
                        // kMintDeep (kMint oq ustida atigi 2.12:1).
                        const ExcludeSemantics(
                          child: Icon(AppIcons.starFill, color: kMintDeep, size: 18),
                        ),
                        const SizedBox(width: kSpace1),
                        Text(
                          context.l10n.paxRatingValue(
                            Formatters.formatRating(user.rating!),
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: kInk,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: kSpace8),
                  _buildStatsRow(context, user.totalTrips ?? 0),
                  const SizedBox(height: kSpace6),
                  _buildMenuList(context),
                  const SizedBox(height: kSpace6),
                  AppButton(
                    label: context.l10n.paxLogout,
                    onPressed: () => _confirmLogout(context, auth),
                    backgroundColor: kError,
                    foregroundColor: kOnPrimary,
                  ),
                  const SizedBox(height: kSpace2),
                  const AccountLegalActions(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatar(String name) {
    final initials = name.isNotEmpty
        ? name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join()
        : '?';

    // Mint dekorativ to'ldirish — ustidagi yozuv ink (7.84:1), oq emas.
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 48,
        backgroundColor: kMint,
        child: Text(
          initials.toUpperCase(),
          style: const TextStyle(
            fontSize: kFontDisplay,
            fontWeight: FontWeight.w800,
            color: kOnMint,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, int totalTrips) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: totalTrips.toString(),
            label: context.l10n.paxTripsStat,
            icon: AppIcons.route,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuList(BuildContext context) {
    return Column(
      children: [
        _buildMenuTile(
          AppIcons.pencil,
          context.l10n.paxEditProfile,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
          ),
        ),
        _buildMenuTile(
          AppIcons.card,
          context.l10n.paxPaymentMethods,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WalletScreen()),
          ),
        ),
        _buildMenuTile(
          AppIcons.bellOutline,
          context.l10n.paxNotifications,
          // NotificationsScreen is fully API-backed; this used to dead-end in
          // a "tez kunda" snackbar for a feature that already worked.
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
          ),
        ),
        _buildMenuTile(
          AppIcons.box,
          context.l10n.paxLostItems,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const LostItemsScreen(isDriver: false),
            ),
          ),
        ),
        _buildMenuTile(
          AppIcons.support,
          context.l10n.incMyTitle,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MyIncidentsScreen()),
          ),
        ),
        _buildMenuTile(
          AppIcons.help,
          context.l10n.paxHelp,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SupportScreen()),
          ),
        ),
        _buildMenuTile(
          AppIcons.info,
          context.l10n.paxAbout,
          () => _showAbout(context),
        ),
      ],
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: kSpace2,
      leading: Container(
        width: kSpace10,
        height: kSpace10,
        decoration: BoxDecoration(
          color: kSurface2,
          borderRadius: BorderRadius.circular(kRadiusSm),
        ),
        child: Icon(icon, color: kInk, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: kFontBodyLg, color: kInk),
      ),
      trailing: const Icon(
        AppIcons.chevronRight,
        size: 16,
        color: kInkMuted,
      ),
      onTap: onTap,
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.paxLogoutConfirmTitle),
        content: Text(context.l10n.paxLogoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.paxCancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              auth.logout();
            },
            // Yorug' fondagi xato MATNI — kErrorDeep (6.47:1).
            child: Text(
              context.l10n.paxLogout,
              style: const TextStyle(color: kErrorDeep),
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Angren Taxi',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 Angren Taxi',
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kSpace4),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(kRadiusMd),
      ),
      child: Column(
        children: [
          ExcludeSemantics(child: Icon(icon, color: kMintDeep, size: 28)),
          const SizedBox(height: kSpace2),
          Text(
            value,
            style: const TextStyle(
              fontSize: kFontH1,
              fontWeight: FontWeight.w800,
              color: kInk,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: kInkMuted, fontSize: kFontCaption),
          ),
        ],
      ),
    );
  }
}
