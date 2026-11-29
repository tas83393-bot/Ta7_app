import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../main.dart';
import '../account/delete_account_dialog.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final themeMode = ref.watch(themeModeProvider);

    final pages = <Widget>[
      _SectionPlaceholder(
        title: isArabic ? 'التمارين والخطط' : 'Workouts & Plans',
        subtitle: isArabic
            ? 'كتالوج التمارين، منشئ البرامج، وسجل الأوزان.'
            : 'Exercise catalog, program builder, and workout logs.',
      ),
      _SectionPlaceholder(
        title: isArabic ? 'التغذية والماكروز' : 'Nutrition & Macros',
        subtitle: isArabic
            ? 'حاسبات BMR/TDEE، احتياجات الماكروز، وسجل الوجبات.'
            : 'BMR/TDEE calculators, macro targets, and food logs.',
      ),
      _SectionPlaceholder(
        title: isArabic ? 'الموسوعة والمساعد الذكي' : 'Encyclopedia & AI',
        subtitle: isArabic
            ? 'موسوعة المكملات، الأسئلة الشائعة، وتنويه المساعد الذكي.'
            : 'Supplements guide, FAQ, and AI assistant disclaimer.',
      ),
      _AccountTab(isArabic: isArabic),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'TA7 — اللياقة والتغذية' : 'TA7 — Fitness & Nutrition'),
        actions: [
          IconButton(
            tooltip: isArabic ? 'تبديل اللغة' : 'Switch Language',
            icon: const Icon(Icons.language),
            onPressed: () {
              final nextLocale =
                  isArabic ? const Locale('en') : const Locale('ar');
              ref.read(localeProvider.notifier).state = nextLocale;
            },
          ),
          IconButton(
            tooltip: isArabic ? 'الوضع الداكن/الفاتح' : 'Toggle Theme',
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  themeMode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.fitness_center),
            label: isArabic ? 'التمارين' : 'Workouts',
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_menu),
            label: isArabic ? 'التغذية' : 'Nutrition',
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book),
            label: isArabic ? 'الموسوعة' : 'Guide',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person),
            label: isArabic ? 'الحساب' : 'Account',
          ),
        ],
      ),
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _AccountTab extends StatelessWidget {
  const _AccountTab({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.delete_forever),
            title: Text(
              isArabic ? 'حذف الحساب والبيانات' : 'Delete Account & Data',
            ),
            subtitle: Text(
              isArabic
                  ? 'يتطلب إعادة إدخال كلمة المرور وحذف البيانات نهائيًا'
                  : 'Requires password re-authentication and permanently erases data',
            ),
            onTap: () async {
              final deleted = await showDeleteAccountDialog(context);
              if (deleted && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isArabic
                          ? 'تم حذف الحساب وجميع البيانات بنجاح.'
                          : 'Account and all associated data have been deleted.',
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
