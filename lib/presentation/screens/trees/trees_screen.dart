import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/router/app_routes.dart';
import 'package:flutter_garden/presentation/widgets/tree_card.dart';
import 'package:flutter_garden/presentation/widgets/docs_tip.dart';

class TreesPage extends StatelessWidget {
  const TreesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('Flutter Trees'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const TreeCard(
            icon: Icons.widgets,
            title: 'Widget Tree',
            emoji: '🌱',
            description:
                'The immutable configuration. Widgets describe what the UI should look like. They are cheap and can be rebuilt frequently.',
          ),
          const SizedBox(height: AppSpacing.lg),
          GestureDetector(
            onDoubleTap: () {
              // Hidden admin entry: double‑tap the Element card to open Admin
              try {
                context.push(AppRoutes.admin);
              } catch (e) {
                debugPrint('Failed to navigate to admin: $e');
              }
            },
            behavior: HitTestBehavior.opaque,
            child: const TreeCard(
              icon: Icons.hub,
              title: 'Element Tree',
              emoji: '🌳',
              description:
                  'The live bridge between widgets and render objects. Elements hold state and manage widget lifecycles and build contexts.',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const TreeCard(
            icon: Icons.crop_square,
            title: 'Render Tree',
            emoji: '🌲',
            description:
                'The layout and painting layer. RenderObjects perform layout and paint operations. These are expensive, so optimize changes carefully.',
          ),
          const SizedBox(height: AppSpacing.xl),
          const DocsTip(),
        ],
      ),
    );
  }
}
