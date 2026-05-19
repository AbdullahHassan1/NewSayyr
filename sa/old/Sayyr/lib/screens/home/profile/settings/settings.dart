import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/services/auth_service.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/screens/registration/welcome.dart';
import 'package:sayyr/screens/home/profile/settings/personal_details.dart';
import 'package:sayyr/screens/home/profile/settings/language_selection.dart';
import 'package:sayyr/screens/home/profile/settings/theme_selection.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/button.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final authService = AuthService();
    final userService = UserService();
    
    await userService.clearCache(); // Clear cache on sign out
    await authService.signOut();
    
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => RegistrationPage(),
        ),
        (route) => false,
      );
    }
  }

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'sayyr.contact@gmail.com',
      query: 'subject=تواصل من تطبيق صير',
    );
    
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Theme.of(context);
    
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SecondaryAppBar(
              title: l10n.settings,
            ),
          ];
        },
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Text(
                          l10n.account,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ThemeUtils.getSecondaryTextColor(context),
                          ),
                        ),
                      ),
                      _buildSettingsCard(
                        context,
                        children: [
                          _buildSettingsTile(
                            context,
                            icon: Icons.person_outline,
                            title: l10n.personalInfo,
                            subtitle: l10n.personalInfoSubtitle,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const PersonalDetailsPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          _buildSettingsTile(
                            context,
                            icon: Icons.language,
                            title: l10n.language,
                            subtitle: l10n.languageSubtitle,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const LanguageSelectionPage(),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          _buildSettingsTile(
                            context,
                            icon: Icons.palette_outlined,
                            title: l10n.appearance,
                            subtitle: l10n.appearanceSubtitle,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const ThemeSelectionPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Text(
                          l10n.support,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ThemeUtils.getSecondaryTextColor(context),
                          ),
                        ),
                      ),
                      _buildSettingsCard(
                        context,
                        children: [
                          _buildSettingsTile(
                            context,
                            icon: Icons.email_outlined,
                            title: l10n.contactUs,
                            subtitle: 'sayyr.contact@gmail.com',
                            onTap: _launchEmail,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CustomButton(
                    text: l10n.signOut,
                    onPressed: () => _signOut(context),
                    icon: Icons.logout,
                    backgroundColor: Colors.redAccent.shade200,
                    foregroundColor: Colors.white,
                    isPrimary: false,
                  ),
                ),
              ],
            ),
        ),
    );
  }
  
  Widget _buildSettingsCard(BuildContext context, {required List<Widget> children}) {
    return Card(
      elevation: 0.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: ThemeUtils.getBorderColor(context).withAlpha(26),
          width: 1,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }
  
  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withAlpha((0.1 * 255).toInt()), // Replaced withAlpha
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).primaryColor,
                size: 22,
              ),
            ),
            title: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            subtitle: subtitle != null 
              ? Text(
                  subtitle,
                  style: TextStyle(
                    color: ThemeUtils.getSecondaryTextColor(context),
                    fontSize: 13,
                  ),
                ) 
              : null,
            trailing: Icon(
              Icons.arrow_forward_ios, 
              size: 16, 
              color: ThemeUtils.getSecondaryTextColor(context),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
      ),
    );
  }
}
