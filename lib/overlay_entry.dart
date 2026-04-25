import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'checklist_data.dart';

class OverlayChecklist extends StatefulWidget {
  const OverlayChecklist({super.key});

  @override
  State<OverlayChecklist> createState() => _OverlayChecklistState();
}

class _OverlayChecklistState extends State<OverlayChecklist>
    with SingleTickerProviderStateMixin {
  late List<ChecklistItem> _queue;
  int _step = 0;
  bool _isDone = false;

  final SpeechToText _speech = SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;
  String _lastHeard = '';

  late AnimationController _slideController;
  late Animation<double> _slideAnim;
  bool _slidingLeft = true;

  @override
  void initState() {
    super.initState();
    _queue = buildQueue();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _slideAnim = CurvedAnimation(parent: _slideController, curve: Curves.easeInOut);
    _slideController.value = 1.0;

    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onError: (error) {
        if (mounted) setState(() => _isListening = false);
        Future.delayed(const Duration(seconds: 1), _startListening);
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
          Future.delayed(const Duration(milliseconds: 600), _startListening);
        }
      },
    );
    if (_speechAvailable && mounted) _startListening();
  }

  Future<void> _startListening() async {
    if (!_speechAvailable || !mounted || _speech.isListening) return;

    await _speech.listen(
      onResult: (result) {
        final words = result.recognizedWords.toLowerCase().trim();
        if (words == _lastHeard) return; // avoid duplicate triggers

        if (words.contains('next')) {
          _lastHeard = words;
          _animate(true);
          Future.delayed(const Duration(milliseconds: 120), _advance);
        } else if (words.contains('back')) {
          _lastHeard = words;
          _animate(false);
          Future.delayed(const Duration(milliseconds: 120), _goBack);
        }
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      cancelOnError: false,
      listenMode: ListenMode.dictation,
    );

    if (mounted) setState(() => _isListening = true);
  }

  void _animate(bool goLeft) {
    _slidingLeft = goLeft;
    _slideController.reset();
    _slideController.forward();
  }

  void _advance() {
    setState(() {
      _lastHeard = '';
      if (_isDone) {
        _isDone = false;
        _step = 0;
      } else {
        _step++;
        if (_step >= _queue.length) _isDone = true;
      }
    });
  }

  void _goBack() {
    setState(() {
      _lastHeard = '';
      if (_step == 0 && !_isDone) return;
      if (_isDone) {
        _isDone = false;
        _step = _queue.length - 1;
      } else {
        _step--;
      }
    });
  }

  @override
  void dispose() {
    _speech.cancel();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = (!_isDone && _queue.isNotEmpty) ? _queue[_step] : null;
    final accent = item?.color ?? const Color(0xFF32C36E);
    final canGoBack = _step > 0 || _isDone;

    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xEE1C1C22),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
          boxShadow: [
            BoxShadow(
              color: accent.withOpacity(0.18),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Top bar ──
            Row(
              children: [
                // Mic status dot
                Container(
                  width: 7, height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isListening
                        ? Colors.greenAccent.withOpacity(0.9)
                        : Colors.red.withOpacity(0.55),
                    boxShadow: _isListening
                        ? [BoxShadow(color: Colors.greenAccent.withOpacity(0.5), blurRadius: 6)]
                        : null,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _isListening ? 'Listening…' : 'Mic off',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.35),
                    fontSize: 10,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                // Close button
                GestureDetector(
                  onTap: () => FlutterOverlayWindow.closeOverlay(),
                  child: Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.07),
                    ),
                    child: Icon(Icons.close, size: 13, color: Colors.white.withOpacity(0.4)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Slide content ──
            AnimatedBuilder(
              animation: _slideAnim,
              builder: (context, child) {
                final offset = _slidingLeft
                    ? (1.0 - _slideAnim.value) * 30
                    : (_slideAnim.value - 1.0) * 30;
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: Opacity(opacity: _slideAnim.value, child: child),
                );
              },
              child: SizedBox(
                width: double.infinity,
                child: _buildSlideContent(item, accent),
              ),
            ),

            const SizedBox(height: 16),

            // ── Progress bar ──
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: _queue.isEmpty ? 0 : (_isDone ? 1.0 : _step / _queue.length),
                backgroundColor: Colors.white.withOpacity(0.07),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
                minHeight: 3,
              ),
            ),

            const SizedBox(height: 14),

            // ── Nav buttons ──
            Row(
              children: [
                // Back
                _NavButton(
                  icon: Icons.chevron_left_rounded,
                  enabled: canGoBack,
                  onTap: () { _animate(false); _goBack(); },
                  color: Colors.white.withOpacity(0.12),
                  iconColor: canGoBack ? Colors.white70 : Colors.white24,
                ),
                const Spacer(),
                // Step counter
                Text(
                  _isDone
                      ? 'Done ✓'
                      : '${_step + 1} / ${_queue.length}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                    letterSpacing: 0.4,
                  ),
                ),
                const Spacer(),
                // Next
                _NavButton(
                  icon: _isDone ? Icons.replay_rounded : Icons.chevron_right_rounded,
                  enabled: true,
                  onTap: () { _animate(true); _advance(); },
                  color: accent,
                  iconColor: Colors.white,
                  glowing: true,
                  glowColor: accent,
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Voice hint
            Text(
              'Say "next" or "back"',
              style: TextStyle(
                color: Colors.white.withOpacity(0.18),
                fontSize: 10,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideContent(ChecklistItem? item, Color accent) {
    if (_isDone) {
      return Column(
        children: [
          Icon(Icons.check_circle_rounded, color: accent, size: 34),
          const SizedBox(height: 6),
          Text('All Done!',
            style: TextStyle(color: accent, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('Say "next" to restart',
            style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 11)),
        ],
      );
    }

    if (_queue.isEmpty || item == null) {
      return Text('No categories active',
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.category.toUpperCase(),
          style: TextStyle(
            color: item.color,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          item.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;
  final bool glowing;
  final Color? glowColor;

  const _NavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.color,
    required this.iconColor,
    this.glowing = false,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40, height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: glowing && glowColor != null
              ? [BoxShadow(color: glowColor!.withOpacity(0.5), blurRadius: 14, spreadRadius: 1)]
              : null,
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}
