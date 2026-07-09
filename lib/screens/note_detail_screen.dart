import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_helper.dart';

class NoteDetailScreen extends StatefulWidget {
  final Note? note;
  final String fontSize;

  const NoteDetailScreen({super.key, this.note, required this.fontSize});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  
  String _category = 'Umum';
  bool _isPinned = false;
  int _colorValue = 0xFFFFFFFF; // Default Putih
  
  final List<String> _categories = ['Umum', 'Kerja', 'Pribadi', 'Belanja', 'Ide', 'Lainnya'];
  
  final List<int> _colors = [
    0xFFFFFFFF, // Putih / Default
    0xFFFFF9E6, // Cream
    0xFFE6F4EA, // Mint
    0xFFE8F0FE, // Soft Blue
    0xFFF3E8FF, // Lavender
    0xFFFCE8E6, // Soft Pink
  ];

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _category = widget.note!.category;
      _isPinned = widget.note!.isPinned;
      _colorValue = widget.note!.colorValue;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  double _getFontSize(double baseSize) {
    switch (widget.fontSize) {
      case 'small':
        return baseSize * 0.85;
      case 'large':
        return baseSize * 1.2;
      case 'medium':
      default:
        return baseSize;
    }
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final now = DateTime.now();
    final note = Note(
      id: widget.note?.id,
      title: title,
      content: content,
      category: _category,
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
      colorValue: _colorValue,
      isPinned: _isPinned,
    );

    if (widget.note == null) {
      await DatabaseHelper.instance.create(note);
    } else {
      await DatabaseHelper.instance.update(note);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteNote() async {
    if (widget.note != null) {
      await DatabaseHelper.instance.delete(widget.note!.id!);
      if (mounted) {
        Navigator.pop(context, 'deleted');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Background color of screen matches pastel color when selected
    Color scaffoldBgColor = Color(_colorValue);
    
    // Text colors in note editor should be dark for pastel background readability
    const Color editorTextColor = Colors.black87;
    const Color editorHintColor = Colors.black45;

    return Scaffold(
      backgroundColor: scaffoldBgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: editorTextColor,
        actions: [
          IconButton(
            icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            color: _isPinned ? Colors.amber.shade900 : editorTextColor,
            tooltip: _isPinned ? 'Lepas Sematan' : 'Sematkan',
            onPressed: () {
              setState(() {
                _isPinned = !_isPinned;
              });
            },
          ),
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Catatan',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus Catatan?'),
                    content: const Text('Apakah Anda yakin ingin menghapus catatan ini secara permanen?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _deleteNote();
                        },
                        child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Simpan',
            onPressed: _saveNote,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Category Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                children: [
                  Text(
                    'Kategori:',
                    style: TextStyle(
                      fontSize: _getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: editorTextColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _category,
                        dropdownColor: scaffoldBgColor,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.black87),
                        style: TextStyle(
                          color: editorTextColor,
                          fontSize: _getFontSize(14),
                          fontWeight: FontWeight.w500,
                        ),
                        items: _categories.map((String cat) {
                          return DropdownMenuItem<String>(
                            value: cat,
                            child: Text(cat),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _category = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Title Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: TextField(
                controller: _titleController,
                maxLines: 1,
                style: TextStyle(
                  fontSize: _getFontSize(22),
                  fontWeight: FontWeight.bold,
                  color: editorTextColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Judul',
                  hintStyle: TextStyle(
                    fontSize: _getFontSize(22),
                    fontWeight: FontWeight.bold,
                    color: editorHintColor,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
            
            // Content Input
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: TextField(
                  controller: _contentController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: TextStyle(
                    fontSize: _getFontSize(16),
                    color: editorTextColor,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Mulai menulis catatan...',
                    hintStyle: TextStyle(
                      fontSize: _getFontSize(16),
                      color: editorHintColor,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),

            // Color Selector Bar (Pastel Colors)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.04),
                border: Border(
                  top: BorderSide(color: Colors.black.withValues(alpha: 0.06), width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20.0, bottom: 10.0),
                    child: Text(
                      'Pilih Warna Latar:',
                      style: TextStyle(
                        fontSize: _getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: editorTextColor,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _colors.length,
                      itemBuilder: (context, index) {
                        final colorVal = _colors[index];
                        final isSelected = _colorValue == colorVal;
                        
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _colorValue = colorVal;
                            });
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.symmetric(horizontal: 6.0),
                            decoration: BoxDecoration(
                              color: Color(colorVal),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.black87
                                    : Colors.black.withValues(alpha: 0.15),
                                width: isSelected ? 2.5 : 1,
                              ),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
