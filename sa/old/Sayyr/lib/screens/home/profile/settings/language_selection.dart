import 'package:flutter/material.dart';
import 'package:sayyr/services/language_service.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/widgets/restart_widget.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  final LanguageService _languageService = LanguageService();
  String _currentLanguageCode = 'ar';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentLanguage();
  }

  Future<void> _loadCurrentLanguage() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final languageCode = await _languageService.getSavedLanguageCode();
      if (mounted) {
        setState(() {
          _currentLanguageCode = languageCode;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _changeLanguage(String languageCode) async {
    if (_currentLanguageCode == languageCode) return;

    try {
      // Show success message before restart
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.languageChanged),
          duration: const Duration(milliseconds: 800),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Change language and restart the app
      await _languageService.changeLanguage(
        languageCode,
        onLanguageChanged: () {
          if (mounted) {
            // Restart the entire app to apply language changes
            RestartWidget.restartApp(context);
          }
        },
      );
      
      if (mounted) {
        setState(() {
          _currentLanguageCode = languageCode;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء تغيير اللغة / Error changing language'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRTL = _currentLanguageCode == 'ar';
    
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SecondaryAppBar(
                title: l10n.languageSelection,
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
                          l10n.selectLanguage,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      _buildLanguageCard(
                        context,
                        children: [
                          _buildLanguageTile(
                            context,
                            languageCode: 'ar',
                            languageName: l10n.arabic,
                            languageNameNative: 'العربية',
                            flag: '🇸🇦',
                            isSelected: _currentLanguageCode == 'ar',
                          ),
                          const Divider(height: 1),
                          _buildLanguageTile(
                            context,
                            languageCode: 'en',
                            languageName: l10n.english,
                            languageNameNative: 'English',
                            flag: '🇺🇸',
                            isSelected: _currentLanguageCode == 'en',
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
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.restartApp,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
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
      ),
    );
  }

  Widget _buildLanguageCard(BuildContext context, {required List<Widget> children}) {
    return Card(
      elevation: 0.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.grey.withAlpha((0.1 * 255).toInt()),
          width: 1,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context, {
    required String languageCode,
    required String languageName,
    required String languageNameNative,
    required String flag,
    required bool isSelected,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _changeLanguage(languageCode),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).primaryColor.withAlpha((0.1 * 255).toInt())
                    : Colors.grey.withAlpha((0.1 * 255).toInt()),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                flag,
                style: const TextStyle(fontSize: 24),
              ),
            ),
            title: Text(
              languageNameNative,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 16,
                color: isSelected ? Theme.of(context).primaryColor : null,
              ),
            ),
            subtitle: isSelected
                ? Text(
                    AppLocalizations.of(context)!.currentLanguage,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor.withAlpha((0.7 * 255).toInt()),
                      fontSize: 13,
                    ),
                  )
                : null,
            trailing: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).primaryColor,
                  )
                : const Icon(
                    Icons.circle_outlined,
                    color: Colors.grey,
                  ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
      ),
    );
  }
}
