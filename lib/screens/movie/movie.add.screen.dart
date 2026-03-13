import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:movie_app/services/movie/movie.service.dart';
import 'package:movie_app/states/movie/movie.state.dart';
import 'package:movie_app/utils/upload_image.util.dart';

class MovieAddScreen extends StatefulWidget {
  static const String routeName = '/movie/add';

  static void push(BuildContext context) {
    context.push(routeName);
  }

  const MovieAddScreen({super.key});

  @override
  State<MovieAddScreen> createState() => _MovieAddScreenState();
}

class _MovieAddScreenState extends State<MovieAddScreen> {
  late TextEditingController titleController;
  DateTime? selectedDate;
  String? selectedImagePath;
  String contentType = 'image/jpeg';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController();
    _handleSharedMedia();
  }

  void _handleSharedMedia() {
    // Check if app was launched from share intent
    ReceiveSharingIntent.instance.getInitialMedia().then((files) {
      if (files.isNotEmpty && files[0].path.isNotEmpty) {
        _loadSharedImage(files[0]);
      }
      ReceiveSharingIntent.instance.reset();
    });
  }

  void _loadSharedImage(SharedMediaFile file) {
    setState(() {
      selectedImagePath = file.path;
      contentType = file.mimeType ?? 'image/jpeg';
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (image != null) {
      setState(() {
        selectedImagePath = image.path;
        contentType = _getMimeType(image.path);
      });
    }
  }

  String _getMimeType(String filePath) {
    final ext = filePath.toLowerCase().split('.').last;
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _addMovie() async {
    if (titleController.text.isEmpty ||
        selectedImagePath == null ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields and select image'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final tempId = DateTime.now().millisecondsSinceEpoch;
      final savedImagePath = await ImageManager.instance
          .saveImage(selectedImagePath!, tempId);

      MovieService.instance.addMovie(
        title: titleController.text,
        imageUrl: savedImagePath,
        releaseDate: selectedDate!,
        contentType: contentType,
      );

      if (mounted) {
        MovieState.of(context).fetchMovies();
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Movie')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Title field
            TextField(
              controller: titleController,
              autofocus: true,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                hintText: 'Movie title',
                labelText: 'Title',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Image picker
            Text(
              'Movie Image',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: isLoading ? null : _pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: selectedImagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(selectedImagePath!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 48,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to select image',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Release date picker
            Text(
              'Release Date',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: isLoading ? null : _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  selectedDate != null
                      ? '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'
                      : 'Select a date',
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Add button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _addMovie,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Add Movie'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}