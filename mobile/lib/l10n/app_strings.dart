/// 应用多语言字符串定义
///
/// 支持中文简体（zh）和英文（en）
class AppStrings {
  final String locale;

  const AppStrings._(this.locale);

  static const AppStrings zh = AppStrings._('zh');
  static const AppStrings en = AppStrings._('en');

  static AppStrings of(String locale) {
    return locale.startsWith('en') ? en : zh;
  }

  // ─── 通用 ───
  String get appName => _s('驾考刷刷', 'DriveQuiz');
  String get cancel => _s('取消', 'Cancel');
  String get confirm => _s('确认', 'Confirm');
  String get delete => _s('删除', 'Delete');
  String get reset => _s('重置', 'Reset');
  String get retry => _s('重试', 'Retry');
  String get loading => _s('加载中...', 'Loading...');
  String get loadFailed => _s('加载失败', 'Load Failed');
  String get error => _s('错误', 'Error');
  String get success => _s('成功', 'Success');
  String get refresh => _s('刷新', 'Refresh');
  String get close => _s('关闭', 'Close');
  String get ok => _s('确定', 'OK');
  String get warning => _s('警告', 'Warning');

  // ─── 底部导航 ───
  String get navBanks => _s('题库', 'Banks');
  String get navStats => _s('统计', 'Stats');
  String get navSettings => _s('设置', 'Settings');

  // ─── 题库列表页 ───
  String get myBanks => _s('我的题库', 'My Banks');
  String get bankStore => _s('题库商店', 'Store');
  String get totalBanks => _s('题库', 'Banks');
  String get totalQuestions => _s('总题数', 'Questions');
  String get answered => _s('已答', 'Answered');
  String get accuracy => _s('正确率', 'Accuracy');
  String get noBanksTitle => _s('还没有题库', 'No Banks Yet');
  String get noBanksMessage => _s('去「题库商店」下载题库开始刷题吧！', 'Go to Store to download a bank!');
  String get noBanksAvailableTitle => _s('暂无可用题库', 'No Banks Available');
  String get noBanksAvailableMessage => _s('服务器上还没有题库，请稍后再试', 'No banks on server, please try later');
  String get connectionFailed => _s('连接失败', 'Connection Failed');
  String get backendHint => _s('无法连接到服务器，请检查网络或后端服务', 'Cannot connect to server, check network or backend');
  String get deleteBank => _s('确认删除', 'Confirm Delete');
  String deleteBankContent(String name) =>
      _s('确定要删除「$name」吗？\n\n删除后答题记录将保留。',
          'Delete "$name"?\n\nAnswer records will be kept.');
  String get bankDeleted => _s('题库已删除', 'Bank deleted');
  String downloadSuccess(String name) =>
      _s('$name 下载成功！', '$name downloaded!');
  String downloadFailed(String name) =>
      _s('$name 下载失败', '$name download failed');
  String get hasUpdate => _s('有更新', 'Update');
  String get downloaded => _s('已下载', 'Downloaded');
  String get download => _s('下载', 'Download');
  String get downloading => _s('下载中', 'Downloading');
  String questionCount(int n) => _s('$n 道题', '$n questions');
  String progressOf(int done, int total) => _s('已刷 $done / $total 题', '$done / $total done');
  String wrongCount(int n) => _s('错题 $n', 'Wrong: $n');
  String favoriteCount(int n) => _s('收藏 $n', 'Fav: $n');
  String accuracyValue(int v) => _s('正确率 $v%', 'Acc. $v%');

