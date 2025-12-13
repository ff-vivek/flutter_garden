import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

/// Performance Demo: "The Expensive Time Card"
///
/// This screen demonstrates the difference between a naive implementation
/// that causes full repaints vs an optimized implementation that isolates
/// expensive rendering operations.
///
/// Use "Highlight Repaints" in DevTools to see the difference:
/// - Bad cards: Entire card flashes every second (expensive shadow/gradient repaints)
/// - Optimized cards: Only the timer text flashes (minimal repaints)
class PerformanceDemoScreen extends StatefulWidget {
  const PerformanceDemoScreen({super.key});

  @override
  State<PerformanceDemoScreen> createState() => _PerformanceDemoScreenState();
}

class _PerformanceDemoScreenState extends State<PerformanceDemoScreen> {
  bool _showOptimized = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Performance Demo', style: text.titleLarge?.semiBold),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
            tooltip: 'How to use this demo',
          ),
        ],
      ),
      body: Column(
        children: [
          // Toggle between implementations
          Container(
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      _showOptimized ? Icons.speed : Icons.warning_amber,
                      color: _showOptimized ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      _showOptimized ? 'OPTIMIZED Mode' : 'NAIVE Mode (Bad)',
                      style: text.titleMedium?.semiBold.withColor(
                        _showOptimized ? Colors.green : Colors.orange,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: _showOptimized,
                      onChanged: (v) => setState(() => _showOptimized = v),
                      activeColor: Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _showOptimized
                      ? '✅ Only the timer repaints. Shadows & gradients are cached.'
                      : '❌ Entire card repaints every second. Expensive shadows redraw!',
                  style: text.bodySmall?.withColor(cs.onSurfaceVariant),
                ),
              ],
            ),
          ),

          // Instruction banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            color: cs.primaryContainer,
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    size: 18, color: cs.onPrimaryContainer),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Enable "Highlight Repaints" in DevTools to see the difference!',
                    style: text.bodySmall?.withColor(cs.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),

          // Event cards list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: 50,
              itemBuilder: (context, index) {
                final eventData = _sampleEvents[index % _sampleEvents.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _showOptimized
                      ? OptimizedEventCard(
                          eventName: eventData.name,
                          eventDescription: eventData.description,
                          targetTime: eventData.targetTime,
                          gradientColors: eventData.colors,
                          avatarLetter: eventData.avatarLetter,
                        )
                      : NaiveEventCard(
                          eventName: eventData.name,
                          eventDescription: eventData.description,
                          targetTime: eventData.targetTime,
                          gradientColors: eventData.colors,
                          avatarLetter: eventData.avatarLetter,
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
        title: const Text('🎯 Performance Demo'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'The Problem:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'When a timer updates, the naive implementation rebuilds the entire card, '
                'causing expensive shadows and gradients to re-render every second.',
              ),
              SizedBox(height: 16),
              Text(
                'The Solution:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '1. Use const constructors for static parts\n'
                '2. Wrap changing widgets with RepaintBoundary\n'
                '3. Isolate state to only the changing widget',
              ),
              SizedBox(height: 16),
              Text(
                'How to see the difference:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '1. Open Flutter DevTools\n'
                '2. Go to "Performance Overlay" or "Rendering"\n'
                '3. Enable "Highlight Repaints"\n'
                '4. Toggle between modes and watch the colors!',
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
// SAMPLE DATA
// =============================================================================

class _EventData {
  final String name;
  final String description;
  final DateTime targetTime;
  final List<Color> colors;
  final String avatarLetter;

  const _EventData({
    required this.name,
    required this.description,
    required this.targetTime,
    required this.colors,
    required this.avatarLetter,
  });
}

final List<_EventData> _sampleEvents = [
  _EventData(
    name: 'Flutter Conference 2025',
    description: 'Join us for the biggest Flutter event of the year!',
    targetTime: DateTime.now().add(const Duration(hours: 2, minutes: 30)),
    colors: [const Color(0xFF667eea), const Color(0xFF764ba2)],
    avatarLetter: 'F',
  ),
  _EventData(
    name: 'Tech Talk: Performance',
    description: 'Deep dive into Flutter rendering optimization',
    targetTime: DateTime.now().add(const Duration(hours: 1, minutes: 15)),
    colors: [const Color(0xFF11998e), const Color(0xFF38ef7d)],
    avatarLetter: 'T',
  ),
  _EventData(
    name: 'Code Review Session',
    description: 'Weekly code review with the team',
    targetTime: DateTime.now().add(const Duration(minutes: 45)),
    colors: [const Color(0xFFfc4a1a), const Color(0xFFf7b733)],
    avatarLetter: 'C',
  ),
  _EventData(
    name: 'Design Workshop',
    description: 'Material 3 design principles and best practices',
    targetTime: DateTime.now().add(const Duration(hours: 3)),
    colors: [const Color(0xFF4776E6), const Color(0xFF8E54E9)],
    avatarLetter: 'D',
  ),
  _EventData(
    name: 'Sprint Planning',
    description: 'Q1 2025 sprint planning session',
    targetTime: DateTime.now().add(const Duration(hours: 5, minutes: 20)),
    colors: [const Color(0xFFee0979), const Color(0xFFff6a00)],
    avatarLetter: 'S',
  ),
  _EventData(
    name: 'Dart Meetup',
    description: 'Monthly Dart language community meetup',
    targetTime: DateTime.now().add(const Duration(hours: 4, minutes: 10)),
    colors: [const Color(0xFF00b4db), const Color(0xFF0083b0)],
    avatarLetter: 'D',
  ),
  _EventData(
    name: 'Mobile DevOps Training',
    description: 'CI/CD pipelines for Flutter apps',
    targetTime: DateTime.now().add(const Duration(hours: 6, minutes: 45)),
    colors: [const Color(0xFF8360c3), const Color(0xFF2ebf91)],
    avatarLetter: 'M',
  ),
  _EventData(
    name: 'UI/UX Review',
    description: 'Reviewing new app designs with the product team',
    targetTime: DateTime.now().add(const Duration(minutes: 30)),
    colors: [const Color(0xFFf953c6), const Color(0xFFb91d73)],
    avatarLetter: 'U',
  ),
  _EventData(
    name: 'Firebase Workshop',
    description: 'Hands-on session with Firebase & Flutter integration',
    targetTime: DateTime.now().add(const Duration(hours: 7)),
    colors: [const Color(0xFFff9966), const Color(0xFFff5e62)],
    avatarLetter: 'F',
  ),
  _EventData(
    name: 'Architecture Discussion',
    description: 'Clean architecture patterns for scalable apps',
    targetTime: DateTime.now().add(const Duration(hours: 1, minutes: 50)),
    colors: [const Color(0xFF56ab2f), const Color(0xFFa8e063)],
    avatarLetter: 'A',
  ),
  _EventData(
    name: 'Accessibility Workshop',
    description: 'Making Flutter apps accessible to everyone',
    targetTime: DateTime.now().add(const Duration(hours: 8, minutes: 30)),
    colors: [const Color(0xFF3a1c71), const Color(0xFFd76d77)],
    avatarLetter: 'A',
  ),
  _EventData(
    name: 'State Management Deep Dive',
    description: 'Comparing Riverpod, Bloc, and Provider',
    targetTime: DateTime.now().add(const Duration(hours: 2, minutes: 15)),
    colors: [const Color(0xFF1a2980), const Color(0xFF26d0ce)],
    avatarLetter: 'S',
  ),
  _EventData(
    name: 'Animation Masterclass',
    description: 'Creating smooth, performant animations in Flutter',
    targetTime: DateTime.now().add(const Duration(hours: 9)),
    colors: [const Color(0xFFc31432), const Color(0xFF240b36)],
    avatarLetter: 'A',
  ),
  _EventData(
    name: 'Testing Best Practices',
    description: 'Unit, widget, and integration testing strategies',
    targetTime: DateTime.now().add(const Duration(hours: 3, minutes: 40)),
    colors: [const Color(0xFF134e5e), const Color(0xFF71b280)],
    avatarLetter: 'T',
  ),
  _EventData(
    name: 'Platform Channels Talk',
    description: 'Bridging Flutter with native iOS and Android code',
    targetTime: DateTime.now().add(const Duration(hours: 10, minutes: 15)),
    colors: [const Color(0xFF5f2c82), const Color(0xFF49a09d)],
    avatarLetter: 'P',
  ),
  _EventData(
    name: 'Release Party 🎉',
    description: 'Celebrating the v2.0 launch with the team!',
    targetTime: DateTime.now().add(const Duration(hours: 12)),
    colors: [const Color(0xFFf12711), const Color(0xFFf5af19)],
    avatarLetter: 'R',
  ),
];

// =============================================================================
// NAIVE IMPLEMENTATION (BAD - Causes full repaint)
// =============================================================================

/// ❌ NAIVE IMPLEMENTATION
///
/// This card receives a timer value from its parent and rebuilds entirely
/// when the time changes. This causes the expensive shadow and gradient
/// to be repainted every second - very wasteful!
class NaiveEventCard extends StatefulWidget {
  final String eventName;
  final String eventDescription;
  final DateTime targetTime;
  final List<Color> gradientColors;
  final String avatarLetter;

  const NaiveEventCard({
    super.key,
    required this.eventName,
    required this.eventDescription,
    required this.targetTime,
    required this.gradientColors,
    required this.avatarLetter,
  });

  @override
  State<NaiveEventCard> createState() => _NaiveEventCardState();
}

class _NaiveEventCardState extends State<NaiveEventCard> {
  late Timer _timer;
  String _timeLeft = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    // Timer triggers setState on the ENTIRE card
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _updateTime()); // 👈 This rebuilds EVERYTHING!
    });
  }

  void _updateTime() {
    final diff = widget.targetTime.difference(DateTime.now());
    if (diff.isNegative) {
      _timeLeft = 'Started!';
    } else {
      final hours = diff.inHours;
      final minutes = diff.inMinutes % 60;
      final seconds = diff.inSeconds % 60;
      _timeLeft = '${hours}h ${minutes}m ${seconds}s';
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 👇 PROBLEM: This entire build() runs every second!
    // ALL these expensive operations are recalculated every time.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        // 🔴 EXPENSIVE: Multiple box shadows are recalculated every rebuild
        boxShadow: [
          // Primary shadow
          BoxShadow(
            color: widget.gradientColors.first.withValues(alpha: 0.5),
            blurRadius: 30,
            offset: const Offset(0, 15),
            spreadRadius: 2,
          ),
          // Ambient shadow
          BoxShadow(
            color: widget.gradientColors.last.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          // Inner glow effect
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 40,
            offset: const Offset(0, -5),
            spreadRadius: -5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        // 🔴 EXPENSIVE: BackdropFilter with blur is very costly
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              // 🔴 EXPENSIVE: Complex gradient recreated every rebuild
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.gradientColors.first,
                  widget.gradientColors.last,
                  widget.gradientColors.first.withValues(alpha: 0.8),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // 🔴 EXPENSIVE: Decorative circles with shadows
                Positioned(
                  top: -30,
                  right: -30,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.2),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: -20,
                  left: -20,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.15),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Main content
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Avatar with multiple shadows - very expensive!
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.3),
                                  Colors.white.withValues(alpha: 0.1),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                                BoxShadow(
                                  color: widget.gradientColors.first
                                      .withValues(alpha: 0.5),
                                  blurRadius: 20,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                widget.avatarLetter,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.eventName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.eventDescription,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 14,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black12,
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Decorative icon with shadow
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.event,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Progress bar with shadow
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Colors.white.withValues(alpha: 0.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: 0.7,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: const LinearGradient(
                                colors: [Colors.white70, Colors.white],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // The timer display - this is what changes!
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.timer,
                                  color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Starts in: $_timeLeft', // 👈 Only this changes!
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// OPTIMIZED IMPLEMENTATION (GOOD - Only timer repaints)
// =============================================================================

/// ✅ OPTIMIZED IMPLEMENTATION
///
/// This card separates the static expensive parts from the dynamic timer.
/// The timer is isolated with RepaintBoundary, so only that tiny widget
/// repaints every second - the shadow and gradient stay cached!
class OptimizedEventCard extends StatelessWidget {
  final String eventName;
  final String eventDescription;
  final DateTime targetTime;
  final List<Color> gradientColors;
  final String avatarLetter;

  const OptimizedEventCard({
    super.key,
    required this.eventName,
    required this.eventDescription,
    required this.targetTime,
    required this.gradientColors,
    required this.avatarLetter,
  });

  @override
  Widget build(BuildContext context) {
    // 👇 This build() only runs once! ALL expensive parts are cached.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        // ✅ CACHED: Multiple box shadows painted once and reused
        boxShadow: [
          // Primary shadow
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.5),
            blurRadius: 30,
            offset: const Offset(0, 15),
            spreadRadius: 2,
          ),
          // Ambient shadow
          BoxShadow(
            color: gradientColors.last.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          // Inner glow effect
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 40,
            offset: const Offset(0, -5),
            spreadRadius: -5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        // ✅ CACHED: BackdropFilter only computed once
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              // ✅ CACHED: Complex gradient computed once
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  gradientColors.first,
                  gradientColors.last,
                  gradientColors.first.withValues(alpha: 0.8),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // ✅ CACHED: Decorative circles computed once
                Positioned(
                  top: -30,
                  right: -30,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.2),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: -20,
                  left: -20,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.15),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Main content
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // ✅ CACHED: Avatar with multiple shadows
                          _UserAvatar(
                            letter: avatarLetter,
                            accentColor: gradientColors.first,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  eventName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  eventDescription,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 14,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black12,
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // ✅ CACHED: Decorative icon
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.event,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // ✅ CACHED: Progress bar with shadow
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Colors.white.withValues(alpha: 0.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: 0.7,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: const LinearGradient(
                                colors: [Colors.white70, Colors.white],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // ✅ THE FIX: Timer isolated with RepaintBoundary
                      RepaintBoundary(
                        child: _CountdownTimer(targetTime: targetTime),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Static avatar widget with heavy visuals - cached when parent doesn't rebuild
class _UserAvatar extends StatelessWidget {
  final String letter;
  final Color accentColor;

  const _UserAvatar({required this.letter, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.3),
            Colors.white.withValues(alpha: 0.1),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: accentColor.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          letter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ✅ ISOLATED TIMER: Only this widget manages its own state and repaints
///
/// The RepaintBoundary parent creates a separate layer, so when this
/// widget repaints, it doesn't affect anything outside of it.
class _CountdownTimer extends StatefulWidget {
  final DateTime targetTime;

  const _CountdownTimer({required this.targetTime});

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  late Timer _timer;
  String _timeLeft = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    // Timer only rebuilds THIS widget, not the parent card
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _updateTime()); // 👈 Only rebuilds the timer!
    });
  }

  void _updateTime() {
    final diff = widget.targetTime.difference(DateTime.now());
    if (diff.isNegative) {
      _timeLeft = 'Started!';
    } else {
      final hours = diff.inHours;
      final minutes = diff.inMinutes % 60;
      final seconds = diff.inSeconds % 60;
      _timeLeft = '${hours}h ${minutes}m ${seconds}s';
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Only this small widget rebuilds every second!
    // The decoration here is lightweight compared to the parent card
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.timer, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'Starts in: $_timeLeft',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

