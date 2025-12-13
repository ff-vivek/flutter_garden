import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/router/app_routes.dart';
import 'package:flutter_garden/presentation/widgets/scanner_hint.dart';
import 'package:flutter_garden/presentation/widgets/detected_banner.dart';
import 'package:flutter_garden/presentation/widgets/firebase_notice.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  String? _detectedCode;
  bool _locked = false;
  final _manualController = TextEditingController();

  void _onDetect(BarcodeCapture capture) {
    if (_locked) return;
    final codes = capture.barcodes;
    if (codes.isEmpty) return;
    final raw = codes.first.rawValue;
    if (raw == null || raw.isEmpty) return;
    debugPrint('Scanner detected: $raw');
    setState(() {
      _detectedCode = raw;
      _locked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('Scan Game Code'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    controller: MobileScannerController(
                      detectionSpeed: DetectionSpeed.normal,
                      facing: CameraFacing.back,
                      torchEnabled: false,
                    ),
                    onDetect: _onDetect,
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: _detectedCode == null
                        ? const ScannerHint()
                        : DetectedBanner(code: _detectedCode!),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _manualController,
                  decoration: const InputDecoration(
                    labelText: 'Enter game code manually',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.tag),
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Join by Code'),
                      onPressed: () {
                        final code = _manualController.text.trim();
                        if (code.isEmpty) return;
                        final enc = Uri.encodeComponent(code);
                        context.go('${AppRoutes.lobby}?code=$enc');
                      },
                    ),
                    const SizedBox(width: AppSpacing.md),
                    TextButton.icon(
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                      onPressed: () => _manualController.clear(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_detectedCode != null) ...[
                  Text('Code detected', style: text.titleMedium?.semiBold),
                  const SizedBox(height: AppSpacing.xs),
                  SelectableText(_detectedCode!, style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.meeting_room, color: Colors.white),
                        label: const Text('Go to Lobby'),
                        onPressed: () {
                          final code = Uri.encodeComponent(_detectedCode!);
                          context.go('${AppRoutes.lobby}?code=$code');
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                      OutlinedButton.icon(
                        icon: Icon(Icons.restart_alt, color: cs.primary),
                        label: const Text('Scan again'),
                        onPressed: () => setState(() {
                          _detectedCode = null;
                          _locked = false;
                        }),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                const FirebaseNotice(),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
