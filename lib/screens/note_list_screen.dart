import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_helper.dart';
import '../services/preferences_service.dart';
import '../widgets/note_card.dart';
import 'note_detail_screen.dart';
import 'settings_screen.dart';

class NoteListScreen extends StatefulWidget {
  final VoidCallback onPreferencesChanged;

  const NoteListScreen({super.key, required this.onPreferencesChanged});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  
  bool _isGridView = true;
  String _fontSize = 'medium';
  String _sortOrder = 'recent';

  final List<String> _categories = ['Semua', 'Umum', 'Kerja', 'Pribadi', 'Belanja', 'Ide', 'Lainnya'];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _refreshNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final isGrid = await PreferencesService.instance.getViewMode();
    final font = await PreferencesService.instance.getFontSize();
    final sort = await PreferencesService.instance.getSortOrder();
    if (mounted) {
      setState(() {
        _isGridView = isGrid;
        _fontSize = font;
        _sortOrder = sort;
      });
    }
  }

  Future<void> _refreshNotes() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    final notes = await DatabaseHelper.instance.readAllNotes();
    if (mounted) {
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    }
  }

  void _onSearchQueryChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  List<Note> _getFilteredAndSortedNotes() {
    List<Note> filtered = List.from(_notes);

    // Filter Kategori
    if (_selectedCategory != 'Semua') {
      filtered = filtered.where((note) => note.category == _selectedCategory).toList();
    }

    // Filter Pencarian
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((note) {
        return note.title.toLowerCase().contains(query) ||
            note.content.toLowerCase().contains(query);
      }).toList();
    }

    // Urutan Pengurutan (dalam sub-bagian pinned/others, or secara keseluruhan)
    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'oldest':
          return a.updatedAt.compareTo(b.updatedAt);
        case 'az':
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case 'za':
          return b.title.toLowerCase().compareTo(a.title.toLowerCase());
        case 'recent':
        default:
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });

    return filtered;
  }

  Future<void> _toggleViewMode() async {
    final newValue = !_isGridView;
    await PreferencesService.instance.setViewMode(newValue);
    setState(() {
      _isGridView = newValue;
    });
    widget.onPreferencesChanged();
  }

  Future<void> _changeSortOrder(String newOrder) async {
    await PreferencesService.instance.setSortOrder(newOrder);
    setState(() {
      _sortOrder = newOrder;
    });
    widget.onPreferencesChanged();
  }

  void _deleteNoteWithUndo(Note note) async {
    await DatabaseHelper.instance.delete(note.id!);
    _refreshNotes();
    
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Catatan "${note.title.isEmpty ? 'Tanpa Judul' : note.title}" dihapus'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Batal',
            onPressed: () async {
              await DatabaseHelper.instance.create(note);
              _refreshNotes();
            },
          ),
        ),
      );
    }
  }

  double _getFontSize(double baseSize) {
    switch (_fontSize) {
      case 'small':
        return baseSize * 0.85;
      case 'large':
        return baseSize * 1.2;
      case 'medium':
      default:
        return baseSize;
    }
  }

  Widget _buildNotesSection(List<Note> notesList) {
    if (_isGridView) {
      return SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1.15,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = notesList[index];
            return NoteCard(
              note: note,
              fontSize: _fontSize,
              isGrid: true,
              onTap: () => _navigateToDetail(note),
            );
          },
          childCount: notesList.length,
        ),
      );
    } else {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = notesList[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: NoteCard(
                note: note,
                fontSize: _fontSize,
                isGrid: false,
                onTap: () => _navigateToDetail(note),
              ),
            );
          },
          childCount: notesList.length,
        ),
      );
    }
  }

  Future<void> _navigateToDetail([Note? note]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteDetailScreen(
          note: note,
          fontSize: _fontSize,
        ),
      ),
    );

    if (result == true) {
      _refreshNotes();
    } else if (result == 'deleted' && note != null) {
      _deleteNoteWithUndo(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allNotes = _getFilteredAndSortedNotes();
    
    // Pisahkan catatan tersemat dan biasa
    final pinnedNotes = allNotes.where((n) => n.isPinned).toList();
    final otherNotes = allNotes.where((n) => !n.isPinned).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar Premium
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                'Catatan Saya',
                style: TextStyle(
                  fontSize: _getFontSize(24),
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(_isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined),
                  tooltip: _isGridView ? 'Tampilan Daftar' : 'Tampilan Grid',
                  onPressed: _toggleViewMode,
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.sort_outlined),
                  tooltip: 'Urutkan Catatan',
                  onSelected: _changeSortOrder,
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'recent',
                      child: Row(
                        children: [
                          Icon(Icons.access_time_outlined, color: _sortOrder == 'recent' ? theme.colorScheme.primary : null),
                          const SizedBox(width: 8),
                          Text('Terbaru', style: TextStyle(fontWeight: _sortOrder == 'recent' ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'oldest',
                      child: Row(
                        children: [
                          Icon(Icons.history_outlined, color: _sortOrder == 'oldest' ? theme.colorScheme.primary : null),
                          const SizedBox(width: 8),
                          Text('Terlama', style: TextStyle(fontWeight: _sortOrder == 'oldest' ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'az',
                      child: Row(
                        children: [
                          Icon(Icons.sort_by_alpha_outlined, color: _sortOrder == 'az' ? theme.colorScheme.primary : null),
                          const SizedBox(width: 8),
                          Text('Judul A-Z', style: TextStyle(fontWeight: _sortOrder == 'az' ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'za',
                      child: Row(
                        children: [
                          Icon(Icons.sort_by_alpha_outlined, color: _sortOrder == 'za' ? theme.colorScheme.primary : null),
                          const SizedBox(width: 8),
                          Text('Judul Z-A', style: TextStyle(fontWeight: _sortOrder == 'za' ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Pengaturan',
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsScreen(
                          onPreferencesChanged: () {
                            _loadPreferences();
                            widget.onPreferencesChanged();
                          },
                        ),
                      ),
                    );
                    _refreshNotes();
                  },
                ),
              ],
            ),

            // Search Bar & Kategori
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  children: [
                    // Search Bar Glassmorphic Style
                    Container(
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.brightness == Brightness.dark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.black.withValues(alpha: 0.05),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchQueryChanged,
                        style: TextStyle(fontSize: _getFontSize(14)),
                        decoration: InputDecoration(
                          hintText: 'Cari catatan...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchQueryChanged('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Kategori Bar
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final isSelected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: _getFontSize(12),
                                  color: isSelected
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.onSurfaceVariant,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: theme.colorScheme.primary,
                              backgroundColor: theme.brightness == Brightness.dark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.black.withValues(alpha: 0.03),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide.none,
                              ),
                              showCheckmark: false,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedCategory = cat;
                                  });
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            if (_isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (allNotes.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchQuery.isNotEmpty || _selectedCategory != 'Semua'
                            ? Icons.search_off_outlined
                            : Icons.note_alt_outlined,
                        size: 72,
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isNotEmpty || _selectedCategory != 'Semua'
                            ? 'Tidak ada catatan yang cocok'
                            : 'Mulai menulis catatan Anda!',
                        style: TextStyle(
                          fontSize: _getFontSize(16),
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _searchQuery.isNotEmpty || _selectedCategory != 'Semua'
                            ? 'Coba ubah kata kunci atau kategori filter.'
                            : 'Ketuk tombol + di bawah untuk menambahkan baru.',
                        style: TextStyle(
                          fontSize: _getFontSize(12),
                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Bagian Catatan Tersemat
              if (pinnedNotes.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0, bottom: 8.0, top: 4.0),
                    child: Text(
                      'DISEMATKAN',
                      style: TextStyle(
                        fontSize: _getFontSize(11),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: _buildNotesSection(pinnedNotes),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],

              // Bagian Catatan Lainnya
              if (otherNotes.isNotEmpty) ...[
                if (pinnedNotes.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
                      child: Text(
                        'LAINNYA',
                        style: TextStyle(
                          fontSize: _getFontSize(11),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: _buildNotesSection(otherNotes),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 80)), // beri ruang untuk FAB
              ],
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToDetail(),
        label: Text(
          'Catatan',
          style: TextStyle(fontSize: _getFontSize(14), fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.add),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
