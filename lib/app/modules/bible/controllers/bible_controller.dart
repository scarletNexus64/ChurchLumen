import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/bible_service.dart';

class BibleController extends GetxController {
  final BibleService _bibleService = Get.find<BibleService>();
  final verseSearchController = TextEditingController();

  final RxString currentBook = 'Genèse'.obs;
  final RxInt currentChapter = 1.obs;
  final RxString currentTranslation = 'web'.obs;
  final Rxn<BibleChapterContent> currentPassage = Rxn<BibleChapterContent>();
  final RxString searchQuery = ''.obs;
  final RxString selectedTestament = 'ALL'.obs;
  final RxBool isLoading = false.obs;
  final RxList<BibleReference> recentChapters = <BibleReference>[].obs;
  final RxList<BibleReference> favoriteChapters = <BibleReference>[].obs;

  @override
  void onInit() {
    super.onInit();
    refreshSavedLists();
    final recent = recentChapters.firstOrNull;
    if (recent != null) {
      currentBook.value = recent.book;
      currentChapter.value = recent.chapter;
      currentTranslation.value = recent.translation;
    }
    loadChapter();
  }

  @override
  void onClose() {
    verseSearchController.dispose();
    super.onClose();
  }

  List<String> get books =>
      _bibleService.getBooks(testament: selectedTestament.value);

  int get chapterCount => _bibleService.getChapterCount(currentBook.value);

  bool get isCurrentFavorite => _bibleService.isFavoriteChapter(
    currentBook.value,
    currentChapter.value,
    translation: currentTranslation.value,
  );

  List<BibleVerse> get visibleVerses {
    final verses = currentPassage.value?.verses ?? const <BibleVerse>[];
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return verses;
    return verses
        .where((verse) => verse.text.toLowerCase().contains(query))
        .toList();
  }

  Future<void> loadChapter() async {
    try {
      isLoading.value = true;
      currentPassage.value = await _bibleService.getChapter(
        currentBook.value,
        currentChapter.value,
        translation: currentTranslation.value,
      );
      await _bibleService.saveRecentChapter(
        currentBook.value,
        currentChapter.value,
        translation: currentTranslation.value,
      );
      refreshSavedLists();
    } catch (e) {
      currentPassage.value = null;
      Get.snackbar(
        'Bible',
        'Impossible de charger ce chapitre.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void nextChapter() {
    if (currentChapter.value < chapterCount) {
      currentChapter.value++;
    } else {
      final currentIndex = books.indexOf(currentBook.value);
      if (currentIndex < books.length - 1) {
        currentBook.value = books[currentIndex + 1];
        currentChapter.value = 1;
      }
    }
    loadChapter();
  }

  void previousChapter() {
    if (currentChapter.value > 1) {
      currentChapter.value--;
    } else {
      final currentIndex = books.indexOf(currentBook.value);
      if (currentIndex > 0) {
        currentBook.value = books[currentIndex - 1];
        currentChapter.value = _bibleService.getChapterCount(currentBook.value);
      }
    }
    loadChapter();
  }

  void changeBook(String book) {
    currentBook.value = book;
    currentChapter.value = 1;
    loadChapter();
  }

  void changeChapter(int chapter) {
    currentChapter.value = chapter;
    loadChapter();
  }

  void updateVerseSearch(String value) {
    searchQuery.value = value.trim();
  }

  void clearVerseSearch() {
    verseSearchController.clear();
    searchQuery.value = '';
  }

  void changeTranslation(String translation) {
    currentTranslation.value = translation;
    loadChapter();
  }

  void changeTestament(String testament) {
    selectedTestament.value = testament;
  }

  Future<void> toggleFavorite() async {
    await _bibleService.toggleFavoriteChapter(
      currentBook.value,
      currentChapter.value,
      translation: currentTranslation.value,
    );
    refreshSavedLists();
  }

  void openReference(BibleReference reference) {
    currentBook.value = reference.book;
    currentChapter.value = reference.chapter;
    currentTranslation.value = reference.translation;
    loadChapter();
  }

  void refreshSavedLists() {
    recentChapters.value = _bibleService.getRecentChapters();
    favoriteChapters.value = _bibleService.getFavoriteChapters();
  }
}
