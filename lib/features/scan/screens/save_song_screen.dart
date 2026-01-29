import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../models/song.dart';
import '../../../models/genre.dart';
import '../../../services/database_service.dart';
import '../../../services/scanner_service.dart';

class SaveSongScreen extends ConsumerStatefulWidget {
  const SaveSongScreen({super.key});

  @override
  ConsumerState<SaveSongScreen> createState() => _SaveSongScreenState();
}

class _SaveSongScreenState extends ConsumerState<SaveSongScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _composerController = TextEditingController();
  final _arrangerController = TextEditingController();
  Genre _selectedGenre = Genre.other;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _composerController.dispose();
    _arrangerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Save Song'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Preview of scanned pages
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: scanState.scannedPages.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(
                            File(scanState.scannedPages[index]),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image),
                              );
                            },
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${scanState.scannedPages.length} page(s)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),

            // Title field
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title *',
                hintText: 'Enter song title',
                prefixIcon: Icon(Icons.music_note),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Composer field
            TextFormField(
              controller: _composerController,
              decoration: const InputDecoration(
                labelText: 'Composer',
                hintText: 'Enter composer name',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Arranger field
            TextFormField(
              controller: _arrangerController,
              decoration: const InputDecoration(
                labelText: 'Arranger',
                hintText: 'Enter arranger name',
                prefixIcon: Icon(Icons.edit),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),

            // Genre selection
            Text(
              'Genre',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Genre.values.map((genre) {
                final isSelected = genre == _selectedGenre;
                return ChoiceChip(
                  label: Text(genre.displayName),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedGenre = genre);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Save button
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveSong,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Song'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveSong() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final scanState = ref.read(scanSessionProvider);
      final now = DateTime.now();

      final song = Song(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        composer: _composerController.text.trim().isEmpty
            ? null
            : _composerController.text.trim(),
        arranger: _arrangerController.text.trim().isEmpty
            ? null
            : _arrangerController.text.trim(),
        genre: _selectedGenre,
        imagePaths: List.from(scanState.scannedPages),
        createdAt: now,
        updatedAt: now,
      );

      await ref.read(songsNotifierProvider.notifier).addSong(song);
      ref.read(scanSessionProvider.notifier).clearSession();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${song.title}" saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/library');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving song: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
