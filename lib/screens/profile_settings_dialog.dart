import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_library_state.dart';
import '../models/profile.dart';

void showProfileSettingsDialog(BuildContext parentContext, Profile profile) {
  final nameController = TextEditingController(text: profile.name);
  final List<String> colors = [
    '#0070D1',
    '#E60012',
    '#00A651',
    '#FF6600',
    '#9B59B6',
    '#1ABC9C',
    '#F39C12',
    '#E91E63',
  ];
  String selectedColor = profile.avatarColor;

  showDialog(
    context: parentContext,
    barrierColor: Colors.black87,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        title: const Text(
          'Profile Settings',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar preview
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _hexToColor(selectedColor),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Center(
                child: Text(
                  nameController.text.isNotEmpty
                      ? nameController.text[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF0070D1)),
                ),
              ),
              onChanged: (_) => setDialogState(() {}),
            ),
            const SizedBox(height: 16),
            const Text(
              'Color',
              style: TextStyle(color: Color(0xFF8a8a8a), fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: colors.map((c) {
                return GestureDetector(
                  onTap: () => setDialogState(() => selectedColor = c),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _hexToColor(c),
                      border: c == selectedColor
                          ? Border.all(color: Colors.white, width: 3)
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
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: dialogContext,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF1a1a1a),
                  title: const Text(
                    'Delete Profile?',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: const Text(
                    'This will also delete all games associated with this profile.',
                    style: TextStyle(color: Color(0xFF8a8a8a)),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Color(0xFF8a8a8a)),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE60012),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true && dialogContext.mounted) {
                final state = parentContext.read<GameLibraryState>();
                await state.deleteProfile(profile.id);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFE60012)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8a8a8a)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              final state = parentContext.read<GameLibraryState>();
              await state.updateProfile(
                profile.copyWith(name: name, avatarColor: selectedColor),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0070D1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

Color _hexToColor(String hex) {
  final hexStr = hex.replaceAll('#', '');
  return Color(int.parse('FF$hexStr', radix: 16));
}
