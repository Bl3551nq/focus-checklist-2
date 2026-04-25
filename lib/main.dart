import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:permission_handler/permission_handler.dart';
import 'overlay_entry.dart';

// ─── Overlay entry point (required by flutter_overlay_window) ───
@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OverlayChecklist(),
    ),
  );
}

// ─── Main app ───
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const FocusChecklistApp());
}

class FocusChecklistApp extends StatelessWidget {
  const FocusChecklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focus Checklist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8200FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Helvetica Neue',
      ),
      home: const LauncherScreen(),
    );
  }
}

class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});

  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen> {
  bool _overlayRunning = false;
  bool _loading = false;
  String _status = '';

  Future<void> _launch() async {
    setState(() { _loading = true; _status = 'Checking permissions…'; });

    // 1. Microphone
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      _showSnack('Microphone permission is required for voice commands.');
      setState(() { _loading = false; _status = ''; });
      return;
    }

    // 2. Overlay
    setState(() => _status = 'Requesting overlay permission…');
    if (!await FlutterOverlayWindow.isPermissionGranted()) {
      await FlutterOverlayWindow.requestPermission();
      await Future.delayed(const Duration(seconds: 1));
    }
    if (!await FlutterOverlayWindow.isPermissionGranted()) {
      _showSnack('Overlay permission is required to show the floating card.');
      setState(() { _loading = false; _status = ''; });
      return;
    }

    // 3. Launch overlay
    setState(() => _status = 'Launching…');
    await FlutterOverlayWindow.showOverlay(
      enableDrag: true,
      height: 260,
      width: 340,
      alignment: OverlayAlignment.center,
      flag: OverlayFlag.defaultFlag,
      overlayTitle: 'Focus Checklist',
      overlayContent: 'Voice-controlled checklist',
      visibility: NotificationVisibility.visibilityPublic,
    );

    setState(() { _overlayRunning = true; _loading = false; _status = ''; });
  }

  Future<void> _close() async {
    await FlutterOverlayWindow.closeOverlay();
    setState(() => _overlayRunning = false);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF2A1A3E)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F14),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo glow
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF8200FF).withOpacity(0.15),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8200FF).withOpacity(0.4),
                      blurRadius: 32, spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.checklist_rounded,
                    size: 38, color: Color(0xFF8200FF)),
              ),

              const SizedBox(height: 28),

              const Text(
                'Focus Checklist',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Voice-controlled floating checklist\nfor your trading sessions',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.45),
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 48),

              // Feature pills
              _FeaturePill(icon: Icons.mic_rounded,
                  text: 'Say "next" or "back" to navigate'),
              const SizedBox(height: 10),
              _FeaturePill(icon: Icons.picture_in_picture_rounded,
                  text: 'Floats over any app — drag anywhere'),
              const SizedBox(height: 10),
              _FeaturePill(icon: Icons.list_rounded,
                  text: '5 trading categories, 20 tasks'),

              const SizedBox(height: 48),

              // Main button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : (_overlayRunning ? _close : _launch),
                  icon: _loading
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(_overlayRunning ? Icons.close_rounded : Icons.launch_rounded),
                  label: Text(
                    _loading
                        ? _status
                        : (_overlayRunning ? 'Close Overlay' : 'Launch Floating Checklist'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _overlayRunning
                        ? Colors.redAccent.withOpacity(0.8)
                        : const Color(0xFF8200FF),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),

              if (_overlayRunning) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.greenAccent.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7, height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.greenAccent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Overlay is live — say "next" or "back"',
                        style: TextStyle(
                            color: Colors.greenAccent.withOpacity(0.85), fontSize: 12)),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),

              Text(
                'You can minimize this app after launching the overlay',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.2),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeaturePill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF8200FF)),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(
              color: Colors.white.withOpacity(0.6), fontSize: 13)),
        ],
      ),
    );
  }
}