  // ─── 刷题页面 ───
  String get quizMode => _s('模式', 'Mode');
  String get modeSequential => _s('顺序', 'Sequential');
  String get modeRandom => _s('随机', 'Random');
  String get modeWrong => _s('错题', 'Wrong');
  String get modeFavorites => _s('收藏', 'Favorites');
  String get modeSelectTitle => _s('选择刷题模式', 'Select Mode');
  String get prevQuestion => _s('上一题', 'Previous');
  String get nextQuestion => _s('下一题', 'Next');
  String get skip => _s('跳过', 'Skip');
  String get submit => _s('确认', 'Submit');
  String get favorite => _s('收藏', 'Favorite');
  String get unfavorite => _s('已收藏', 'Favorited');
  String get mastered => _s('已掌握', 'Mastered');
  String get correct => _s('回答正确 ✓', 'Correct ✓');
  String get wrong => _s('回答错误 ✗', 'Wrong ✗');
  String get explanation => _s('答案解析', 'Explanation');
  String get answerCard => _s('答题卡', 'Answer Card');
  String get questionType_single => _s('单选题', 'Single');
  String get questionType_multiple => _s('多选题', 'Multiple');
  String get questionType_judge => _s('判断题', 'True/False');
  String progressLabel(int cur, int total) => _s('$cur / $total', '$cur / $total');
  String get bankNotFound => _s('题库不存在', 'Bank not found');
  String get initializing => _s('正在加载题目...', 'Loading questions...');
  String get noQuestionsInMode => _s('当前模式没有题目', 'No questions in this mode');
  String get noWrongQuestions => _s('暂无错题，继续保持！', 'No wrong questions, keep it up!');
  String get noFavorites => _s('暂无收藏题目', 'No favorites yet');
  String get addedToFavorites => _s('已添加到收藏', 'Added to favorites');
  String get removedFromFavorites => _s('已取消收藏', 'Removed from favorites');
  String get markedAsMastered => _s('已移出错题本', 'Removed from wrong list');

  // ─── 刷题完成 ───
  String get allDoneTitle => _s('恭喜完成！', 'All Done!');
  String allDoneContent(int total) =>
      _s('您已完成全部 $total 道题目', 'You finished all $total questions!');
  String get restartQuiz => _s('从头再刷', 'Restart');
  String get backToList => _s('返回题库', 'Back to Banks');

  // ─── 里程碑 & 连续答对 ───
  String milestoneTitle(int percent) => _s('太棒了！', 'Great Job!');
  String milestoneContent(int percent) =>
      _s('您已完成 $percent% 的题目\n继续加油！', 'You\'ve completed $percent%!\nKeep going!');
  String get continueQuiz => _s('继续刷题', 'Continue');
  String streakTitle(int count) => _s('🔥 连对 $count 题！', '🔥 $count in a row!');
  String streakContent(int count) => _s('保持手感！', 'Keep it up!');

  // ─── 统计页 ───
  String get statistics => _s('学习统计', 'Statistics');
  String get noStatsYet => _s('暂无统计数据', 'No stats yet');
  String get noStatsMessage => _s('下载题库并开始刷题后，这里将显示你的学习数据', 'Download a bank and start studying');
  String get totalAnswered => _s('已刷题', 'Answered');
  String get totalUnanswered => _s('未刷题', 'Unanswered');
  String get totalCorrect => _s('答对', 'Correct');
  String get totalWrong => _s('答错', 'Wrong');
  String get wrongQuestions => _s('错题', 'Wrong');
  String get favorites => _s('收藏', 'Favorites');
  String get overallAccuracy => _s('正确率', 'Accuracy');

