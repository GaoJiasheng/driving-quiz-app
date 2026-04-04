import 'package:flutter_test/flutter_test.dart';
import 'package:driving_quiz_app/providers/quiz_provider.dart';
import 'package:driving_quiz_app/data/models/question.dart';
import 'package:driving_quiz_app/data/models/question_bank.dart';

List<Question> _makeQuestions(int count) {
  return List.generate(
    count,
    (i) => Question(
      id: 'q${i + 1}',
      questionType: QuestionType.single,
      question: '问题 ${i + 1}',
      options: ['A', 'B', 'C', 'D'],
      answer: [0],
      explanation: '解析 ${i + 1}',
      chapter: '章节',
    ),
  );
}

QuestionBank _makeBank(int questionCount) {
  return QuestionBank(
    id: 'test_bank',
    name: '测试题库',
    version: '1.0.0',
    totalQuestions: questionCount,
    language: 'zh-CN',
    questions: _makeQuestions(questionCount),
  );
}

void main() {
  group('QuizState 基本属性', () {
    late QuizState emptyState;

    setUp(() {
      emptyState = QuizState();
    });

    test('初始状态正确', () {
      expect(emptyState.questions, isEmpty);
      expect(emptyState.currentIndex, 0);
      expect(emptyState.userAnswers, isEmpty);
      expect(emptyState.showAnswer, false);
      expect(emptyState.isLoading, false);
      expect(emptyState.streakCount, 0);
      expect(emptyState.triggeredMilestones, isEmpty);
      expect(emptyState.pendingStreakCount, isNull);
      expect(emptyState.pendingMilestonePercent, isNull);
    });

    test('currentQuestion 在 questions 为空时返回 null', () {
      expect(emptyState.currentQuestion, isNull);
    });

    test('totalQuestions 等于 questions 长度', () {
      final questions = _makeQuestions(10);
      final state = QuizState(questions: questions);
      expect(state.totalQuestions, 10);
    });

    test('progress 计算正确', () {
      final questions = _makeQuestions(4);
      final state = QuizState(
        questions: questions,
        userAnswers: {'q1': [0], 'q2': [0]},
      );
      expect(state.progress, closeTo(0.5, 0.001));
    });

    test('isLastQuestion 在最后一题时为 true', () {
      final questions = _makeQuestions(3);
      final state = QuizState(questions: questions, currentIndex: 2);
      expect(state.isLastQuestion, true);
    });

    test('isFirstQuestion 在第一题时为 true', () {
      final state = QuizState(
        questions: _makeQuestions(3),
        currentIndex: 0,
      );
      expect(state.isFirstQuestion, true);
    });
  });

  group('QuizState copyWith', () {
    test('copyWith 保留未修改字段', () {
      final original = QuizState(
        questions: _makeQuestions(5),
        currentIndex: 2,
        showAnswer: true,
        streakCount: 3,
      );

      final copied = original.copyWith(currentIndex: 3);

      expect(copied.currentIndex, 3);
      expect(copied.showAnswer, true);
      expect(copied.streakCount, 3);
      expect(copied.questions.length, 5);
    });

    test('copyWith pendingStreakCount 可设置为 null', () {
      final state = QuizState(pendingStreakCount: 5);
      final cleared = state.copyWith(pendingStreakCount: null);
      expect(cleared.pendingStreakCount, isNull);
    });

    test('copyWith pendingMilestonePercent 可设置为 null', () {
      final state = QuizState(pendingMilestonePercent: 50);
      final cleared = state.copyWith(pendingMilestonePercent: null);
      expect(cleared.pendingMilestonePercent, isNull);
    });

    test('resetWrongQuestionIds 清空 wrongQuestionIds', () {
      final state = QuizState(wrongQuestionIds: {'q1', 'q2'});
      final reset = state.copyWith(resetWrongQuestionIds: true);
      expect(reset.wrongQuestionIds, isEmpty);
    });
  });

  group('QuizState.isCurrentCorrect', () {
    test('单选题答对返回 true', () {
      final questions = _makeQuestions(1);
      final state = QuizState(
        questions: questions,
        userAnswers: {'q1': [0]},
      );
      expect(state.isCurrentCorrect, true);
    });

    test('单选题答错返回 false', () {
      final questions = _makeQuestions(1);
      final state = QuizState(
        questions: questions,
        userAnswers: {'q1': [1]},
      );
      expect(state.isCurrentCorrect, false);
    });

    test('未答题返回 null', () {
      final state = QuizState(questions: _makeQuestions(1));
      expect(state.isCurrentCorrect, isNull);
    });
  });

  group('连续答对阈值常量', () {
    test('kStreakThresholds 包含正确的里程碑', () {
      expect(kStreakThresholds, contains(5));
      expect(kStreakThresholds, contains(10));
      expect(kStreakThresholds, contains(20));
    });

    test('kMilestonePercents 包含正确的百分比', () {
      expect(kMilestonePercents, contains(25));
      expect(kMilestonePercents, contains(50));
      expect(kMilestonePercents, contains(75));
      expect(kMilestonePercents, contains(100));
    });
  });
}
