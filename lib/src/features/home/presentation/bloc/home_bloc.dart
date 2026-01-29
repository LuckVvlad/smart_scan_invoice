import 'dart:io';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ImagePicker _picker = ImagePicker();

  HomeBloc() : super(HomeInitial()) {
    on<PickImageEvent>(_onPickImage);
    on<UploadImageEvent>(_onUploadImage);
    on<ResetHomeEvent>(_onResetHome);
    on<RemoveImageEvent>(_onRemoveImage);
    on<ReorderImageEvent>(_onReorderImage);
    on<TestConnectionEvent>(_onTestConnection);
  }

  Future<void> _onPickImage(PickImageEvent event, Emitter<HomeState> emit) async {
    List<String> currentImages = [];
    if (state is HomeImagePicked) {
      currentImages = List.from((state as HomeImagePicked).imagePaths);
    }

    emit(HomeLoading());
    try {
      if (event.source == ImageSource.gallery) {
        // Permet de sélectionner plusieurs images dans la galerie
        final List<XFile> images = await _picker.pickMultiImage();
        if (images.isNotEmpty) {
          currentImages.addAll(images.map((e) => e.path));
          emit(HomeImagePicked(currentImages));
        } else {
          currentImages.isNotEmpty ? emit(HomeImagePicked(currentImages)) : emit(HomeInitial());
        }
      } else {
        // Caméra : une seule image à la fois
        final XFile? image = await _picker.pickImage(source: event.source);
        if (image != null) {
          currentImages.add(image.path);
          emit(HomeImagePicked(currentImages));
        } else {
          currentImages.isNotEmpty ? emit(HomeImagePicked(currentImages)) : emit(HomeInitial());
        }
      }
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> _onUploadImage(UploadImageEvent event, Emitter<HomeState> emit) async {
    emit(HomeUploading(event.imagePaths));
    try {
      // Création d'un ID unique pour le "dossier" de cette facture
      String docId = event.folderName.trim();
      if (docId.isEmpty) {
        docId = DateTime.now().millisecondsSinceEpoch.toString();
      }
      List<String> downloadUrls = [];
      final supabase = Supabase.instance.client;

      for (int i = 0; i < event.imagePaths.length; i++) {
        final File file = File(event.imagePaths[i]);
        final String fileName = 'invoices/$docId/page_$i.jpg';

        // Upload vers le bucket 'invoices'
        await supabase.storage.from('invoices').upload(
              fileName,
              file,
              fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
            );

        // Récupération de l'URL publique
        final String url = supabase.storage.from('invoices').getPublicUrl(fileName);
        downloadUrls.add(url);
      }

      // Sauvegarde des métadonnées dans la table 'invoices'
      await supabase.from('invoices').insert({
        'id': docId,
        'folder_name': docId,
        'image_urls': downloadUrls,
        'page_count': downloadUrls.length,
        'status': 'pending_review',
      });

      emit(HomeUploadSuccess(downloadUrls));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> _onResetHome(ResetHomeEvent event, Emitter<HomeState> emit) async {
    final currentState = state;
    if (currentState is HomeImagePicked) {
      for (var path in currentState.imagePaths) {
        try {
          final file = File(path);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (_) {}
      }
    }
    emit(HomeInitial());
  }

  void _onRemoveImage(RemoveImageEvent event, Emitter<HomeState> emit) {
    if (state is HomeImagePicked) {
      final List<String> currentImages = List.from((state as HomeImagePicked).imagePaths);
      currentImages.removeAt(event.index);
      if (currentImages.isEmpty) {
        emit(HomeInitial());
      } else {
        emit(HomeImagePicked(currentImages));
      }
    }
  }

  void _onReorderImage(ReorderImageEvent event, Emitter<HomeState> emit) {
    if (state is HomeImagePicked) {
      final List<String> currentImages = List.from((state as HomeImagePicked).imagePaths);
      int oldIndex = event.oldIndex;
      int newIndex = event.newIndex;

      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final String item = currentImages.removeAt(oldIndex);
      currentImages.insert(newIndex, item);

      emit(HomeImagePicked(currentImages));
    }
  }

  Future<void> _onTestConnection(TestConnectionEvent event, Emitter<HomeState> emit) async {
    try {
      // Tente une requête simple sur Supabase
      await Supabase.instance.client.from('invoices').select().limit(1);
      emit(const HomeError("Connexion Supabase : OK ✅"));
    } catch (e) {
      emit(HomeError("Erreur de connexion Supabase : $e"));
    }
  }
}
