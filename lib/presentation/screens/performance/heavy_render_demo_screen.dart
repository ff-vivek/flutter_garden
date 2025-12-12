import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

/// 🔥 SUPER HEAVY PERFORMANCE DEMO: "The Nightmare Feed"
///
/// This screen demonstrates EXTREME rendering costs with:
/// - Multiple stacked BackdropFilters (blur on blur on blur)
/// - 10+ layered shadows per card
/// - Custom painters with complex math
/// - Animated shimmer effects
/// - Nested ClipPaths with complex shapes
/// - Multiple gradient overlays
/// - Opacity layers (each creates a new compositing layer)
///
/// The optimization shows how RepaintBoundary and strategic widget
/// isolation can tame even the most expensive UI.
class HeavyRenderDemoScreen extends StatefulWidget {
  const HeavyRenderDemoScreen({super.key});

  @override
  State<HeavyRenderDemoScreen> createState() => _HeavyRenderDemoScreenState();
}

class _HeavyRenderDemoScreenState extends State<HeavyRenderDemoScreen>
    with SingleTickerProviderStateMixin {
  bool _showOptimized = false;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('🔥 Heavy Render Demo', style: text.titleLarge?.semiBold),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
            tooltip: 'About this demo',
          ),
        ],
      ),
      body: Column(
        children: [
          // Toggle and info panel
          Container(
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: _showOptimized ? Colors.green : Colors.red,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      _showOptimized
                          ? Icons.rocket_launch
                          : Icons.local_fire_department,
                      color: _showOptimized ? Colors.green : Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showOptimized
                                ? 'OPTIMIZED Mode'
                                : 'NIGHTMARE Mode 🔥',
                            style: text.titleMedium?.semiBold.withColor(
                              _showOptimized ? Colors.green : Colors.red,
                            ),
                          ),
                          Text(
                            _showOptimized
                                ? 'Heavy elements cached, only counters repaint'
                                : 'Everything repaints every frame!',
                            style:
                                text.bodySmall?.withColor(cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _showOptimized,
                      onChanged: (v) => setState(() => _showOptimized = v),
                      activeColor: Colors.green,
                      inactiveTrackColor: Colors.red.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                // Stats panel
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatChip(
                        icon: Icons.layers,
                        label: 'Shadows',
                        value: '10+',
                        color: Colors.purple,
                      ),
                      _StatChip(
                        icon: Icons.blur_on,
                        label: 'Blur Layers',
                        value: '3',
                        color: Colors.blue,
                      ),
                      _StatChip(
                        icon: Icons.gradient,
                        label: 'Gradients',
                        value: '5+',
                        color: Colors.orange,
                      ),
                      _StatChip(
                        icon: Icons.auto_awesome,
                        label: 'Shimmers',
                        value: '∞',
                        color: Colors.pink,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Warning banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            color: Colors.red.shade100,
            child: Row(
              children: [
                Icon(Icons.warning_amber, size: 18, color: Colors.red.shade700),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '⚠️ This demo may cause frame drops! Enable "Highlight Repaints" to see the chaos.',
                    style: text.bodySmall?.withColor(Colors.red.shade700),
                  ),
                ),
              ],
            ),
          ),

          // Heavy cards list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: 20,
              itemBuilder: (context, index) {
                final data = _heavyCardData[index % _heavyCardData.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: _showOptimized
                      ? OptimizedHeavyCard(
                          data: data,
                          shimmerAnimation: _shimmerController,
                        )
                      : NaiveHeavyCard(
                          data: data,
                          shimmerAnimation: _shimmerController,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🔥 Heavy Render Demo'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'This is an EXTREME example!',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
              SizedBox(height: 8),
              Text(
                'Each card has:\n'
                '• 10+ stacked box shadows\n'
                '• 3 nested BackdropFilters (blur on blur)\n'
                '• 5+ gradient overlays\n'
                '• Animated shimmer effect\n'
                '• Complex clip paths\n'
                '• Multiple opacity layers\n'
                '• Custom painted patterns',
              ),
              SizedBox(height: 16),
              Text(
                'Nightmare Mode:',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
              SizedBox(height: 4),
              Text(
                'A counter updates every 100ms, causing the ENTIRE card '
                'to rebuild. All shadows, blurs, and effects re-render!',
              ),
              SizedBox(height: 16),
              Text(
                'Optimized Mode:',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
              ),
              SizedBox(height: 4),
              Text(
                'The counter is isolated with RepaintBoundary. '
                'Heavy visuals are cached and never re-rendered!',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// STAT CHIP
// =============================================================================

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 12,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// SAMPLE DATA
// =============================================================================

class _HeavyCardData {
  final String title;
  final String subtitle;
  final String stats;
  final List<Color> primaryColors;
  final List<Color> secondaryColors;
  final IconData icon;

  const _HeavyCardData({
    required this.title,
    required this.subtitle,
    required this.stats,
    required this.primaryColors,
    required this.secondaryColors,
    required this.icon,
  });
}

final List<_HeavyCardData> _heavyCardData = [
  _HeavyCardData(
    title: 'Quantum Rendering',
    subtitle: 'Breaking the frame budget since 2024',
    stats: '∞ layers',
    primaryColors: [const Color(0xFF667eea), const Color(0xFF764ba2)],
    secondaryColors: [const Color(0xFFf093fb), const Color(0xFFf5576c)],
    icon: Icons.blur_circular,
  ),
  _HeavyCardData(
    title: 'Shadow Cascade',
    subtitle: 'When 1 shadow is not enough, add 10 more',
    stats: '10 shadows',
    primaryColors: [const Color(0xFF11998e), const Color(0xFF38ef7d)],
    secondaryColors: [const Color(0xFF00d2ff), const Color(0xFF3a7bd5)],
    icon: Icons.layers,
  ),
  _HeavyCardData(
    title: 'Blur Inception',
    subtitle: 'Blur inside blur inside blur',
    stats: '3x blur',
    primaryColors: [const Color(0xFFfc4a1a), const Color(0xFFf7b733)],
    secondaryColors: [const Color(0xFFff6b6b), const Color(0xFFfeca57)],
    icon: Icons.blur_on,
  ),
  _HeavyCardData(
    title: 'Gradient Overload',
    subtitle: 'Every pixel is a gradient calculation',
    stats: '5 gradients',
    primaryColors: [const Color(0xFF4776E6), const Color(0xFF8E54E9)],
    secondaryColors: [const Color(0xFFa18cd1), const Color(0xFFfbc2eb)],
    icon: Icons.gradient,
  ),
  _HeavyCardData(
    title: 'The Shimmer Tsunami',
    subtitle: 'Continuous animation, continuous pain',
    stats: '60 FPS',
    primaryColors: [const Color(0xFFee0979), const Color(0xFFff6a00)],
    secondaryColors: [const Color(0xFFff0844), const Color(0xFFffb199)],
    icon: Icons.auto_awesome,
  ),
  _HeavyCardData(
    title: 'Opacity Nightmare',
    subtitle: 'Creating compositing layers like candy',
    stats: '4 layers',
    primaryColors: [const Color(0xFF00b4db), const Color(0xFF0083b0)],
    secondaryColors: [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
    icon: Icons.opacity,
  ),
];

// =============================================================================
// NAIVE HEAVY CARD (NIGHTMARE MODE)
// =============================================================================

/// 🔥 NIGHTMARE MODE: Everything rebuilds on every tick!
class NaiveHeavyCard extends StatefulWidget {
  final _HeavyCardData data;
  final AnimationController shimmerAnimation;

  const NaiveHeavyCard({
    super.key,
    required this.data,
    required this.shimmerAnimation,
  });

  @override
  State<NaiveHeavyCard> createState() => _NaiveHeavyCardState();
}

class _NaiveHeavyCardState extends State<NaiveHeavyCard> {
  late Timer _timer;
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    // Update counter every 100ms - triggers full rebuild!
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      setState(() => _counter++); // 🔴 This rebuilds EVERYTHING!
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🔴 ALL of this rebuilds 10 times per second!
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // 🔴 EXPENSIVE: 10 box shadows!
        boxShadow: [
          for (int i = 0; i < 10; i++)
            BoxShadow(
              color: widget.data.primaryColors.first
                  .withValues(alpha: 0.1 + (i * 0.03)),
              blurRadius: 10.0 + (i * 5),
              offset: Offset(0, 5.0 + (i * 2)),
              spreadRadius: i.toDouble(),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Layer 1: Base gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.data.primaryColors,
                ),
              ),
            ),

            // Layer 2: Secondary gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    widget.data.secondaryColors.first.withValues(alpha: 0.5),
                    widget.data.secondaryColors.last.withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),

            // Layer 3: First blur layer
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.transparent),
            ),

            // Layer 4: Pattern overlay with custom painter
            CustomPaint(
              painter: _HeavyPatternPainter(
                color: Colors.white.withValues(alpha: 0.1),
              ),
              size: Size.infinite,
            ),

            // Layer 5: Radial gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 1.5,
                  colors: [
                    Colors.white.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Layer 6: Second blur layer (blur on blur!)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Container(color: Colors.transparent),
              ),
            ),

            // Layer 7: Animated shimmer effect
            AnimatedBuilder(
              animation: widget.shimmerAnimation,
              builder: (context, child) {
                return ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.3),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: [
                        (widget.shimmerAnimation.value - 0.3).clamp(0.0, 1.0),
                        widget.shimmerAnimation.value,
                        (widget.shimmerAnimation.value + 0.3).clamp(0.0, 1.0),
                      ],
                      transform: GradientRotation(math.pi / 4),
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.srcATop,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.1),
                          Colors.white.withValues(alpha: 0.2),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // Layer 8: Glass morphism container
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon with multiple shadows
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            boxShadow: [
                              for (int i = 0; i < 5; i++)
                                BoxShadow(
                                  color: widget.data.primaryColors.first
                                      .withValues(alpha: 0.2),
                                  blurRadius: 5.0 + (i * 3),
                                  spreadRadius: i.toDouble(),
                                ),
                            ],
                          ),
                          child: Icon(
                            widget.data.icon,
                            color: Colors.white,
                            size: 32,
                            shadows: const [
                              Shadow(color: Colors.black26, blurRadius: 10),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.data.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(color: Colors.black38, blurRadius: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.data.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        // 🔴 THE CULPRIT: This counter update causes full rebuild!
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            'Updates: $_counter', // 👈 Only this changes!
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Layer 9: Top highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 80,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// OPTIMIZED HEAVY CARD
// =============================================================================

/// ✅ OPTIMIZED: Heavy visuals are cached, only counter repaints
class OptimizedHeavyCard extends StatelessWidget {
  final _HeavyCardData data;
  final AnimationController shimmerAnimation;

  const OptimizedHeavyCard({
    super.key,
    required this.data,
    required this.shimmerAnimation,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ This build() runs once! All heavy visuals are cached.
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // ✅ CACHED: 10 box shadows computed once
        boxShadow: [
          for (int i = 0; i < 10; i++)
            BoxShadow(
              color:
                  data.primaryColors.first.withValues(alpha: 0.1 + (i * 0.03)),
              blurRadius: 10.0 + (i * 5),
              offset: Offset(0, 5.0 + (i * 2)),
              spreadRadius: i.toDouble(),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Layer 1: Base gradient - CACHED
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: data.primaryColors,
                ),
              ),
            ),

            // Layer 2: Secondary gradient overlay - CACHED
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    data.secondaryColors.first.withValues(alpha: 0.5),
                    data.secondaryColors.last.withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),

            // Layer 3: First blur layer - CACHED
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.transparent),
            ),

            // Layer 4: Pattern overlay - CACHED
            CustomPaint(
              painter: _HeavyPatternPainter(
                color: Colors.white.withValues(alpha: 0.1),
              ),
              size: Size.infinite,
            ),

            // Layer 5: Radial gradient overlay - CACHED
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 1.5,
                  colors: [
                    Colors.white.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Layer 6: Second blur layer - CACHED
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Container(color: Colors.transparent),
              ),
            ),

            // Layer 7: Animated shimmer - Uses RepaintBoundary
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: shimmerAnimation,
                builder: (context, child) {
                  return ShaderMask(
                    shaderCallback: (bounds) {
                      return LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.3),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: [
                          (shimmerAnimation.value - 0.3).clamp(0.0, 1.0),
                          shimmerAnimation.value,
                          (shimmerAnimation.value + 0.3).clamp(0.0, 1.0),
                        ],
                        transform: GradientRotation(math.pi / 4),
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.srcATop,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.1),
                            Colors.white.withValues(alpha: 0.2),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Layer 8: Glass morphism container with isolated counter
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon with multiple shadows - CACHED
                        _HeavyIcon(
                          icon: data.icon,
                          accentColor: data.primaryColors.first,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(color: Colors.black38, blurRadius: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        // ✅ THE FIX: Counter isolated with RepaintBoundary
                        RepaintBoundary(
                          child: _IsolatedCounter(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Layer 9: Top highlight - CACHED
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 80,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// HELPER WIDGETS
// =============================================================================

/// Heavy icon with multiple shadows - isolated as separate widget
class _HeavyIcon extends StatelessWidget {
  final IconData icon;
  final Color accentColor;

  const _HeavyIcon({required this.icon, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        boxShadow: [
          for (int i = 0; i < 5; i++)
            BoxShadow(
              color: accentColor.withValues(alpha: 0.2),
              blurRadius: 5.0 + (i * 3),
              spreadRadius: i.toDouble(),
            ),
        ],
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 32,
        shadows: const [
          Shadow(color: Colors.black26, blurRadius: 10),
        ],
      ),
    );
  }
}

/// ✅ Isolated counter - only this widget updates every 100ms
class _IsolatedCounter extends StatefulWidget {
  const _IsolatedCounter();

  @override
  State<_IsolatedCounter> createState() => _IsolatedCounterState();
}

class _IsolatedCounterState extends State<_IsolatedCounter> {
  late Timer _timer;
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      setState(() => _counter++); // ✅ Only rebuilds this tiny widget!
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        'Updates: $_counter',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTER - HEAVY PATTERN
// =============================================================================

/// Custom painter that draws an expensive dot pattern
class _HeavyPatternPainter extends CustomPainter {
  final Color color;

  _HeavyPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const spacing = 20.0;
    const radius = 2.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeavyPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

