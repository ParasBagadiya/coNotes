import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import '../models/note.dart';

class NoteProvider with ChangeNotifier {
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _showFavoritesOnly = false;

  //Available category
  final List<String> _categories = [
    'All',
    'Personal',
    'Work',
    'Ideas',
    'Shopping',
    'Important',
    'Other',
  ];

  List<Note> get notes {
    List<Note> filteredNotes = _notes;

    // Apply favorite filter first
    if (_showFavoritesOnly) {
      filteredNotes = filteredNotes.where((note) => note.isFavorite).toList();
    }

    // Then apply category filter
    if (_selectedCategory != 'All') {
      filteredNotes = filteredNotes
          .where((note) => note.category == _selectedCategory)
          .toList();
    }

    // Then apply search filter
    if (_searchQuery.isNotEmpty) {
      return _filteredNotes;
    }

    return filteredNotes;
  }

  //Getter for favourite only
  bool get showFavoritesOnly => _showFavoritesOnly;

  //Toggle Favourite filter
  void toggleFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  //Toggle Favourite status for a note
  void toggleFavorite(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _notes[index] = Note(
        id: id,
        title: _notes[index].title,
        content: _notes[index].content,
        category: _notes[index].category,
        isFavorite: !_notes[index].isFavorite, // Toggle favorite
        createdAt: _notes[index].createdAt,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  // Get favorite notes count
  int get favoritesCount {
    return _notes.where((note) => note.isFavorite).length;
  }

  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Map<String, int> get categoryCounts {
    final counts = <String, int>{};
    for (var category in _categories) {
      if (category == 'All') {
        counts[category] = _notes.length;
      } else {
        counts[category] = _notes
            .where((note) => note.category == category)
            .length;
      }
    }
    return counts;
  }

  //set Selected category
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Get a note by ID
  Note getNoteById(String id) {
    try {
      return _notes.firstWhere((note) => note.id == id);
    } catch (e) {
      // Return a default note if not found (this should not happen in normal usage)
      return Note.createNew('', '', 'Personal');
    }
  }

  // Add new note
  void addNote(String title, String content, String category) {
    final newNote = Note.createNew(title, content, category);
    _notes.add(newNote);
    notifyListeners();
  }

  // Update existing note
  void updateNote(String id, String title, String content, String category) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _notes[index] = Note(
        id: id,
        title: title,
        content: content,
        category: category,
        isFavorite: _notes[index].isFavorite,
        createdAt: _notes[index].createdAt,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  // Delete note
  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  List<Note> getNotesByCategory(String category) {
    if (category == 'All') return _notes;
    return _notes.where((note) => note.category == category).toList();
  }

  //search method
  void searchNotes(String query) {
    _searchQuery = query.trim().toLowerCase();

    if (_searchQuery.isEmpty) {
      _filteredNotes = _notes;
    } else {
      _filteredNotes = _notes.where((note) {
        final titleMatch = note.title.toLowerCase().contains(_searchQuery);
        final contentMatch = note.content.toLowerCase().contains(_searchQuery);
        final categoryMatch = note.category.toLowerCase().contains(
          _searchQuery,
        );
        return titleMatch || contentMatch || categoryMatch;
      }).toList();
    }

    notifyListeners();
  }

  //cleat seatch
  void clearSearch() {
    _searchQuery = '';
    _filteredNotes = _notes;
    notifyListeners();
  }

  //Get search result count
  int get searchResultCount => _filteredNotes.length;
  // Get notes count (for your home screen)
  int get notesCount => _notes.length;

  //updated
}
