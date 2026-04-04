import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driving_quiz_app/features/quiz/widgets/option_item.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('OptionItem Widget 测试', () {
    testWidgets('显示正确的选项标签（A/B/C/D）', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项A内容',
          optionIndex: 0,
          isSelected: false,
        ),
      ));

      expect(find.text('A'), findsOneWidget);
      expect(find.text('选项A内容'), findsOneWidget);
    });

    testWidgets('第二个选项显示 B', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项B内容',
          optionIndex: 1,
          isSelected: false,
        ),
      ));

      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('未选中状态无勾选图标', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项',
          optionIndex: 0,
          isSelected: false,
        ),
      ));

      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
    });

    testWidgets('选中状态显示选中图标', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项',
          optionIndex: 0,
          isSelected: true,
        ),
      ));

      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('正确答案显示 check_circle 图标', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项',
          optionIndex: 0,
          isSelected: true,
          isCorrect: true,
        ),
      ));

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('错误答案显示 cancel 图标', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项',
          optionIndex: 1,
          isSelected: true,
          isCorrect: false,
          isWrong: true,
        ),
      ));

      expect(find.byIcon(Icons.cancel), findsOneWidget);
    });

    testWidgets('onTap 为 null 时不响应点击', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项',
          optionIndex: 0,
          isSelected: false,
          onTap: null,
        ),
      ));

      await tester.tap(find.byType(InkWell).first);
      expect(tapped, false);
    });

    testWidgets('onTap 提供时响应点击', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '选项',
          optionIndex: 0,
          isSelected: false,
          onTap: () => tapped = true,
        ),
      ));

      await tester.tap(find.byType(InkWell).first);
      expect(tapped, true);
    });

    testWidgets('包含 Semantics 语义标签', (tester) async {
      await tester.pumpWidget(_wrap(
        OptionItem(
          option: '驾驶员应礼让行人',
          optionIndex: 0,
          isSelected: false,
        ),
      ));

      final semantics = tester.getSemantics(find.byType(Semantics).first);
      expect(semantics.label, contains('选项 A'));
      expect(semantics.label, contains('驾驶员应礼让行人'));
    });
  });
}