  // ─── 设置页 ───
  String get settingsTitle => _s('设置', 'Settings');
  String get appearance => _s('外观设置', 'Appearance');
  String get darkMode => _s('深色模式', 'Dark Mode');
  String get darkModeOn => _s('已开启深色模式', 'Dark mode enabled');
  String get darkModeOff => _s('当前为浅色模式', 'Light mode active');
  String get switchedToDark => _s('已切换到深色模式', 'Switched to dark mode');
  String get switchedToLight => _s('已切换到浅色模式', 'Switched to light mode');
  String get language => _s('语言 / Language', 'Language / 语言');
  String get languageChinese => _s('中文', 'Chinese');
  String get languageEnglish => _s('English', 'English');
  String get languageTitle => _s('选择语言', 'Select Language');
  String get dataManagement => _s('数据管理', 'Data');
  String get fixStats => _s('修复统计数据', 'Fix Statistics');
  String get fixStatsDesc => _s('修复因重复答题导致的统计错误', 'Fix stats errors from duplicate answers');
  String get clearCache => _s('清除缓存', 'Clear Cache');
  String get clearCacheDesc => _s('清除临时文件和缓存数据', 'Clear temp files and cache');
  String get resetProgress => _s('重置所有进度', 'Reset All Progress');
  String get resetProgressDesc => _s('清除所有题库的答题记录', 'Clear all answer records');
  String get deleteAllData => _s('删除所有数据', 'Delete All Data');
  String get deleteAllDataDesc => _s('删除数据库，清空所有本地数据', 'Delete database and all local data');
  String get about => _s('关于', 'About');
  String get versionInfo => _s('版本信息', 'Version Info');
  String get aboutApp => _s('关于驾考刷刷', 'About DriveQuiz');
  String get aboutAppDesc => _s('了解应用详情', 'Learn about this app');
  String get feedback => _s('反馈与建议', 'Feedback');
  String get feedbackDesc => _s('帮助我们改进应用', 'Help us improve');
  String get feedbackComingSoon => _s('反馈功能开发中...', 'Feedback coming soon...');
  String get cacheCleared => _s('缓存已清除', 'Cache cleared');
  String get allProgressReset => _s('所有进度已重置', 'All progress reset');
  String get databaseDeleted => _s('数据库已删除', 'Database deleted');
  String get statsFixed => _s('统计数据已修复', 'Stats fixed');
  String get fixStatsDialogTitle => _s('修复统计数据', 'Fix Statistics');
  String get fixStatsDialogContent => _s(
    '检测到统计数据异常（正确率超过100%）。\n\n'
    '这是由于重复答题时统计累加错误导致的。\n\n'
    '点击"修复"将重新计算所有题库的统计数据。',
    'Stats anomaly detected (accuracy > 100%).\n\n'
    'Caused by duplicate answer counting.\n\n'
    'Tap Fix to recalculate all bank stats.',
  );
  String get fix => _s('修复', 'Fix');
  String get clearCacheDialogContent => _s(
    '确定要清除应用缓存吗？\n\n这不会删除你的学习数据。',
    'Clear app cache?\n\nYour study data will not be deleted.',
  );
  String get clear => _s('清除', 'Clear');
  String get resetProgressDialogContent => _s(
    '确定要重置所有题库的答题进度吗？\n\n此操作将：\n• 清除所有答题记录\n• 保留错题本\n• 保留收藏题目\n\n此操作不可恢复！',
    'Reset all bank progress?\n\nThis will:\n• Clear all answer records\n• Keep wrong question list\n• Keep favorites\n\nCannot be undone!',
  );
  String get deleteAllDataDialogContent => _s(
    '⚠️ 警告：此操作非常危险！\n\n确定要删除数据库吗？\n\n此操作将：\n• 删除所有题库\n• 删除所有答题记录\n• 删除所有错题和收藏\n• 删除所有统计数据\n\n数据将无法恢复！',
    '⚠️ WARNING: This is irreversible!\n\nDelete database?\n\nThis will:\n• Delete all banks\n• Delete all answer records\n• Delete all wrong/favorites\n• Delete all statistics\n\nCannot be recovered!',
  );
  String get finalConfirm => _s('最后确认', 'Final Confirm');
  String get finalConfirmContent => _s('真的要删除所有数据吗？此操作不可恢复！', 'Really delete all data? Cannot be undone!');
  String get confirmDelete => _s('确定删除', 'Confirm Delete');
  String get versionDialogTitle => _s('版本信息', 'Version Info');
  String get appNameLabel => _s('应用名称', 'App Name');
  String get packageName => _s('包名', 'Package');
  String get versionNumber => _s('版本号', 'Version');
  String get buildNumber => _s('构建号', 'Build');
  String get aboutDescription => _s(
    '驾考刷刷是一款帮助学员高效备考驾照的刷题应用。'
    '\n\n我们致力于提供：\n'
    '• 海量真题题库\n'
    '• 智能错题本\n'
    '• 详细答案解析\n'
    '• 学习进度追踪\n'
    '\n祝你早日拿到驾照！🚗',
    'DriveQuiz helps you prepare for your driving exam efficiently.'
    '\n\nWe provide:\n'
    '• Extensive question banks\n'
    '• Smart wrong-answer list\n'
    '• Detailed explanations\n'
    '• Progress tracking\n'
    '\nGood luck on your exam! 🚗',
  );
  String get copyright => _s('© 2026 驾考刷刷团队', '© 2026 DriveQuiz Team');

  // ─── 内部工具 ───
  String _s(String zh, String en) => locale.startsWith('en') ? en : zh;
}
