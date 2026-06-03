import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:muitsu_console/widgets/window_controls.dart';
import 'package:provider/provider.dart';
import '../services/game_library_state.dart';
import '../models/game.dart';

class AddEditGameScreen extends StatefulWidget {
  final Game? game;

  const AddEditGameScreen({super.key, this.game});

  @override
  State<AddEditGameScreen> createState() => _AddEditGameScreenState();
}

class _AddEditGameScreenState extends State<AddEditGameScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String? _executablePath;
  String? _backgroundImagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.game != null) {
      _titleController.text = widget.game!.title;
      _descController.text = widget.game!.description ?? '';
      _executablePath = widget.game!.executablePath;
      _backgroundImagePath = widget.game!.backgroundImagePath;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickExecutable() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _getExecutableExtensions(),
    );
    if (result != null && result.files.single.path != null) {
      setState(() => _executablePath = result.files.single.path);
      // Auto-fill title from filename if empty
      if (_titleController.text.isEmpty) {
        final name = result.files.single.name;
        _titleController.text = name.replaceAll(
          RegExp(r'\.(exe|lnk|app|bat|sh)$', caseSensitive: false),
          '',
        );
      }
    }
  }

  List<String> _getExecutableExtensions() {
    if (Platform.isWindows) return ['exe', 'lnk', 'bat'];
    if (Platform.isMacOS) return ['app'];
    return ['sh', 'AppImage', ''];
  }

  Future<void> _pickBackgroundImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result != null && result.files.single.path != null) {
      // ignore: use_build_context_synchronously
      final state = context.read<GameLibraryState>();
      try {
        final copiedPath = await state.copyImageToAppDir(
          result.files.single.path!,
        );
        setState(() => _backgroundImagePath = copiedPath);
      } catch (e) {
        // Fallback to original path
        setState(() => _backgroundImagePath = result.files.single.path);
      }
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _executablePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in the title and select an executable'),
          backgroundColor: Color(0xFFE60012),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final game = Game(
      id: widget.game?.id ?? '',
      title: title,
      executablePath: _executablePath!,
      backgroundImagePath: _backgroundImagePath,
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      addedAt: widget.game?.addedAt,
      lastPlayed: widget.game?.lastPlayed,
      playTimeMinutes: widget.game?.playTimeMinutes ?? 0,
      progressPercent: widget.game?.progressPercent ?? 0,
    );

    // If editing, update; if adding, the UUID will be empty, generate new
    if (widget.game == null) {
      // Generate new ID for new game
      final newGame = Game(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: game.title,
        executablePath: game.executablePath,
        backgroundImagePath: game.backgroundImagePath,
        description: game.description,
      );
      Navigator.pop(context, newGame);
    } else {
      Navigator.pop(context, game);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.game != null;

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          const Align(alignment: Alignment.topCenter, child: WindowTitleBar()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Scaffold(
                backgroundColor: Colors.black,
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: Text(
                    isEditing ? 'Edit Game' : 'Add Game',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  leading: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: GestureDetector(
                        onTap: _isSaving ? null : _save,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _isSaving
                                ? const Color(0xFF003366)
                                : const Color(0xFF0070D1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Save',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Background image preview
                      _buildImagePreview(),
                      const SizedBox(height: 28),

                      // Title field
                      _buildLabel('Game Title *'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        _titleController,
                        'Enter game title',
                        Icons.title,
                      ),

                      const SizedBox(height: 20),

                      // Executable path
                      _buildLabel('Executable Path *'),
                      const SizedBox(height: 8),
                      _buildPathField(
                        path: _executablePath,
                        placeholder: 'Select game executable',
                        icon: Icons.folder_open,
                        onTap: _pickExecutable,
                      ),

                      const SizedBox(height: 20),

                      // Background image path
                      _buildLabel('Background Image'),
                      const SizedBox(height: 8),
                      _buildPathField(
                        path: _backgroundImagePath,
                        placeholder: 'Choose background image',
                        icon: Icons.image,
                        onTap: _pickBackgroundImage,
                      ),

                      const SizedBox(height: 20),

                      // Description
                      _buildLabel('Description'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        _descController,
                        'Enter game description (optional)',
                        Icons.description,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return GestureDetector(
      onTap: _pickBackgroundImage,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF0a0a0a),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child:
            _backgroundImagePath != null &&
                File(_backgroundImagePath!).existsSync()
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(_backgroundImagePath!), fit: BoxFit.cover),
                    Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      alignment: Alignment.center,
                      child: const Text(
                        'Click to change',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 48,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Click to add background image',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF8a8a8a),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String placeholder,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: const TextStyle(color: Color(0xFF444444)),
        prefixIcon: Icon(icon, color: const Color(0xFF555555), size: 20),
        filled: true,
        fillColor: const Color(0xFF0a0a0a),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF0070D1), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPathField({
    required String? path,
    required String placeholder,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF0a0a0a),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF555555), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                path != null ? _shortenPath(path) : placeholder,
                style: TextStyle(
                  color: path != null ? Colors.white : const Color(0xFF444444),
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF555555), size: 20),
          ],
        ),
      ),
    );
  }

  String _shortenPath(String path) {
    final parts = path.split(RegExp(r'[/\\]'));
    if (parts.length <= 3) return path;
    return '.../${parts.sublist(parts.length - 3).join('/')}';
  }
}
