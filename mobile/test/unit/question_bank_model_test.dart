import 'package:flutter_test/flutter_test.dart';
import 'package:driving_quiz_app/data/models/question_bank.dart';
import 'package:driving_quiz_app/data/models/question.dart';

void main() {
  group('QuestionBank 模型', () {
    final bank = QuestionBank(
      id: 'cn_subject1_v1',
      name: '中国驾照科目一',
      version: '1.0.0',
      description: '科目一题库',
      totalQuestions: 100,
      language: 'zh-CN',
      questions: [
        Question(
          id: 's1_001',
          questionType: QuestionType.single,
          question: '测试题目',
          options: ['A', 'B', 'C', 'D'],
          answer: [0],
          explanation: '测试解析',
          chapter: '章节一',
        ),
      ],
    );

    test('属性正确赋值', () {
      expect(bank.id, 'cn_subject1_v1');
      expect(bank.name, '中国驾照科目一');
      expect(bank.version, '1.0.0');
      expect(bank.totalQuestions, 100);
      expect(bank.language, 'zh-CN');
      expect(bank.questions?.length, 1);
    });

    test('copyWith 正确修改字段', () {
      final updated = bank.copyWith(version: '2.0.0', totalQuestions: 200);
      expect(updated.version, '2.0.0');
      expect(updated.totalQuestions, 200);
      expect(updated.id, bank.id);
    });

    test('Equatable 相等比较', () {
      final bank2 = bank.copyWith();
      expect(bank, equals(bank2));
    });

    test('JSON 序列化', () {
      final json = bank.toJson();
      expect(json['id'], 'cn_subject1_v1');
      expect(json['name'], '中国驾照科目一');
      expect(json['version'], '1.0.0');
      expect(json['total_questions'], 100);
    });

    test('JSON 反序列化', () {
      final json = bank.toJson();
      final decoded = QuestionBank.fromJson(json);
      expect(decoded.id, bank.id);
      expect(decoded.name, bank.name);
      expect(decoded.version, bank.version);
    });
  });

  group('QuestionBankInfo 模型', () {
    final info = QuestionBankInfo(
      id: 'demo_bank',
      name: '示例题库',
      description: '用于测试',
      totalQuestions: 50,
      version: '1.0.0',
      language: 'zh-CN',
      sizeBytes: 102400,
    );

    test('属性正确赋值', () {
      expect(info.id, 'demo_bank');
      expect(info.totalQuestions, 50);
      expect(info.sizeBytes, 102400);
    });

    test('JSON 序列化包含正确的键名', () {
      final json = info.toJson();
      expect(json.containsKey('total_questions'), true);
    });
  });

  group('Question 模型', () {
    test('QuestionType 枚举正确', () {
      expect(QuestionType.single.name, 'single');
      expect(QuestionType.multiple.name, 'multiple');
      expect(QuestionType.judge.name, 'judge');
    });

    test('单选题属性', () {
      final q = Question(
        id: 'q1',
        questionType: QuestionType.single,
        question: '题目内容',
        options: ['A', 'B'],
        answer: [0],
        explanation: '解析',
        chapter: '章节',
      );
      expect(q.id, 'q1');
      expect(q.questionType, QuestionType.single);
      expect(q.answer, [0]);
    });

    test('多选题多个正确答案', () {
      final q = Question(
        id: 'q2',
        questionType: QuestionType.multiple,
        question: '多选题',
        options: ['A', 'B', 'C', 'D'],
        answer: [0, 2],
        explanation: '解析',
        chapter: '章节',
      );
      expect(q.answer.length, 2);
      expect(q.answer, containsAll([0, 2]));
    });

    test('JSON 序列化与反序列化', () {
      final q = Question(
        id: 'q_test',
        questionType: QuestionType.judge,
        question: '判断题',
        options: ['正确', '错误'],
        answer: [0],
        explanation: '解析',
        chapter: '章节',
      );
      final json = q.toJson();
      final decoded = Question.fromJson(json);
      expect(decoded.id, q.id);
      expect(decoded.questionType, QuestionType.judge);
      expect(decoded.answer, [0]);
    });
  });
}
