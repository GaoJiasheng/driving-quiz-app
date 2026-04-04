import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../providers/quiz_provider.dart';
import '../../providers/bank_provider.dart';
import '../../providers/locale_provider.dart';
import 'widgets/question_card.dart';
import 'widgets/quiz_bottom_bar.dart';
import 'widgets/quiz_drawer.dart';

/// 刷题页面
/// 
/// 核心刷题功能页面
class QuizPage extends ConsumerStatefulWidget {
  final String bankId;
  final QuizMode mode;

  const QuizPage({
    super.key,
    required this.bankId,
    this.mode = QuizMode.sequential,
  });

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  PageController? _pageController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // 在下一帧初始化刷题
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeQuiz();
    });
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> _initializeQuiz() async {
    if (_isInitialized) return;

    try {
      print('🔍 开始初始化刷题，题库ID: ${widget.bankId}, 模式: ${widget.mode}');
      
      // 获取题库
      final bank = await ref.read(bankByIdProvider(widget.bankId).future);
      print('📚 题库加载结果: ${bank?.name}, 题目数: ${bank?.questions?.length}');

      if (bank != null && mounted) {
        // 开始刷题
        final quizNotifier = ref.read(quizProvider.notifier);
        await quizNotifier.startQuiz(bank, mode: widget.mode);
        
        // 初始化PageController
        final quizState = ref.read(quizProvider);
        print('✅ 刷题初始化完成，题目数: ${quizState.questions.length}');
        _pageController = PageController(initialPage: quizState.currentIndex);
        
        if (mounted) {
          setState(() => _isInitialized = true);
        }
      } else if (mounted) {
        // 题库不存在，返回
        print('❌ 题库不存在');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('题库不存在')),
        );
        Navigator.of(context).pop(true); // 返回并刷新统计
      }
    } catch (e, stack) {
      print('❌ 初始化刷题失败: $e');
      print('Stack trace: $stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载失败: $e')),
        );
        Navigator.of(context).pop(true); // 返回并刷新统计
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);

    // ── 情感化激励：监听连续答对 / 里程碑 ──
    ref.listen<QuizState>(quizProvider, (prev, next) {
      if (!mounted) return;
      // 连续答对激励
      if (next.pendingStreakCount != null &&
          next.pendingStreakCount != prev?.pendingStreakCount) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showStreakSnackbar(next.pendingStreakCount!);
          ref.read(quizProvider.notifier).clearPendingRewards();
        });
      }
      // 里程碑提示
      if (next.pendingMilestonePercent != null &&
          next.pendingMilestonePercent != prev?.pendingMilestonePercent) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            if (next.pendingMilestonePercent == 100) {
              _showCompletionDialog();
            } else {
              _showMilestoneDialog(next.pendingMilestonePercent!);
            }
          }
          ref.read(quizProvider.notifier).clearPendingRewards();
        });
      }
    });

    // 同步PageController的页面到当前题目索引
    if (_isInitialized &&
        _pageController != null &&
        _pageController!.hasClients &&
        _pageController!.page?.round() != quizState.currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController != null && _pageController!.hasClients) {
          _pageController!.jumpToPage(quizState.currentIndex);
        }
      });
    }

    // 加载中
    if (quizState.isLoading || !_isInitialized || _pageController == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('加载中...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // 错误
    if (quizState.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('错误')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64.sp,
                color: Theme.of(context).colorScheme.error,
              ),
              SizedBox(height: 16.h),
              Text(quizState.error!),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true), // 返回并刷新统计
                child: const Text('返回'),
              ),
            ],
          ),
        ),
      );
    }

    // 没有题目
    if (quizState.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('提示')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.quiz,
                size: 64.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(height: 16.h),
              Text(
                _getEmptyMessage(widget.mode),
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true), // 返回并刷新统计
                child: const Text('返回'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // 直接重置并返回，不需要确认
            ref.read(quizProvider.notifier).reset();
            Navigator.of(context).pop(true); // 返回并刷新统计
          },
        ),
        title: Text(
          quizState.bank?.name ?? '刷题',
          style: const TextStyle(fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          // 答题卡按钮
          IconButton(
            icon: const Icon(Icons.grid_view),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
            tooltip: '答题卡',
          ),
        ],
      ),
      endDrawer: const QuizDrawer(),
      body: Column(
        children: [
          // 进度条
          _buildProgressBar(quizState),

          // 题目卡片
          Expanded(
            child: PageView.builder(
              itemCount: quizState.totalQuestions,
              controller: _pageController!,
              onPageChanged: (index) {
                ref.read(quizProvider.notifier).goToQuestion(index);
              },
              itemBuilder: (context, index) {
                return QuestionCard(
                  key: ValueKey(quizState.questions[index].id), // 添加key避免状态复用
                  question: quizState.questions[index],
                  questionNumber: index + 1,
                  totalQuestions: quizState.totalQuestions,
                );
              },
            ),
          ),

          // 底部操作栏
          const QuizBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressBar(QuizState quizState) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '进度: ${quizState.currentIndex + 1}/${quizState.totalQuestions}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '已答: ${quizState.answeredCount}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: (quizState.currentIndex + 1) / quizState.totalQuestions,
              minHeight: 4.h,
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _getEmptyMessage(QuizMode mode) {
    final s = ref.read(appStringsProvider);
    switch (mode) {
      case QuizMode.wrongQuestions:
        return s.noWrongQuestions;
      case QuizMode.favorites:
        return s.noFavorites;
      default:
        return s.noQuestionsInMode;
    }
  }

  /// 连续答对激励 Snackbar
  void _showStreakSnackbar(int count) {
    final s = ref.read(appStringsProvider);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Text('🔥', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8.w),
            Text(
              s.streakTitle(count),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Colors.deepOrange,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  /// 里程碑对话框（25% / 50% / 75%）
  void _showMilestoneDialog(int percent) {
    final s = ref.read(appStringsProvider);
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Column(
          children: [
            Text(
              percent <= 25 ? '🌱' : percent <= 50 ? '🌿' : '🌳',
              style: TextStyle(fontSize: 40.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              s.milestoneTitle(percent),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
            ),
          ],
        ),
        content: Text(
          s.milestoneContent(percent),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.continueQuiz),
          ),
        ],
      ),
    );
  }

  /// 完成庆祝对话框（100%）
  void _showCompletionDialog() {
    final s = ref.read(appStringsProvider);
    final quizState = ref.read(quizProvider);
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Column(
          children: [
            Text('🎉', style: TextStyle(fontSize: 48.sp)),
            SizedBox(height: 8.h),
            Text(
              s.allDoneTitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.sp),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.allDoneContent(quizState.totalQuestions),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            _buildCompletionStat(
              s.totalCorrect,
              '${quizState.userAnswers.length}',
              Colors.green,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(quizProvider.notifier).reset();
              Navigator.of(context).pop(true);
            },
            child: Text(s.backToList),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              // 重新从头开始
              final bank = quizState.bank;
              if (bank != null) {
                await ref
                    .read(quizProvider.notifier)
                    .startQuiz(bank, mode: quizState.mode);
              }
            },
            child: Text(s.restartQuiz),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionStat(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
          SizedBox(width: 8.w),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18.sp)),
        ],
      ),
    );
  }
}
