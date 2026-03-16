import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, this.onThemeToggle});

  final VoidCallback? onThemeToggle;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
  static const _keyHeads = 'just_flip_heads';
  static const _keyTails = 'just_flip_tails';
  static const _keyLastResult = 'just_flip_last_result';

  int heads = 0;
  int tails = 0;
  bool? _lastResult; // true = head, false = tail, null = no toss yet
  bool? _resultForAnimation; // result of current toss, set at start so flip ends on correct face
  bool _isAnimating = false;

  late AnimationController _flipController;
  late AnimationController _bounceController;
  late Animation<double> _flipAnimation;
  late Animation<double> _bounceAnimation;

  static const int _flipTurns = 6;
  final Random _random = Random();

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      heads = prefs.getInt(_keyHeads) ?? 0;
      tails = prefs.getInt(_keyTails) ?? 0;
      final last = prefs.getInt(_keyLastResult);
      _lastResult = last == null || last < 0 ? null : (last == 1);
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyHeads, heads);
    await prefs.setInt(_keyTails, tails);
    await prefs.setInt(_keyLastResult, _lastResult == null ? -1 : (_lastResult! ? 1 : 0));
  }

  @override
  void initState() {
    super.initState();
    _loadState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOutCubic),
    );
    _bounceAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _tossCoin() {
    if (_isAnimating) return;
    final isHead = _random.nextBool();
    setState(() {
      _isAnimating = true;
      _resultForAnimation = isHead;
    });
    _flipController.reset();
    _bounceController.reset();
    _flipController.forward();
    _bounceController.forward().then((_) {
      if (mounted) {
        setState(() {
          _lastResult = _resultForAnimation;
          if (_resultForAnimation!) {
            heads++;
          } else {
            tails++;
          }
          _isAnimating = false;
        });
        _saveState();
      }
    });
  }

  void _resetCounters() {
    setState(() {
      heads = 0;
      tails = 0;
      _lastResult = null;
      _resultForAnimation = null;
    });
    _saveState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF1a1a2e),
                    const Color(0xFF16213e),
                    const Color(0xFF0f3460),
                  ]
                : [
                    const Color(0xFFfef9e7),
                    const Color(0xFFf5e6c8),
                    const Color(0xFFead8b8),
                  ],
          ),
        ),
        child: SafeArea(
          top: true,
          bottom: true,
          left: true,
          right: true,
          child: Column(
            children: [
              _buildAppBar(context, isDark),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildStatusCard(theme),
                      const SizedBox(height: 32),
                      SizedBox(
                        height: 260,
                        child: Center(child: _buildCoin(theme)),
                      ),
                      const SizedBox(height: 40),
                      _buildTossButton(theme),
                      const SizedBox(height: 28),
                      _buildCounters(theme),
                      const SizedBox(height: 16),
                      _buildResetHint(theme),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 48),
          Text(
            'Just Flip',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.amber.shade200 : const Color(0xFF8B6914),
              letterSpacing: 0.5,
            ),
          ),
          IconButton(
            onPressed: widget.onThemeToggle,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.amber.shade200 : const Color(0xFF8B6914),
              size: 26,
            ),
            tooltip: isDark ? 'Switch to light' : 'Switch to dark',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    String statusText;
    if (_lastResult == null && !_isAnimating) {
      statusText = 'Tap Toss to flip';
    } else if (_isAnimating) {
      statusText = 'Flipping…';
    } else {
      statusText = _lastResult! ? 'HEADS' : 'TAILS';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity( 0.08) : Colors.white.withOpacity( 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.amber.withOpacity( 0.4) : const Color(0xFFD4AF37).withOpacity( 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity( isDark ? 0.3 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        statusText,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: _lastResult != null && !_isAnimating ? 26 : 18,
          fontWeight: _lastResult != null && !_isAnimating ? FontWeight.w800 : FontWeight.w600,
          color: _lastResult == true
              ? (isDark ? Colors.amber.shade300 : const Color(0xFFB8860B))
              : _lastResult == false
                  ? (isDark ? Colors.blue.shade300 : const Color(0xFF0F3460))
                  : (isDark ? Colors.white70 : Colors.black87),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCoin(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: Listenable.merge([_flipController, _bounceController]),
      builder: (context, child) {
        final flipAngle = _flipAnimation.value * _flipTurns * pi + (_resultForAnimation == false ? pi : 0);
        final bounce = _bounceAnimation.value;
        final height = 20.0 + 120 * sin(bounce * pi);
        // Show H when rotation is "front" (even half-turns), T when "back" (odd half-turns)
        final showHead = ((flipAngle / pi).floor() % 2 == 0);

        final coinFace = showHead
            ? _CoinFace(isHead: true)
            : Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(pi),
                child: const _CoinFace(isHead: false),
              );

        return Transform.translate(
          offset: Offset(0, -height),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(flipAngle),
            child: SizedBox(
              width: 140,
              height: 140,
              child: Center(child: coinFace),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTossButton(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isAnimating ? null : _tossCoin,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 180,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isAnimating
                  ? (isDark ? [Colors.grey.shade700, Colors.grey.shade600] : [Colors.grey.shade400, Colors.grey.shade300])
                  : [
                      const Color(0xFFD4AF37),
                      const Color(0xFFB8860B),
                    ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (_isAnimating ? Colors.grey : const Color(0xFFB8860B)).withOpacity( 0.4),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _isAnimating ? 'Flipping…' : 'Toss',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _isAnimating ? (isDark ? Colors.grey.shade400 : Colors.grey.shade600) : Colors.white,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCounters(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _CounterChip(
          label: 'Heads',
          count: heads,
          isDark: isDark,
          isHighlight: _lastResult == true,
          onLongPress: _resetCounters,
        ),
        const SizedBox(width: 16),
        _CounterChip(
          label: 'Tails',
          count: tails,
          isDark: isDark,
          isHighlight: _lastResult == false,
          onLongPress: _resetCounters,
        ),
      ],
    );
  }

  Widget _buildResetHint(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        'Long press either counter to reset',
        style: TextStyle(
          fontSize: 13,
          color: isDark ? Colors.white54 : Colors.black45,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Coin face: head.png for heads (gold), tail.png for tails (silver with "I").
class _CoinFace extends StatelessWidget {
  const _CoinFace({required this.isHead});

  final bool isHead;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.15),
            blurRadius: 2,
            offset: const Offset(-2, -2),
          ),
        ],
        border: Border.all(
          color: isHead ? const Color(0xFFC9A227) : const Color(0xFF9CA3AF),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: Image.asset(
          isHead ? 'assets/head.png' : 'assets/tail.png',
          width: 120,
          height: 120,
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({
    required this.label,
    required this.count,
    required this.isDark,
    required this.isHighlight,
    required this.onLongPress,
  });

  final String label;
  final int count;
  final bool isDark;
  final bool isHighlight;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity( 0.1) : Colors.white.withOpacity( 0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlight
                ? (isDark ? Colors.amber : const Color(0xFFB8860B))
                : (isDark ? Colors.white24 : Colors.black12),
            width: isHighlight ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity( isDark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.amber.shade200 : const Color(0xFF8B6914),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
