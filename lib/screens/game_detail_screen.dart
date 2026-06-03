import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muitsu_console/widgets/window_controls.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/game_library_state.dart';
import '../services/game_launcher.dart';
import '../models/game.dart';
import 'add_edit_game_screen.dart';

class GameDetailScreen extends StatefulWidget {
  final Game game;

  const GameDetailScreen({super.key, required this.game});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  bool _isLaunching = false;
  bool _launchError = false;

  Future<void> _launchGame() async {
    setState(() {
      _isLaunching = true;
      _launchError = false;
    });
    final success = await GameLauncher.launch(widget.game.executablePath);
    if (!success) {
      setState(() => _launchError = true);
    }
    // Update last played

    // ignore: use_build_context_synchronously
    final state = context.read<GameLibraryState>();
    await state.updatePlayTime(widget.game.id, 0); // Just update timestamp
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _isLaunching = false);
  }

  void _editGame() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditGameScreen(game: widget.game)),
    );
    if (result != null && result is Game) {
      // ignore: use_build_context_synchronously
      await context.read<GameLibraryState>().updateGame(result);
      if (mounted) setState(() {});
    }
  }

  void _deleteGame() {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        title: const Text(
          'Remove Game?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Remove "${widget.game.title}" from your library?',
          style: const TextStyle(color: Color(0xFF8a8a8a)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8a8a8a)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<GameLibraryState>().deleteGame(widget.game.id);
              if (ctx.mounted) Navigator.pop(ctx);
              // ignore: use_build_context_synchronously
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE60012),
            ),
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKeyEvent: (event) {
          if (event is KeyDownEvent) {
            // if (event.logicalKey == LogicalKeyboardKey.escape) {
            //   Navigator.pop(context);
            // } else
            // if (event.logicalKey == LogicalKeyboardKey.enter ||
            //     event.logicalKey == LogicalKeyboardKey.space) {
            //   _launchGame();
            // } else if (event.logicalKey == LogicalKeyboardKey.tab) {
            //   _editGame();
            // } else if (event.logicalKey == LogicalKeyboardKey.delete ||
            //     event.logicalKey == LogicalKeyboardKey.keyX) {
            //   _deleteGame();
            // }
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            _buildBackground(),

            // Dark overlays
            Container(color: Colors.black.withValues(alpha: 0.3)),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black,
                      Colors.black,
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black,
                    ],
                    stops: [0.0, 0.1, 0.2, 0.5, 0.9],
                  ),
                ),
              ),
            ),
            const Align(
              alignment: Alignment.topCenter,
              child: WindowTitleBar(),
            ),
            // Content
            SafeArea(
              child: Column(
                children: [
                  // Back button
                  // Align(
                  //   alignment: Alignment.topLeft,
                  //   child: Padding(
                  //     padding: const EdgeInsets.all(16),
                  //     child: GestureDetector(
                  //       onTap: () => Navigator.pop(context),
                  //       child: Container(
                  //         padding: const EdgeInsets.all(8),
                  //         decoration: BoxDecoration(
                  //           color: Colors.black.withValues(alpha: 0.5),
                  //           shape: BoxShape.circle,
                  //         ),
                  //         child: const Icon(
                  //           Icons.arrow_back,
                  //           color: Colors.white,
                  //           size: 20,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  const Spacer(),

                  // Game info
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                              widget.game.title.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 1,
                                height: 1.1,
                              ),
                            )
                            .animate()
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.2, end: 0),

                        const SizedBox(height: 12),

                        // Description
                        if (widget.game.description != null &&
                            widget.game.description!.isNotEmpty)
                          Text(
                                widget.game.description!,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFFAAAAAA),
                                  height: 1.5,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              )
                              .animate()
                              .fadeIn(delay: 200.ms, duration: 500.ms)
                              .slideY(begin: 0.2, end: 0),

                        const SizedBox(height: 8),

                        // Stats row
                        Row(
                          children: [
                            if (widget.game.progressPercent > 0) ...[
                              _buildStatChip(
                                '${widget.game.progressPercent}%',
                                'Progress',
                              ),
                              const SizedBox(width: 12),
                            ],
                            if (widget.game.playTimeMinutes > 0) ...[
                              _buildStatChip(
                                '${widget.game.playTimeMinutes ~/ 60}h ${widget.game.playTimeMinutes % 60}m',
                                'Play Time',
                              ),
                              const SizedBox(width: 12),
                            ],
                            if (widget.game.lastPlayed != null) ...[
                              _buildStatChip(
                                _formatDate(widget.game.lastPlayed!),
                                'Last Played',
                              ),
                            ],
                          ],
                        ).animate().fadeIn(delay: 300.ms, duration: 500.ms),

                        const SizedBox(height: 28),

                        // Buttons
                        Row(
                              children: [
                                // Play button
                                _buildPlayButton(),
                                const SizedBox(width: 16),
                                // Settings button
                                _buildIconButton(
                                  Icons.settings,
                                  'Settings',
                                  _editGame,
                                ),
                                const SizedBox(width: 12),
                                // Delete button
                                _buildIconButton(
                                  Icons.delete_outline,
                                  'Remove',
                                  _deleteGame,
                                ),
                              ],
                            )
                            .animate()
                            .fadeIn(delay: 400.ms, duration: 500.ms)
                            .slideY(begin: 0.15, end: 0),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Bottom hint
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: const Text(
                      'Enter: Play    Tab: Settings    Del: Remove    Esc: Back',
                      style: TextStyle(color: Color(0xFF333333), fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),

            // Launching overlay
            if (_isLaunching)
              Container(
                color: Colors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          color: Color(0xFF0070D1),
                          strokeWidth: 3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _launchError ? 'Failed to launch' : 'Launching...',
                        style: TextStyle(
                          color: _launchError
                              ? const Color(0xFFE60012)
                              : Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    if (widget.game.backgroundImagePath != null &&
        File(widget.game.backgroundImagePath!).existsSync()) {
      return Image.file(
        File(widget.game.backgroundImagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildDefaultBg(),
      );
    }
    return _buildDefaultBg();
  }

  Widget _buildDefaultBg() {
    final hash = widget.game.title.hashCode;
    final hue = (hash % 360).abs().toDouble();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HSLColor.fromAHSL(1, hue, 0.3, 0.12).toColor(),
            HSLColor.fromAHSL(1, (hue + 40) % 360, 0.4, 0.06).toColor(),
            Colors.black,
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: _isLaunching ? null : _launchGame,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
        decoration: BoxDecoration(
          color: _isLaunching
              ? const Color(0xFF003366)
              : const Color(0xFF0070D1),
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isLaunching
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFF0070D1).withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isLaunching ? Icons.hourglass_empty : Icons.play_arrow,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 10),
            const Text(
              'Play Game',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Color(0xFF666666), fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF666666), fontSize: 11),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date.day == DateTime.now().day && date.month == DateTime.now().month) {
      return 'Today';
    }
    return '${date.month}/${date.day}';
  }
}
