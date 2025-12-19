import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageButton(
                context,
                languageProvider,
                'es',
                LanguageProvider.languageFlags['es']!,
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey.shade300,
              ),
              _buildLanguageButton(
                context,
                languageProvider,
                'en',
                LanguageProvider.languageFlags['en']!,
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey.shade300,
              ),
              _buildLanguageButton(
                context,
                languageProvider,
                'fr',
                LanguageProvider.languageFlags['fr']!,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageButton(
    BuildContext context,
    LanguageProvider provider,
    String languageCode,
    String flag,
  ) {
    final isSelected = provider.currentLanguage == languageCode;
    
    return InkWell(
      onTap: () => provider.setLanguage(languageCode),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF10B981).withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              flag,
              style: const TextStyle(fontSize: 24),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.check_circle,
                color: const Color(0xFF10B981),
                size: 18,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Compact version for app bar
class LanguageSelectorCompact extends StatelessWidget {
  const LanguageSelectorCompact({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return PopupMenuButton<String>(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LanguageProvider.languageFlags[languageProvider.currentLanguage]!,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, color: Colors.white, size: 20),
              ],
            ),
          ),
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          itemBuilder: (context) {
            return ['es', 'en', 'fr'].map((lang) {
              final isSelected = languageProvider.currentLanguage == lang;
              return PopupMenuItem<String>(
                value: lang,
                child: Row(
                  children: [
                    Text(
                      LanguageProvider.languageFlags[lang]!,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      LanguageProvider.languageNames[lang]!,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? const Color(0xFF10B981) : Colors.black87,
                      ),
                    ),
                    if (isSelected) ...[
                      const Spacer(),
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF10B981),
                        size: 20,
                      ),
                    ],
                  ],
                ),
              );
            }).toList();
          },
          onSelected: (lang) {
            languageProvider.setLanguage(lang);
          },
        );
      },
    );
  }
}
