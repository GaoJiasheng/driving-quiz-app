import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/database/database.dart';
import '../../providers/database_provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/bank_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../data/repositories/answer_repository.dart';

/// 设置页面
/// 
/// 应用设置、数据管理、关于信息
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _packageInfo = info);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text(s.settingsTitle),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        children: [
          // 外观设置
          _buildSectionHeader(s.appearance),
          _buildThemeSwitch(),
          _buildLanguageTile(),

          SizedBox(height: 16.h),

          // 数据管理
          _buildSectionHeader(s.dataManagement),
          _buildFixStatsTile(),
          _buildClearCacheTile(),
          _buildResetProgressTile(),
          _buildDeleteDatabaseTile(),

          SizedBox(height: 16.h),

          // 关于
          _buildSectionHeader(s.about),
          _buildVersionTile(),
          _buildAboutTile(),
          _buildFeedbackTile(),

          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildThemeSwitch() {
    final isDarkMode = ref.watch(themeProvider);
    final s = ref.watch(appStringsProvider);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: SwitchListTile(
        secondary: Icon(
          isDarkMode ? Icons.dark_mode : Icons.light_mode,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(s.darkMode),
        subtitle: Text(
          isDarkMode ? s.darkModeOn : s.darkModeOff,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        value: isDarkMode,
        onChanged: (value) async {
          await ref.read(themeProvider.notifier).toggleTheme();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(value ? s.switchedToDark : s.switchedToLight),
                duration: const Duration(seconds: 1),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildLanguageTile() {
    final s = ref.watch(appStringsProvider);
    final locale = ref.watch(localeProvider);
    final isZh = locale.languageCode == 'zh';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: Icon(
          Icons.language,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(s.language),
        subtitle: Text(isZh ? s.languageChinese : s.languageEnglish),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showLanguageDialog(s),
      ),
    );
  }

  void _showLanguageDialog(dynamic s) {
    final locale = ref.read(localeProvider);
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(s.languageTitle),
        children: [
          RadioListTile<String>(
            title: const Text('中文'),
            value: 'zh',
            groupValue: locale.languageCode,
            onChanged: (v) async {
              Navigator.of(context).pop();
              await ref.read(localeProvider.notifier).setLocale(const Locale('zh'));
            },
          ),
          RadioListTile<String>(
            title: const Text('English'),
            value: 'en',
            groupValue: locale.languageCode,
            onChanged: (v) async {
              Navigator.of(context).pop();
              await ref.read(localeProvider.notifier).setLocale(const Locale('en'));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFixStatsTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: const Icon(Icons.build, color: Colors.blue),
        title: Text(s.fixStats),
        subtitle: Text(s.fixStatsDesc),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showFixStatsDialog(),
      ),
    );
  }

  Widget _buildClearCacheTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: Icon(Icons.cleaning_services,
            color: Theme.of(context).colorScheme.primary),
        title: Text(s.clearCache),
        subtitle: Text(s.clearCacheDesc),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showClearCacheDialog(),
      ),
    );
  }

  Widget _buildResetProgressTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: const Icon(Icons.refresh, color: Colors.orange),
        title: Text(s.resetProgress),
        subtitle: Text(s.resetProgressDesc),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showResetProgressDialog(),
      ),
    );
  }

  Widget _buildDeleteDatabaseTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: Icon(Icons.delete_forever,
            color: Theme.of(context).colorScheme.error),
        title: Text(s.deleteAllData),
        subtitle: Text(s.deleteAllDataDesc),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showDeleteDatabaseDialog(),
      ),
    );
  }

  Widget _buildVersionTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: Icon(Icons.info_outline,
            color: Theme.of(context).colorScheme.primary),
        title: Text(s.versionInfo),
        subtitle: Text(
          _packageInfo != null
              ? 'v${_packageInfo!.version} (${_packageInfo!.buildNumber})'
              : s.loading,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showVersionInfo(),
      ),
    );
  }

  Widget _buildAboutTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: Icon(Icons.school,
            color: Theme.of(context).colorScheme.primary),
        title: Text(s.aboutApp),
        subtitle: Text(s.aboutAppDesc),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showAboutDialog(),
      ),
    );
  }

  Widget _buildFeedbackTile() {
    final s = ref.watch(appStringsProvider);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: Icon(Icons.feedback_outlined,
            color: Theme.of(context).colorScheme.primary),
        title: Text(s.feedback),
        subtitle: Text(s.feedbackDesc),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.feedbackComingSoon)),
          );
        },
      ),
    );
  }

  void _showFixStatsDialog() {
    final s = ref.read(appStringsProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.build, color: Colors.blue),
          SizedBox(width: 8.w),
          Text(s.fixStatsDialogTitle),
        ]),
        content: Text(s.fixStatsDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator()),
              );
              try {
                final database = ref.read(databaseProvider);
                final answerRepo = AnswerRepository(database: database);
                final allStats = await ref.read(allBankStatsProvider.future);
                for (final stats in allStats) {
                  await answerRepo.fixBankProgress(stats.bankId);
                }
                ref.invalidate(overallStatsProvider);
                ref.invalidate(allBankStatsProvider);
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.statsFixed), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: Text(s.fix),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    final s = ref.read(appStringsProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.clearCache),
        content: Text(s.clearCacheDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await Future.delayed(const Duration(milliseconds: 500));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.cacheCleared)),
                );
              }
            },
            child: Text(s.clear),
          ),
        ],
      ),
    );
  }

  void _showResetProgressDialog() {
    final s = ref.read(appStringsProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.warning, color: Colors.orange),
          SizedBox(width: 8.w),
          Text(s.resetProgress),
        ]),
        content: Text(s.resetProgressDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator()),
              );
              try {
                final allStats = await ref.read(allBankStatsProvider.future);
                final notifier = ref.read(bankResetProvider.notifier);
                for (final stats in allStats) {
                  await notifier.resetBankProgress(stats.bankId);
                }
                ref.invalidate(overallStatsProvider);
                ref.invalidate(allBankStatsProvider);
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.allProgressReset), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: Text(s.reset),
          ),
        ],
      ),
    );
  }

  void _showDeleteDatabaseDialog() {
    final s = ref.read(appStringsProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(children: [
          Icon(Icons.error, color: Theme.of(context).colorScheme.error),
          SizedBox(width: 8.w),
          Text(s.deleteAllData),
        ]),
        content: Text(s.deleteAllDataDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(s.finalConfirm),
                  content: Text(s.finalConfirmContent),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(s.cancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: Text(s.confirmDelete),
                    ),
                  ],
                ),
              );
              if (confirmed == true && mounted) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const Center(child: CircularProgressIndicator()),
                );
                try {
                  await AppDatabase.deleteDatabase();
                  ref.invalidate(databaseProvider);
                  ref.invalidate(localBanksProvider);
                  ref.invalidate(overallStatsProvider);
                  ref.invalidate(allBankStatsProvider);
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.databaseDeleted), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$e'), backgroundColor: Colors.red),
                    );
                  }
                }
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(s.delete),
          ),
        ],
      ),
    );
  }

  void _showVersionInfo() {
    final s = ref.read(appStringsProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.versionDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_packageInfo != null) ...[
              _buildInfoRow(s.appNameLabel, _packageInfo!.appName),
              _buildInfoRow(s.packageName, _packageInfo!.packageName),
              _buildInfoRow(s.versionNumber, _packageInfo!.version),
              _buildInfoRow(s.buildNumber, _packageInfo!.buildNumber),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.ok),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    final s = ref.read(appStringsProvider);
    showAboutDialog(
      context: context,
      applicationName: s.appName,
      applicationVersion: _packageInfo?.version ?? '1.0.0',
      applicationIcon: Icon(
        Icons.school,
        size: 48.sp,
        color: Theme.of(context).colorScheme.primary,
      ),
      applicationLegalese: s.copyright,
      children: [
        SizedBox(height: 16.h),
        Text(s.aboutDescription),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80.w,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
