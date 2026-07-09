import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final String fontSize;
  final bool isGrid;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.fontSize,
    required this.isGrid,
    required this.onTap,
  });

  double _getFontSize(double baseSize) {
    switch (fontSize) {
      case 'small':
        return baseSize * 0.85;
      case 'large':
        return baseSize * 1.2;
      case 'medium':
      default:
        return baseSize;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Parse color
    Color cardColor = Color(note.colorValue);
    
    // Teks dan ikon menggunakan warna gelap (kontras dengan warna pastel)
    const Color textColor = Colors.black87;
    const Color subTextColor = Colors.black54;

    final formattedDate = DateFormat('dd MMM yyyy, HH:mm', 'id').format(note.updatedAt);

    Widget contentWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul & Pin
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                note.title.isEmpty ? 'Tanpa Judul' : note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: _getFontSize(16),
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            if (note.isPinned)
              Padding(
                padding: const EdgeInsets.only(left: 4.0),
                child: Icon(
                  Icons.push_pin,
                  color: Colors.amber.shade900,
                  size: _getFontSize(16),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        // Snippet Isi
        Text(
          note.content.isEmpty ? 'Tidak ada konten' : note.content,
          maxLines: isGrid ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: _getFontSize(13),
            color: subTextColor,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        // Spacer jika grid untuk mendorong tanggal ke bawah
        if (isGrid) const Spacer(),
        // Kategori & Tanggal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                note.category,
                style: TextStyle(
                  fontSize: _getFontSize(10),
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: _getFontSize(9.5),
                    color: subTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Hero(
      tag: 'note_${note.id}',
      child: Card(
        color: cardColor,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: note.isPinned
              ? BorderSide(color: Colors.amber.shade700.withValues(alpha: 0.8), width: 1.5)
              : BorderSide(color: Colors.grey.withValues(alpha: 0.15), width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: isGrid
                ? SizedBox(
                    height: 140, // Tinggi tetap di mode grid
                    child: contentWidget,
                  )
                : contentWidget,
          ),
        ),
      ),
    );
  }
}
