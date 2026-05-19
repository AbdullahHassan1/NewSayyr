import 'package:flutter/material.dart';
import 'package:sayyr/services/theme_service.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class ThemeSelectionPage extends StatefulWidget {
  const ThemeSelectionPage({super.key});

  @override
  State<ThemeSelectionPage> createState() => _ThemeSelectionPageState();
}

class _ThemeSelectionPageState extends State<ThemeSelectionPage> {
  final ThemeService _themeService = ThemeService();
  ThemeMode _currentThemeMode = ThemeMode.system;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentTheme();
  }

  Future<void> _loadCurrentTheme() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Add small delay to ensure service is initialized
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (mounted) {
        setState(() {
          _currentThemeMode = _themeService.themeMode;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading theme: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _changeTheme(ThemeMode mode) async {
    if (_currentThemeMode == mode) return;

    setState(() {
      _currentThemeMode = mode;
    });

    try {
      await _themeService.setThemeMode(mode);
      
      if (mounted) {
        String themeName;
        switch (mode) {
          case ThemeMode.light:
            themeName = AppLocalizations.of(context)!.lightTheme;
            break;
          case ThemeMode.dark:
            themeName = AppLocalizations.of(context)!.darkTheme;
            break;
          case ThemeMode.system:
            themeName = AppLocalizations.of(context)!.systemTheme;
            break;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.themeChanged} $themeName'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error changing theme: $e');
      if (mounted) {
        // Revert to previous theme mode on error
        setState(() {
          _currentThemeMode = _themeService.themeMode;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء تغيير المظهر / Error changing theme'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SecondaryAppBar(
              title: l10n.themeSelection,
            ),
          ];
        },
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                      child: Text(
                        l10n.selectTheme,
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.grey.shade400 : Colors.grey,
                        ),
                      ),
                    ),
                    _buildThemeCard(
                      context,
                      children: [
                        _buildThemeTile(
                          context,
                          themeMode: ThemeMode.light,
                          themeName: l10n.lightTheme,
                          themeDescription: l10n.lightThemeDescription,
                          icon: Icons.light_mode,
                          isSelected: _currentThemeMode == ThemeMode.light,
                        ),
                        const Divider(height: 1),
                        _buildThemeTile(
                          context,
                          themeMode: ThemeMode.dark,
                          themeName: l10n.darkTheme,
                          themeDescription: l10n.darkThemeDescription,
                          icon: Icons.dark_mode,
                          isSelected: _currentThemeMode == ThemeMode.dark,
                        ),
                        const Divider(height: 1),
                        _buildThemeTile(
                          context,
                          themeMode: ThemeMode.system,
                          themeName: l10n.systemTheme,
                          themeDescription: l10n.systemThemeDescription,
                          icon: Icons.brightness_auto,
                          isSelected: _currentThemeMode == ThemeMode.system,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.themeSelectionInfo,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildThemeCard(BuildContext context, {required List<Widget> children}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildThemeTile(
    BuildContext context, {
    required ThemeMode themeMode,
    required String themeName,
    required String themeDescription,
    required IconData icon,
    required bool isSelected,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: () => _changeTheme(themeMode),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).primaryColor.withAlpha((0.1 * 255).toInt())
                  : (isDark ? Colors.grey.shade800 : Colors.grey.withAlpha((0.1 * 255).toInt())),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isSelected ? Theme.of(context).primaryColor : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
              size: 24,
            ),
          ),
          title: Text(
            themeName,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 16,
              color: isSelected ? Theme.of(context).primaryColor : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                themeDescription,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.of(context)!.currentTheme,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor.withAlpha((0.7 * 255).toInt()),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          trailing: isSelected
              ? Icon(
                  Icons.check_circle,
                  color: Theme.of(context).primaryColor,
                  size: 26,
                )
              : null,
        ),
      ),
    );
  }
}
