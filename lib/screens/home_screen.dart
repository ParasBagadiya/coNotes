import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    Provider.of<NoteProvider>(context, listen: false).searchNotes(query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
    });
    Provider.of<NoteProvider>(context, listen: false).clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: _isSearching ? _buildSearchAppBar() : _buildNormalAppBar(),
      body: Consumer<NoteProvider>(
        builder: (context, noteProvider, child) {
          final notes = noteProvider.notes;
          final searchQuery = noteProvider.searchQuery;
          final selectedCategory = noteProvider.selectedCategory;
          final showFavoritesOnly = noteProvider.showFavoritesOnly;
          final favoritesCount = noteProvider.favoritesCount;

          // Show empty state
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getEmptyStateIcon(
                      searchQuery,
                      showFavoritesOnly,
                      selectedCategory,
                    ),
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getEmptyStateText(
                      searchQuery,
                      showFavoritesOnly,
                      selectedCategory,
                    ),
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getEmptyStateSubtext(
                      searchQuery,
                      showFavoritesOnly,
                      selectedCategory,
                    ),
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Category Filter Chips (only show when not searching)
              if (!_isSearching) _buildCategoryFilter(noteProvider),

              // Favorite Filter & Info Bar
              if (!_isSearching)
                _buildFavoriteFilterBar(noteProvider, favoritesCount),

              // Search results info
              if (searchQuery.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Found ${notes.length} note${notes.length == 1 ? '' : 's'} for "$searchQuery"',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // Category filter info
              if (selectedCategory != 'All' &&
                  searchQuery.isEmpty &&
                  !showFavoritesOnly)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Showing $selectedCategory notes',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          noteProvider.setCategory('All');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Favorite filter info
              if (showFavoritesOnly && searchQuery.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        'Showing ${notes.length} favorite note${notes.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          noteProvider.toggleFavoritesOnly();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Notes List
              Expanded(child: _buildNotesList(notes, noteProvider)),
            ],
          );
        },
      ),
      floatingActionButton: _isSearching
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const NoteEditorScreen(noteId: null, isEditing: false),
                  ),
                );
              },
              child: const Icon(Icons.add),
            ),
    );
  }

  // Favorite Filter Bar
  Widget _buildFavoriteFilterBar(
    NoteProvider noteProvider,
    int favoritesCount,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          // Favorite toggle button
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  noteProvider.toggleFavoritesOnly();
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: noteProvider.showFavoritesOnly
                        ? Colors.amber.withOpacity(0.1)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: noteProvider.showFavoritesOnly
                          ? Colors.amber
                          : Colors.grey[300]!,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.star,
                        size: 18,
                        color: noteProvider.showFavoritesOnly
                            ? Colors.amber
                            : Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Favorites',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: noteProvider.showFavoritesOnly
                              ? Colors.amber
                              : Colors.grey[700],
                        ),
                      ),
                      if (favoritesCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: noteProvider.showFavoritesOnly
                                ? Colors.amber
                                : Colors.grey[400],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            favoritesCount.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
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

  // Category Filter Chips
  Widget _buildCategoryFilter(NoteProvider noteProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: noteProvider.categories.map((category) {
            final isSelected = category == noteProvider.selectedCategory;
            final noteCount = noteProvider.categoryCounts[category] ?? 0;

            return Container(
              margin: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _getCategoryIcon(category),
                    const SizedBox(width: 6),
                    Text(category),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.3)
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        noteCount.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                selected: isSelected,
                onSelected: (selected) {
                  noteProvider.setCategory(category);
                },
                backgroundColor: Colors.grey[200],
                selectedColor: Colors.blue,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                checkmarkColor: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // Empty State Helpers
  IconData _getEmptyStateIcon(
    String searchQuery,
    bool showFavoritesOnly,
    String selectedCategory,
  ) {
    if (searchQuery.isNotEmpty) return Icons.search_off;
    if (showFavoritesOnly) return Icons.star_border;
    if (selectedCategory != 'All') return Icons.category_outlined;
    return Icons.note_add_outlined;
  }

  String _getEmptyStateText(
    String searchQuery,
    bool showFavoritesOnly,
    String selectedCategory,
  ) {
    if (searchQuery.isNotEmpty) return 'No notes found for "$searchQuery"';
    if (showFavoritesOnly) return 'No favorite notes yet';
    if (selectedCategory != 'All')
      return 'No notes in $selectedCategory category';
    return 'No notes yet';
  }

  String _getEmptyStateSubtext(
    String searchQuery,
    bool showFavoritesOnly,
    String selectedCategory,
  ) {
    if (searchQuery.isNotEmpty) return 'Try different keywords';
    if (showFavoritesOnly) return 'Star important notes to see them here';
    if (selectedCategory != 'All') return 'Create a note in this category';
    return 'Tap + to create your first note!';
  }

  // Category Icons
  Widget _getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return const Icon(Icons.all_inclusive, size: 18);
      case 'Personal':
        return const Icon(Icons.person, size: 18);
      case 'Work':
        return const Icon(Icons.work, size: 18);
      case 'Ideas':
        return const Icon(Icons.lightbulb, size: 18);
      case 'Shopping':
        return const Icon(Icons.shopping_cart, size: 18);
      case 'Important':
        return const Icon(Icons.star, size: 18);
      case 'Other':
        return const Icon(Icons.category, size: 18);
      default:
        return const Icon(Icons.category, size: 18);
    }
  }

  AppBar _buildNormalAppBar() {
    return AppBar(
      title: const Text('coNotes'),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            setState(() {
              _isSearching = true;
            });
          },
        ),
      ],
    );
  }

  AppBar _buildSearchAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _clearSearch,
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Search notes...',
          border: InputBorder.none,
          hintStyle: TextStyle(color: Colors.black12),
        ),
        style: const TextStyle(color: Colors.black45),
      ),
      actions: [
        if (_searchController.text.isNotEmpty)
          IconButton(icon: const Icon(Icons.clear), onPressed: _clearSearch),
      ],
    );
  }

  Widget _buildNotesList(List<Note> notes, NoteProvider noteProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        NoteEditorScreen(noteId: note.id, isEditing: true),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title with favorite and category
                    Row(
                      children: [
                        // Favorite Star
                        GestureDetector(
                          onTap: () {
                            noteProvider.toggleFavorite(note.id);
                          },
                          child: Icon(
                            note.isFavorite ? Icons.star : Icons.star_border,
                            size: 20,
                            color: note.isFavorite
                                ? Colors.amber
                                : Colors.grey[400],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Category Icon
                        _getCategoryIcon(note.category),
                        const SizedBox(width: 8),
                        // Title
                        Expanded(
                          child: Text(
                            note.title.isEmpty ? 'Untitled Note' : note.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Category Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(
                              note.category,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _getCategoryColor(
                                note.category,
                              ).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            note.category,
                            style: TextStyle(
                              fontSize: 10,
                              color: _getCategoryColor(note.category),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Note content preview
                    if (note.content.isNotEmpty)
                      Text(
                        note.content,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      Text(
                        'No additional content',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                    const SizedBox(height: 12),

                    // Footer with date
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(note.updatedAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const Spacer(),
                        if (note.isFavorite)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, size: 14, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(
                                'Favorite',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.amber,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper method for category colors
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Personal':
        return Colors.blue;
      case 'Work':
        return Colors.green;
      case 'Ideas':
        return Colors.orange;
      case 'Shopping':
        return Colors.purple;
      case 'Important':
        return Colors.red;
      case 'Other':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes < 1) return 'Just now';
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  //update
}
