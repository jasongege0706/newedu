import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';

class MindSpectrumPage extends ConsumerWidget {
  const MindSpectrumPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: 从AuthProvider获取用户数据
    final spectrum = {
      'logic': 65,
      'empathy': 42,
      'creativity': 78,
      'critical': 55,
      'aesthetic': 88,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('心智光谱'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 光谱可视化
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      '你的独特光谱',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 200,
                      child: CustomPaint(
                        size: const Size(200, 200),
                        painter: _SpectrumPainter(spectrum),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _LegendItem(label: '逻辑力', color: AppTheme.primaryColor),
                        _LegendItem(label: '同理心', color: AppTheme.accentColor),
                        _LegendItem(label: '创造力', color: AppTheme.secondaryColor),
                        _LegendItem(label: '批判力', color: const Color(0xFFEC4899)),
                        _LegendItem(label: '审美力', color: const Color(0xFF8B5CF6)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 各维度详情
            ...spectrum.entries.map((entry) {
              return _SpectrumBar(
                label: _getLabel(entry.key),
                value: entry.value,
                color: _getColor(entry.key),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _getLabel(String key) {
    switch (key) {
      case 'logic': return '逻辑力';
      case 'empathy': return '同理心';
      case 'creativity': return '创造力';
      case 'critical': return '批判力';
      case 'aesthetic': return '审美力';
      default: return key;
    }
  }

  Color _getColor(String key) {
    switch (key) {
      case 'logic': return AppTheme.primaryColor;
      case 'empathy': return AppTheme.accentColor;
      case 'creativity': return AppTheme.secondaryColor;
      case 'critical': return const Color(0xFFEC4899);
      case 'aesthetic': return const Color(0xFF8B5CF6);
      default: return AppTheme.textSecondary;
    }
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendItem({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _SpectrumBar extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _SpectrumBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value / 100,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpectrumPainter extends CustomPainter {
  final Map<String, int> spectrum;

  _SpectrumPainter(this.spectrum);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    final colors = [
      AppTheme.primaryColor,
      AppTheme.accentColor,
      AppTheme.secondaryColor,
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    ];

    final values = spectrum.values.toList();
    final angleStep = 2 * 3.14159 / 5;

    // 绘制多边形
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final value = values[i] / 100;
      final angle = -3.14159 / 2 + i * angleStep;
      final x = center.dx + radius * value * cos(angle);
      final y = center.dy + radius * value * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // 填充
    final fillPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 描边
    final strokePaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, strokePaint);

    // 绘制顶点
    for (var i = 0; i < 5; i++) {
      final value = values[i] / 100;
      final angle = -3.14159 / 2 + i * angleStep;
      final x = center.dx + radius * value * cos(angle);
      final y = center.dy + radius * value * sin(angle);
      canvas.drawCircle(Offset(x, y), 6, Paint()..color = colors[i]);
    }
  }

  double cos(double x) => _cos(x);
  double sin(double x) => _sin(x);

  double _cos(double x) {
    x = x % (2 * 3.14159);
    double result = 1.0;
    double term = 1.0;
    for (int n = 1; n <= 10; n++) {
      term *= -x * x / ((2 * n - 1) * (2 * n));
      result += term;
    }
    return result;
  }

  double _sin(double x) {
    x = x % (2 * 3.14159);
    double result = x;
    double term = x;
    for (int n = 1; n <= 10; n++) {
      term *= -x * x / ((2 * n) * (2 * n + 1));
      result += term;
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
