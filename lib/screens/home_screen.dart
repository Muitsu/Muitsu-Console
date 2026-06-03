import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/game_library_state.dart';
import '../models/game.dart';
import '../widgets/particle_background.dart';
import '../widgets/window_controls.dart';
import 'game_detail_screen.dart';
import 'add_edit_game_screen.dart';
import 'landing_screen.dart';
import 'profile_settings_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _focusedIndex = 0;
  String _selectedTab = 'Games';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKeyEvent: (event) {
          final state = context.read<GameLibraryState>();
          final totalItems = state.games.length + 1;
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
                event.logicalKey == LogicalKeyboardKey.keyD) {
              setState(() => _focusedIndex = (_focusedIndex + 1) % totalItems);
            } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
                event.logicalKey == LogicalKeyboardKey.keyA) {
              setState(
                () => _focusedIndex =
                    (_focusedIndex - 1 + totalItems) % totalItems,
              );
            } else if (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space) {
              _onItemTap(state);
            } else if (event.logicalKey == LogicalKeyboardKey.tab) {
              // Options / Profile settings
              final profile = state.currentProfile;
              if (profile != null) {
                showProfileSettingsDialog(context, profile);
              }
            } else if (event.logicalKey == LogicalKeyboardKey.escape) {
              // Logout
              _showLogoutConfirm();
            }
          }
        },
        child: Stack(
          children: [
            // Subtle background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF050510),
                    Color(0xFF000000),
                    Color(0xFF050510),
                  ],
                ),
              ),
            ),
            const ParticleBackground(
              particleCount: 300,
              particleColor: Color(0xFF88BBFF),
              minSize: 0.3,
              maxSize: 2.0,
            ),

            // ===== WINDOW DRAG BAR (top of stack) =====
            const Align(
              alignment: Alignment.topCenter,
              child: WindowTitleBar(),
            ),
            Consumer<GameLibraryState>(
              builder: (context, state, _) {
                // null = add button
                final List<Game?> items = [...state.games, null];
                final game = items[_focusedIndex];
                if (game == null || items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.gamepad_outlined,
                          size: 64,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No games added yet',
                          style: TextStyle(
                            color: Color(0xFF444444),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return GameDetailScreen(game: game);
              },
            ),
            // Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  children: [
                    // Top bar
                    _buildTopBar(),
                    const SizedBox(height: 16),

                    // Game grid
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: SizedBox(height: 140, child: _buildGameGrid()),
                    ),
                    Spacer(),
                    // Bottom bar
                    _buildBottomBar(), const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      child: Row(
        children: [
          // Tabs
          _buildTab('Games', 'Games'),
          const SizedBox(width: 24),
          _buildTab('Media', 'Media'),
          const Spacer(),
          // Profile
          Consumer<GameLibraryState>(
            builder: (context, state, _) {
              final profile = state.currentProfile;
              if (profile == null) return const SizedBox();
              return GestureDetector(
                onTap: () => showProfileSettingsDialog(context, profile),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _hexToColor(profile.avatarColor),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          profile.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      profile.name,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          // Clock
          StreamBuilder(
            stream: Stream.periodic(const Duration(seconds: 1)),
            builder: (_, _) {
              final now = DateTime.now();
              final hour = now.hour > 12
                  ? now.hour - 12
                  : (now.hour == 0 ? 12 : now.hour);
              final minute = now.minute.toString().padLeft(2, '0');
              final ampm = now.hour >= 12 ? 'PM' : 'AM';
              return Text(
                '$hour:$minute $ampm',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, String tab) {
    final isActive = _selectedTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = tab),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: isActive
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.7),
              fontSize: 16,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 40,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF0070D1) : Colors.transparent,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameGrid() {
    return Consumer<GameLibraryState>(
      builder: (context, state, _) {
        final List<Game?> items = [...state.games, null]; // null = add button

        // if (state.games.isEmpty) {
        //   return Center(
        //     child: Column(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Icon(
        //           Icons.gamepad_outlined,
        //           size: 64,
        //           color: Colors.white.withValues(alpha: 0.1),
        //         ),
        //         const SizedBox(height: 16),
        //         const Text(
        //           'No games added yet',
        //           style: TextStyle(color: Color(0xFF444444), fontSize: 16),
        //         ),
        //         const SizedBox(height: 24),
        //         _buildAddCard(isFocused: _focusedIndex == 0),
        //       ],
        //     ),
        //   );
        // }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, index) {
              final isFocused = index == _focusedIndex;
              return SizedBox(width: isFocused ? 25 : 16);
            },
            itemBuilder: (context, index) {
              final game = items[index];
              final isFocused = index == _focusedIndex;

              final child = game == null
                  ? _buildAddCard(isFocused: isFocused)
                  : _buildGameCard(game, isFocused, index);

              return AnimatedScale(
                scale: isFocused ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: SizedBox(width: 140, height: 140, child: child),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildGameCard(Game game, bool isFocused, int index) {
    return GestureDetector(
      onTap: () {
        setState(() => _focusedIndex = index);
        _onItemTap(context.read<GameLibraryState>());
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isFocused
              ? Border.all(color: Colors.white, width: 2)
              : Border.all(color: Colors.white.withValues(alpha: 0.05)),
          boxShadow: isFocused
              ? [
                  BoxShadow(
                    color: const Color(0xFF0070D1).withValues(alpha: 0.3),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background
              _buildGameBackground(game),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                      Colors.black.withValues(alpha: 0.95),
                    ],
                    stops: const [0.3, 0.5, 0.75, 1.0],
                  ),
                ),
              ),
              // Content
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title.toUpperCase(),
                      style: TextStyle(
                        color: isFocused
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.8),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (game.playTimeMinutes > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${game.playTimeMinutes ~/ 60}h ${game.playTimeMinutes % 60}m played',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Focus glow
              if (isFocused)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(
      delay: Duration(milliseconds: 50 + index * 60),
      duration: 400.ms,
    );
  }

  Widget _buildGameBackground(Game game) {
    if (game.backgroundImagePath != null &&
        File(game.backgroundImagePath!).existsSync()) {
      return Image.file(
        File(game.backgroundImagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildDefaultBackground(game),
      );
    }
    return _buildDefaultBackground(game);
  }

  Widget _buildDefaultBackground(Game game) {
    // Generate a gradient based on title hash
    final hash = game.title.hashCode;
    final hue1 = (hash % 360).abs();
    final hue2 = ((hash * 7) % 360).abs();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HSLColor.fromAHSL(1, hue1.toDouble(), 0.3, 0.15).toColor(),
            HSLColor.fromAHSL(1, hue2.toDouble(), 0.4, 0.08).toColor(),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.gamepad,
          size: 48,
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
    );
  }

  Widget _buildAddCard({required bool isFocused}) {
    return GestureDetector(
      onTap: () async {
        final state = context.read<GameLibraryState>();
        if (state.currentProfile == null) return;
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditGameScreen()),
        );
        if (result != null && result is Game) {
          await state.addGame(result);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isFocused
              ? Border.all(color: Colors.white, width: 2)
              : Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
          color: Colors.black26,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_rounded,
              color: isFocused
                  ? const Color(0xFF0070D1)
                  : Colors.white.withValues(alpha: 0.3),
              size: 60,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
        ),
      ),
      child: Row(
        children: [
          _buildControlHint('✕', 'Select', const Color(0xFF0070D1)),
          const SizedBox(width: 20),
          _buildControlHint('○', 'Back', const Color(0xFF8a8a8a)),
          const SizedBox(width: 20),
          _buildControlHint('△', 'Options', const Color(0xFF00A651)),
          const Spacer(),
          const Text(
            '← → Navigate    Enter Select    Esc Logout',
            style: TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildControlHint(String symbol, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.5),
          ),
          child: Center(
            child: Text(
              symbol,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF666666), fontSize: 12),
        ),
      ],
    );
  }

  void _onItemTap(GameLibraryState state) {
    if (_focusedIndex < state.games.length) {
      // final game = state.games[_focusedIndex];
      // Navigator.push(
      //   context,
      //   PageRouteBuilder(
      //     pageBuilder: (_, _, _) => GameDetailScreen(game: game),
      //     transitionDuration: const Duration(milliseconds: 400),
      //     transitionsBuilder: (_, animation, _, child) {
      //       return FadeTransition(
      //         opacity: CurvedAnimation(
      //           parent: animation,
      //           curve: Curves.easeInOut,
      //         ),
      //         child: child,
      //       );
      //     },
      //   ),
      // );
    } else {
      // Add game
      if (state.currentProfile == null) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddEditGameScreen()),
      ).then((result) {
        if (result != null && result is Game) {
          state.addGame(result);
        }
      });
    }
  }

  void _showLogoutConfirm() {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        title: const Text('Log out?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Return to profile selection?',
          style: TextStyle(color: Color(0xFF8a8a8a)),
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
              await context.read<GameLibraryState>().logout();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                Navigator.pushReplacement(
                  // ignore: use_build_context_synchronously
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, _, _) => const LandingScreen(),
                    transitionDuration: const Duration(milliseconds: 400),
                    transitionsBuilder: (_, animation, _, child) =>
                        FadeTransition(opacity: animation, child: child),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0070D1),
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  Color _hexToColor(String hex) {
    final hexStr = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexStr', radix: 16));
  }
}
