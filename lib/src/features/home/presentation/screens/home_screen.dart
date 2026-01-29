import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_scan_invoice/src/features/home/presentation/bloc/home_bloc.dart';
import 'package:smart_scan_invoice/src/features/home/presentation/screens/invoices_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartScan Invoice'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'Voir les factures',
            onPressed: () {
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const InvoicesListScreen()));
            },
          ),
        ],
      ),
      body: BlocConsumer<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state is HomeUploadSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Document envoyé (${state.downloadUrls.length} pages) !')),
            );
            _nameController.clear();
            context.read<HomeBloc>().add(ResetHomeEvent());
          } else if (state is HomeError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (state is HomeImagePicked || state is HomeUploading) {
            final List<String> imagePaths = state is HomeImagePicked
                ? (state).imagePaths
                : (state as HomeUploading).imagePaths;
            final bool isUploading = state is HomeUploading;

            return Column(
                children: [
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: imagePaths.length,
                    onReorder: (oldIndex, newIndex) {
                      if (!isUploading) {
                        context.read<HomeBloc>().add(ReorderImageEvent(oldIndex, newIndex));
                      }
                    },
                    itemBuilder: (context, index) {
                      return Card(
                        key: ValueKey(imagePaths[index]),
                        child: ListTile(
                          leading: Image.file(File(imagePaths[index]), width: 50, height: 50, fit: BoxFit.cover),
                          title: Text('Page ${index + 1}'),
                          trailing: isUploading
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    context.read<HomeBloc>().add(RemoveImageEvent(index));
                                  },
                                ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameController,
                        enabled: !isUploading,
                        decoration: const InputDecoration(
                          labelText: 'Nom du dossier (optionnel)',
                          hintText: 'Laisser vide pour auto-générer',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.folder),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (!isUploading) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => context.read<HomeBloc>().add(const PickImageEvent(ImageSource.camera)),
                              icon: const Icon(Icons.add_a_photo),
                              label: const Text('Ajouter Photo'),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => context.read<HomeBloc>().add(const PickImageEvent(ImageSource.gallery)),
                              icon: const Icon(Icons.add_photo_alternate),
                              label: const Text('Ajouter Galerie'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                  ElevatedButton.icon(
                    onPressed: isUploading
                        ? null
                        : () {
                            final name = _nameController.text.trim();
                            // Validation : Interdire les caractères spéciaux qui posent problème dans les chemins/IDs
                            if (name.isNotEmpty && RegExp(r'[/\\[\]*?#]').hasMatch(name)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Le nom contient des caractères interdits (/, \\, [, ], *, ?, #)')),
                              );
                              return;
                            }

                            context
                                .read<HomeBloc>()
                                .add(UploadImageEvent(imagePaths, _nameController.text));
                          },
                    icon: isUploading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(isUploading ? 'Envoi en cours...' : 'Envoyer le dossier'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: isUploading ? null : () {
                      _nameController.clear();
                      context.read<HomeBloc>().add(ResetHomeEvent());
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('Tout effacer'),
                  ),
                ],
              ),
            ),
              ],
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.read<HomeBloc>().add(const PickImageEvent(ImageSource.camera)),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Prendre une photo'),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => context.read<HomeBloc>().add(const PickImageEvent(ImageSource.gallery)),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Choisir depuis la galerie'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
