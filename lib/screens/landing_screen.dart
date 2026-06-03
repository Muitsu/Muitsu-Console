import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/game_library_state.dart';
import '../models/profile.dart';
import '../widgets/particle_background.dart';
import '../widgets/window_controls.dart';
import 'home_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  int _focusedIndex = 0;
  final List<String> _avatarColors = [
    '#0070D1',
    '#E60012',
    '#00A651',
    '#FF6600',
    '#9B59B6',
    '#1ABC9C',
    '#F39C12',
    '#E91E63',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<GameLibraryState>();
      if (state.profiles.isNotEmpty) {
        setState(() => _focusedIndex = 0);
      }
    });
  }

  void _onSelectProfile(Profile? profile) async {
    if (profile == null) {
      _showCreateProfileDialog();
    } else {
      final state = context.read<GameLibraryState>();
      await state.selectProfile(profile);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, _, _) => const HomeScreen(),
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ),
                child: child,
              );
            },
          ),
        );
      }
    }
  }

  void _showCreateProfileDialog() {
    final nameController = TextEditingController();
    String selectedColor = _avatarColors[0];

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1a1a1a),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          title: const Text(
            'Create Profile',
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Profile Name',
                  hintStyle: const TextStyle(color: Color(0xFF666666)),
                  filled: true,
                  fillColor: const Color(0xFF0a0a0a),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF0070D1)),
                  ),
                ),
                onSubmitted: (_) => _createProfile(
                  nameController,
                  selectedColor,
                  dialogContext,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose Color',
                style: TextStyle(color: Color(0xFF8a8a8a), fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _avatarColors.map((c) {
                  final isSelected = c == selectedColor;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _hexToColor(c),
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: _hexToColor(c).withValues(alpha: 0.5),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF8a8a8a)),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  _createProfile(nameController, selectedColor, dialogContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0070D1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createProfile(
    TextEditingController controller,
    String color,
    BuildContext dialogContext,
  ) async {
    final name = controller.text.trim();
    if (name.isEmpty) return;
    final state = context.read<GameLibraryState>();
    final profile = await state.createProfile(name, color: color);
    if (dialogContext.mounted) Navigator.pop(dialogContext);
    _onSelectProfile(profile);
  }

  Color _hexToColor(String hex) {
    final hexStr = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexStr', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKeyEvent: (event) {
          final state = context.read<GameLibraryState>();
          final totalItems = state.profiles.length + 1;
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
              if (_focusedIndex == state.profiles.length) {
                _showCreateProfileDialog();
              } else if (_focusedIndex < state.profiles.length) {
                _onSelectProfile(state.profiles[_focusedIndex]);
              }
            }
          }
        },
        child: Stack(
          children: [
            // Background particles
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

            // Main content
            SafeArea(
              // Add top padding so content doesn't hide under the drag bar
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 40,
                ), // matches WindowTitleBar height
                child: Column(
                  children: [
                    // Clock row (below drag bar now)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          StreamBuilder(
                            stream: Stream.periodic(const Duration(seconds: 1)),
                            builder: (_, _) {
                              final now = DateTime.now();
                              final hour = now.hour > 12
                                  ? now.hour - 12
                                  : (now.hour == 0 ? 12 : now.hour);
                              final minute = now.minute.toString().padLeft(
                                2,
                                '0',
                              );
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
                    ),

                    const Spacer(),

                    // Welcome text
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                                'Welcome Back',
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 400.ms)
                              .slideX(begin: -0.2, end: 0),

                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.gamepad,
                                color: Color(0xFF0070D1),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Who's using this controller?",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF8a8a8a),
                                ),
                              ),
                            ],
                          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),

                    Consumer<GameLibraryState>(
                      builder: (context, state, _) {
                        final items = [...state.profiles, null];
                        return Center(
                          child: SizedBox(
                            height: 140,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize
                                    .min, // Shrinks the row tightly around items
                                mainAxisAlignment: MainAxisAlignment
                                    .center, // Centers them perfectly
                                children: List.generate(items.length, (index) {
                                  final profile = items[index];
                                  final isFocused = index == _focusedIndex;
                                  final isAdd = profile == null;

                                  return Padding(
                                    // Simulates the separatorBuilder spacing
                                    padding: EdgeInsets.only(
                                      right: index == items.length - 1 ? 0 : 20,
                                    ),
                                    child:
                                        GestureDetector(
                                          onTap: () {
                                            setState(
                                              () => _focusedIndex = index,
                                            );
                                            _onSelectProfile(profile);
                                          },
                                          child: Column(
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                width: isFocused ? 110 : 80,
                                                height: isFocused ? 110 : 80,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: isAdd
                                                      ? const Color(0xFF2a2a2a)
                                                      : _hexToColor(
                                                          profile.avatarColor,
                                                        ),
                                                  border: isFocused
                                                      ? Border.all(
                                                          color: Colors.white,
                                                          width: 3,
                                                        )
                                                      : Border.all(
                                                          color: Colors.white
                                                              .withValues(
                                                                alpha: 0.2,
                                                              ),
                                                        ),
                                                  boxShadow: isFocused
                                                      ? [
                                                          BoxShadow(
                                                            color: isAdd
                                                                ? Colors.white
                                                                      .withValues(
                                                                        alpha:
                                                                            0.1,
                                                                      )
                                                                : _hexToColor(
                                                                    profile
                                                                        .avatarColor,
                                                                  ).withValues(
                                                                    alpha: 0.4,
                                                                  ),
                                                            blurRadius: 16,
                                                            spreadRadius: 2,
                                                          ),
                                                        ]
                                                      : null,
                                                ),
                                                child: isAdd
                                                    ? const Icon(
                                                        Icons.add,
                                                        color: Color(
                                                          0xFF888888,
                                                        ),
                                                        size: 36,
                                                      )
                                                    : Center(
                                                        child: Text(
                                                          profile
                                                                  .name
                                                                  .isNotEmpty
                                                              ? profile.name[0]
                                                                    .toUpperCase()
                                                              : '?',
                                                          style: TextStyle(
                                                            color: Colors.white
                                                                .withValues(
                                                                  alpha: 0.9,
                                                                ),
                                                            fontSize: isFocused
                                                                ? 32
                                                                : 28,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                isAdd
                                                    ? 'New User'
                                                    : profile.name,
                                                style: TextStyle(
                                                  color: isFocused
                                                      ? Colors.white
                                                      : const Color(0xFF666666),
                                                  fontSize: 13,
                                                  fontWeight: isFocused
                                                      ? FontWeight.w500
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ).animate().fadeIn(
                                          delay: Duration(
                                            milliseconds: 100 + index * 80,
                                          ),
                                          duration: 400.ms,
                                        ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const Spacer(),

                    // Bottom hint
                    const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Text(
                        'Press ○ / Enter to select    ← → to navigate    △ / Tab for options',
                        style: TextStyle(
                          color: Color(0xFF444444),
                          fontSize: 12,
                        ),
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
}
