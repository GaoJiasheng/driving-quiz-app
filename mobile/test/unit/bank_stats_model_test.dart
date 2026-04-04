import 'package:flutter_test/flutter_test.dart';
import 'package:driving_quiz_app/data/models/bank_stats.dart';
import 'package:driving_quiz_app/providers/stats_provider.dart';

void main() {
  group('BankStats 正确率计算', () {
    test('有答题记录时正确率计算正确', () {
      const stats = BankStats(
        bankId: 'test',
        bankName: '测试题库',
        totalQuestions: 100,
        answeredCount: 80,
        correctCount: 60,
        wrongCount: 20,
        wrongQuestionsCount: 15,
        favoritesCount: 10,
      );

      expect(stats.accuracy, closeTo(75.0, 0.001));
      expect(stats.completionRate, closeTo(0.8, 0.001));
    });

    test('未答题时正确率为 0', () {
      const stats = BankStats(
        bankId: 'test',
        bankName: '测试题库',
        totalQuestions: 100,
        answeredCount: 0,
        correctCount: 0,
        wrongCount: 0,
        wrongQuestionsCount: 0,
        favoritesCount: 0,
      );

      expect(stats.accuracy, 0.0);
      expect(stats.completionRate, 0.0);
    });

    test('全对时正确率为 100%', () {
      const stats = BankStats(
        bankId: 'test',
        bankName: '测试题库',
        totalQuestions: 50,
        answeredCount: 50,
        correctCount: 50,
        wrongCount: 0,
        wrongQuestionsCount: 0,
        favoritesCount: 5,
      );

      expect(stats.accuracy, closeTo(100.0, 0.001));
      expect(stats.completionRate, closeTo(1.0, 0.001));
    });

    test('总题数为 0 时不崩溃', () {
      const stats = BankStats(
        bankId: 'test',
        bankName: '空题库',
        totalQuestions: 0,
        answeredCount: 0,
        correctCount: 0,
        wrongCount: 0,
        wrongQuestionsCount: 0,
        favoritesCount: 0,
      );

      expect(stats.accuracy, 0.0);
      expect(stats.completionRate, 0.0);
    });

    test('别名属性正确映射', () {
      const stats = BankStats(
        bankId: 'test',
        bankName: '测试',
        totalQuestions: 10,
        answeredCount: 8,
        correctCount: 6,
        wrongCount: 2,
        wrongQuestionsCount: 1,
        favoritesCount: 3,
      );

      expect(stats.answeredQuestions, 8);
      expect(stats.correctAnswers, 6);
      expect(stats.wrongQuestions, 1);
      expect(stats.favorites, 3);
      expect(stats.unansweredCount, 2);
    });

    test('progressPercentage 正确计算', () {
      const stats = BankStats(
        bankId: 'test',
        bankName: '测试',
        totalQuestions: 100,
        answeredCount: 25,
        correctCount: 20,
        wrongCount: 5,
        wrongQuestionsCount: 4,
        favoritesCount: 2,
      );

      expect(stats.progressPercentage, closeTo(25.0, 0.001));
    });
  });

  group('OverallStats 汇总统计', () {
    test('overallAccuracy 字段直接使用', () {
      final stats = OverallStats(
        totalBanks: 3,
        completedBanks: 1,
        totalQuestions: 250,
        answeredQuestions: 100,
        correctAnswers: 80,
        overallAccuracy: 80.0,
        totalWrongQuestions: 20,
        totalFavorites: 5,
      );

      expect(stats.overallAccuracy, 80.0);
      expect(stats.completionRate, closeTo(0.4, 0.001));
      expect(stats.bankCompletionRate, closeTo(1.0 / 3, 0.001));
    });

    test('无题库时 completionRate 为 0', () {
      final stats = OverallStats(
        totalBanks: 0,
        completedBanks: 0,
        totalQuestions: 0,
        answeredQuestions: 0,
        correctAnswers: 0,
        overallAccuracy: 0.0,
        totalWrongQuestions: 0,
        totalFavorites: 0,
      );

      expect(stats.completionRate, 0.0);
      expect(stats.bankCompletionRate, 0.0);
    });
  });
}
