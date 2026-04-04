import 'package:flutter_test/flutter_test.dart';
import 'package:driving_quiz_app/l10n/app_strings.dart';

void main() {
  group('AppStrings', () {
    test('中文字符串返回中文', () {
      const s = AppStrings.zh;
      expect(s.appName, '驾考刷刷');
      expect(s.navBanks, '题库');
      expect(s.navStats, '统计');
      expect(s.navSettings, '设置');
      expect(s.cancel, '取消');
      expect(s.darkMode, '深色模式');
    });

    test('英文字符串返回英文', () {
      const s = AppStrings.en;
      expect(s.appName, 'DriveQuiz');
      expect(s.navBanks, 'Banks');
      expect(s.navStats, 'Stats');
      expect(s.navSettings, 'Settings');
      expect(s.cancel, 'Cancel');
      expect(s.darkMode, 'Dark Mode');
    });

    test('AppStrings.of 根据 locale 返回正确实例', () {
      expect(AppStrings.of('zh').navBanks, '题库');
      expect(AppStrings.of('zh-CN').navBanks, '题库');
      expect(AppStrings.of('en').navBanks, 'Banks');
      expect(AppStrings.of('en-US').navBanks, 'Banks');
    });

    test('含参数的字符串方法返回正确格式', () {
      const s = AppStrings.zh;
      expect(s.downloadSuccess('科目一'), '科目一 下载成功！');
      expect(s.downloadFailed('科目四'), '科目四 下载失败');
      expect(s.questionCount(100), '100 道题');
      expect(s.milestoneContent(50), contains('50%'));
      expect(s.allDoneContent(100), contains('100'));
      expect(s.streakTitle(5), contains('5'));
    });

    test('英文含参数字符串方法', () {
      const s = AppStrings.en;
      expect(s.downloadSuccess('Subject 1'), contains('Subject 1'));
      expect(s.questionCount(50), contains('50'));
      expect(s.milestoneContent(25), contains('25%'));
    });

    test('所有属性均非空', () {
      for (final s in [AppStrings.zh, AppStrings.en]) {
        expect(s.appName, isNotEmpty);
        expect(s.cancel, isNotEmpty);
        expect(s.confirm, isNotEmpty);
        expect(s.loading, isNotEmpty);
        expect(s.myBanks, isNotEmpty);
        expect(s.bankStore, isNotEmpty);
        expect(s.darkMode, isNotEmpty);
        expect(s.language, isNotEmpty);
        expect(s.statistics, isNotEmpty);
        expect(s.settingsTitle, isNotEmpty);
        expect(s.allDoneTitle, isNotEmpty);
        expect(s.continueQuiz, isNotEmpty);
        expect(s.restartQuiz, isNotEmpty);
        expect(s.backToList, isNotEmpty);
      }
    });
  });
}
