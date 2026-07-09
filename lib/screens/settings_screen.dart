import 'package:flutter/material.dart';
import '../services/preferences_service.dart';
import '../services/database_helper.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onPreferencesChanged;

  const SettingsScreen({super.key, required this.onPreferencesChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDark = false;
  bool _isGrid = true;
  String _fontSize = 'medium';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final isDark = await PreferencesService.instance.getThemeMode();
    final isGrid = await PreferencesService.instance.getViewMode();
    final fontSize = await PreferencesService.instance.getFontSize();
    if (mounted) {
      setState(() {
        _isDark = isDark;
        _isGrid = isGrid;
        _fontSize = fontSize;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleTheme(bool value) async {
    await PreferencesService.instance.setThemeMode(value);
    if (mounted) {
      setState(() {
        _isDark = value;
      });
    }
    widget.onPreferencesChanged();
  }

  Future<void> _toggleView(bool value) async {
    await PreferencesService.instance.setViewMode(value);
    if (mounted) {
      setState(() {
        _isGrid = value;
      });
    }
    widget.onPreferencesChanged();
  }

  Future<void> _changeFontSize(String? value) async {
    if (value != null) {
      await PreferencesService.instance.setFontSize(value);
      if (mounted) {
        setState(() {
          _fontSize = value;
        });
      }
      widget.onPreferencesChanged();
    }
  }

  Future<void> _clearAllNotes() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Catatan?'),
        content: const Text(
          'Tindakan ini akan menghapus seluruh catatan Anda secara permanen dari penyimpanan SQLite. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua catatan berhasil dihapus!'),
            backgroundColor: Colors.red,
          ),
        );
        widget.onPreferencesChanged();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Tampilan section
          _buildSectionHeader(context, 'Tampilan & Tema'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 1,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Gunakan tema gelap untuk kenyamanan mata'),
                  value: _isDark,
                  onChanged: _toggleTheme,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.grid_view_outlined),
                  title: const Text('Tampilan Grid'),
                  subtitle: const Text('Aktifkan tata letak grid dua kolom'),
                  value: _isGrid,
                  onChanged: _toggleView,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.format_size_outlined),
                  title: const Text('Ukuran Teks'),
                  subtitle: const Text('Sesuaikan ukuran teks dalam catatan'),
                  trailing: DropdownButton<String>(
                    value: _fontSize,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(
                        value: 'small',
                        child: Text('Kecil'),
                      ),
                      DropdownMenuItem(
                        value: 'medium',
                        child: Text('Sedang'),
                      ),
                      DropdownMenuItem(
                        value: 'large',
                        child: Text('Besar'),
                      ),
                    ],
                    onChanged: _changeFontSize,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Data section
          _buildSectionHeader(context, 'Penyimpanan & Data'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 1,
            child: ListTile(
              leading: Icon(Icons.delete_sweep_outlined, color: Colors.red.shade700),
              title: Text(
                'Hapus Semua Catatan',
                style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Menghapus seluruh catatan permanen dari SQLite'),
              onTap: _clearAllNotes,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
