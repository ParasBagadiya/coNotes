import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';

class NoteEditorScreen extends StatefulWidget {
  final String? noteId;
  final bool isEditing;

  const NoteEditorScreen({super.key, this.noteId, required this.isEditing});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  String _selectedCategory = 'Personal'; // Default category
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();

    // If editing, load existing note data
    if (widget.isEditing && widget.noteId != null) {
      final noteProvider = Provider.of<NoteProvider>(context, listen: false);
      try {
        final note = noteProvider.getNoteById(widget.noteId!);
        _titleController.text = note.title;
        _contentController.text = note.content;
        _selectedCategory = note.category;
        _isFavorite = note.isFavorite;
      } catch (e) {
        _selectedCategory = 'Personal';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Get noteProvider correctly using Provider.of
    final noteProvider = Provider.of<NoteProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          //Favourite button toggle
          if (widget.isEditing)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.star : Icons.star_border,
                color: _isFavorite ? Colors.amber : Colors.white,
              ),
              onPressed: _toggleFavorite,
            ),
          if (widget.isEditing)
            IconButton(icon: const Icon(Icons.delete), onPressed: _deleteNote),
          IconButton(icon: const Icon(Icons.save), onPressed: _saveNote),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Category Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down),
                  style: const TextStyle(color: Colors.black87, fontSize: 16),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCategory = newValue!;
                    });
                  },
                  items: noteProvider.categories
                      .where((category) => category != 'All')
                      .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Row(
                            children: [
                              _getCategoryIcon(value),
                              const SizedBox(width: 8),
                              Text(value),
                            ],
                          ),
                        );
                      })
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title Field
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Content Field
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  hintText: 'Start writing...',
                  border: InputBorder.none,
                ),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    // Update the note's favorite status
    if (widget.noteId != null) {
      final noteProvider = Provider.of<NoteProvider>(context, listen: false);
      noteProvider.toggleFavorite(widget.noteId!);
    }
  }

  // Helper method to get icons for categories
  Widget _getCategoryIcon(String category) {
    switch (category) {
      case 'Personal':
        return const Icon(Icons.person, size: 20, color: Colors.blue);
      case 'Work':
        return const Icon(Icons.work, size: 20, color: Colors.green);
      case 'Ideas':
        return const Icon(Icons.lightbulb, size: 20, color: Colors.orange);
      case 'Shopping':
        return const Icon(Icons.shopping_cart, size: 20, color: Colors.purple);
      case 'Important':
        return const Icon(Icons.star, size: 20, color: Colors.red);
      case 'Other':
        return const Icon(Icons.category, size: 20, color: Colors.grey);
      default:
        return const Icon(Icons.category, size: 20, color: Colors.grey);
    }
  }

  //update

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    if (widget.isEditing && widget.noteId != null) {
      // Update existing note
      noteProvider.updateNote(
        widget.noteId!,
        title,
        content,
        _selectedCategory,
      );
    } else {
      // Create new note
      noteProvider.addNote(title, content, _selectedCategory);
    }

    Navigator.pop(context);
  }

  void _deleteNote() {
    if (widget.noteId != null) {
      final noteProvider = Provider.of<NoteProvider>(context, listen: false);
      noteProvider.deleteNote(widget.noteId!);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }
}
