import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/puzzle_provider.dart';
import '../models/puzzle.dart';

class PuzzleCosmosPage extends ConsumerStatefulWidget {
  const PuzzleCosmosPage({super.key});

  @override
  ConsumerState<PuzzleCosmosPage> createState() => _PuzzleCosmosPageState();
}

class _PuzzleCosmosPageState extends ConsumerState<PuzzleCosmosPage> {
  String? _selectedCategory;

  final _categories = [
    {'value': null, 'label': '全部'},
    {'value': 'logic', 'label': '逻辑'},
    {'value': 'ethics', 'label': '伦理'},
    {'value': 'evidence', 'label': '证据'},
    {'value': 'problem', 'label': '问题'},
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(puzzleProvider.notifier).loadPuzzles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final puzzleState = ref.watch(puzzleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('谜题宇宙'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Column(
        children: [
          // 分类筛选
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat['value'];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(cat['label'] as String),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = cat['value'] as String?);
                      ref.read(puzzleProvider.notifier).loadPuzzles(
                        category: _selectedCategory,
                      );
                    },
                    selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                    checkmarkColor: AppTheme.primaryColor,
                  ),
                );
              },
            ),
          ),

          // 谜题列表
          Expanded(
            child: puzzleState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : puzzleState.puzzles.isEmpty
                    ? _EmptyState(onRefresh: () {
                        ref.read(puzzleProvider.notifier).loadPuzzles();
                      })
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: puzzleState.puzzles.length,
                        itemBuilder: (context, index) {
                          return _PuzzleCard(
                            puzzle: puzzleState.puzzles[index],
                            onTap: () => _openPuzzle(puzzleState.puzzles[index]),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('如何玩谜题宇宙？'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1. 选择一个谜题，开始你的探索'),
            SizedBox(height: 8),
            Text('2. 仔细阅读材料，用自己的思考回答问题'),
            SizedBox(height: 8),
            Text('3. 可以向AI助手提问获取提示'),
            SizedBox(height: 8),
            Text('4. 提交答案，获得评估和反馈'),
            SizedBox(height: 8),
            Text('5. 完成挑战，提升你的心智光谱！'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('明白了'),
          ),
        ],
      ),
    );
  }

  void _openPuzzle(Puzzle puzzle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PuzzleDetailPage(puzzle: puzzle),
      ),
    );
  }
}

class _PuzzleCard extends StatelessWidget {
  final Puzzle puzzle;
  final VoidCallback onTap;

  const _PuzzleCard({required this.puzzle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 图标
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getCategoryColor(puzzle.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(puzzle.category),
                  color: _getCategoryColor(puzzle.category),
                ),
              ),
              const SizedBox(width: 16),
              // 内容
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      puzzle.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      puzzle.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _Tag(label: puzzle.categoryLabel, color: _getCategoryColor(puzzle.category)),
                        const SizedBox(width: 8),
                        Text(puzzle.difficultyLabel, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textLight),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'logic': return AppTheme.primaryColor;
      case 'ethics': return const Color(0xFFEC4899);
      case 'evidence': return AppTheme.accentColor;
      case 'problem': return AppTheme.secondaryColor;
      default: return AppTheme.textSecondary;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'logic': return Icons.psychology;
      case 'ethics': return Icons.balance;
      case 'evidence': return Icons.science;
      case 'problem': return Icons.help;
      default: return Icons.extension;
    }
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.extension_off,
            size: 80,
            color: AppTheme.textLight.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '暂无谜题',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('刷新'),
          ),
        ],
      ),
    );
  }
}

// 谜题详情页
class PuzzleDetailPage extends ConsumerStatefulWidget {
  final Puzzle puzzle;

  const PuzzleDetailPage({super.key, required this.puzzle});

  @override
  ConsumerState<PuzzleDetailPage> createState() => _PuzzleDetailPageState();
}

class _PuzzleDetailPageState extends ConsumerState<PuzzleDetailPage> {
  final _answerController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    ref.read(puzzleProvider.notifier).startPuzzle(widget.puzzle.id);
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.puzzle.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 谜题描述
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb, color: AppTheme.secondaryColor),
                        const SizedBox(width: 8),
                        Text(
                          '挑战说明',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.puzzle.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 答题区域
            Text(
              '你的思考',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _answerController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: '在这里写下你的思考和答案...',
              ),
            ),
            const SizedBox(height: 20),

            // 提交按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitAnswer,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('提交答案'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先写下你的思考')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final result = await ref.read(puzzleProvider.notifier).submitAnswer(
        puzzleId: widget.puzzle.id,
        answer: _answerController.text,
      );

      if (mounted) {
        _showResultDialog(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showResultDialog(AnswerResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              result.correct ? Icons.celebration : Icons.thumb_up,
              color: result.correct ? AppTheme.accentColor : AppTheme.primaryColor,
            ),
            const SizedBox(width: 8),
            Text(result.correct ? '太棒了！' : '不错的思考！'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('得分: ${result.score}/100'),
            const SizedBox(height: 12),
            Text(result.feedback),
            if (result.explanation != null) ...[
              const SizedBox(height: 12),
              Text(
                result.explanation!,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('返回'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _answerController.clear();
            },
            child: const Text('再想想'),
          ),
        ],
      ),
    );
  }
}
