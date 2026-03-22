import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../controllers/theme_controller.dart';
import '../../../data/services/bible_service.dart';
import '../controllers/bible_controller.dart';

class BibleView extends GetView<BibleController> {
  const BibleView({super.key});

  static const List<Map<String, String>> _translations = [
    {'label': 'WEB', 'value': 'web'},
    {'label': 'KJV', 'value': 'kjv'},
    {'label': 'ASV', 'value': 'asv'},
  ];

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      appBar: AppBar(
        backgroundColor: themeController.surfaceColor,
        elevation: 0,
        title: Obx(
          () => Text(
            '${controller.currentBook.value} ${controller.currentChapter.value}',
            style: GoogleFonts.inter(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: themeController.textPrimaryColor,
            ),
          ),
        ),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                controller.isCurrentFavorite
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: controller.isCurrentFavorite
                    ? primaryColor
                    : themeController.textPrimaryColor,
              ),
              onPressed: controller.toggleFavorite,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.menu_book_outlined,
              color: themeController.textPrimaryColor,
            ),
            onPressed: () => _showBookSelector(themeController),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _buildSearchField(themeController, primaryColor),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: Obx(
              () => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final item = _translations[index];
                  final selected =
                      controller.currentTranslation.value == item['value'];
                  return _BibleChip(
                    label: item['label']!,
                    selected: selected,
                    primaryColor: primaryColor,
                    textColor: themeController.textPrimaryColor,
                    borderColor: themeController.borderColor,
                    onTap: () => controller.changeTranslation(item['value']!),
                  );
                },
                separatorBuilder: (_, separatorIndex) =>
                    const SizedBox(width: 8),
                itemCount: _translations.length,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildReferenceStrips(themeController, primaryColor),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final passage = controller.currentPassage.value;
              if (passage == null) {
                return Center(
                  child: Text(
                    'Aucun chapitre chargé.',
                    style: GoogleFonts.inter(
                      color: themeController.textSecondaryColor,
                    ),
                  ),
                );
              }

              final verses = controller.visibleVerses;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: themeController.surfaceColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                passage.reference,
                                style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: themeController.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                passage.isRemote
                                    ? 'Source distante connectée'
                                    : 'Mode secours hors-ligne',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: themeController.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${verses.length} versets',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (verses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'Aucun verset ne correspond à votre recherche.',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: themeController.textSecondaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...verses.map(
                      (verse) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _VerseCard(
                          verse: verse,
                          themeController: themeController,
                        ),
                      ),
                    ),
                ],
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: controller.previousChapter,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _showChapterSelector(themeController),
                  icon: const Icon(Icons.grid_view_rounded),
                  label: Obx(
                    () => Text(
                      '${controller.currentBook.value} ${controller.currentChapter.value}',
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: controller.nextChapter,
                icon: const Icon(Icons.arrow_forward_ios_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return TextField(
      controller: controller.verseSearchController,
      onChanged: controller.updateVerseSearch,
      style: GoogleFonts.inter(color: themeController.textPrimaryColor),
      decoration: InputDecoration(
        hintText: 'Filtrer les versets du chapitre...',
        prefixIcon: Icon(
          Icons.search,
          color: themeController.textSecondaryColor,
        ),
        suffixIcon: Obx(() {
          if (controller.searchQuery.value.isEmpty) {
            return const SizedBox.shrink();
          }
          return IconButton(
            icon: Icon(Icons.close, color: themeController.textSecondaryColor),
            onPressed: controller.clearVerseSearch,
          );
        }),
        filled: true,
        fillColor: themeController.surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeController.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeController.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primaryColor, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildReferenceStrips(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return Column(
      children: [
        Obx(() {
          final favorites = controller.favoriteChapters;
          if (favorites.isEmpty) return const SizedBox.shrink();
          return SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final item = favorites[index];
                return _BibleChip(
                  label: 'Favori: ${item.label}',
                  selected: false,
                  primaryColor: primaryColor,
                  textColor: primaryColor,
                  borderColor: primaryColor.withValues(alpha: 0.25),
                  onTap: () => controller.openReference(item),
                );
              },
              separatorBuilder: (_, separatorIndex) => const SizedBox(width: 8),
              itemCount: favorites.length,
            ),
          );
        }),
        const SizedBox(height: 8),
        Obx(() {
          final recents = controller.recentChapters;
          if (recents.isEmpty) return const SizedBox.shrink();
          return SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final item = recents[index];
                return _BibleChip(
                  label: item.label,
                  selected: false,
                  primaryColor: primaryColor,
                  textColor: themeController.textPrimaryColor,
                  borderColor: themeController.borderColor,
                  onTap: () => controller.openReference(item),
                );
              },
              separatorBuilder: (_, separatorIndex) => const SizedBox(width: 8),
              itemCount: recents.length,
            ),
          );
        }),
      ],
    );
  }

  void _showBookSelector(ThemeController themeController) {
    final searchController = TextEditingController();
    final searchQuery = ''.obs;

    Get.bottomSheet(
      Obx(
        () => Container(
          color: themeController.surfaceColor,
          height: Get.height * 0.78,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: themeController.borderColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) => searchQuery.value = value.trim(),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un livre...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _BibleChip(
                      label: 'Tous',
                      selected: controller.selectedTestament.value == 'ALL',
                      primaryColor: themeController.primaryColor.value,
                      textColor: themeController.textPrimaryColor,
                      borderColor: themeController.borderColor,
                      onTap: () => controller.changeTestament('ALL'),
                    ),
                    const SizedBox(width: 8),
                    _BibleChip(
                      label: 'Ancien',
                      selected: controller.selectedTestament.value == 'OLD',
                      primaryColor: themeController.primaryColor.value,
                      textColor: themeController.textPrimaryColor,
                      borderColor: themeController.borderColor,
                      onTap: () => controller.changeTestament('OLD'),
                    ),
                    const SizedBox(width: 8),
                    _BibleChip(
                      label: 'Nouveau',
                      selected: controller.selectedTestament.value == 'NEW',
                      primaryColor: themeController.primaryColor.value,
                      textColor: themeController.textPrimaryColor,
                      borderColor: themeController.borderColor,
                      onTap: () => controller.changeTestament('NEW'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredBooks(searchQuery.value).length,
                  itemBuilder: (context, index) {
                    final book = _filteredBooks(searchQuery.value)[index];
                    return ListTile(
                      title: Text(book),
                      selected: controller.currentBook.value == book,
                      onTap: () {
                        controller.changeBook(book);
                        Get.back();
                        _showChapterSelector(themeController);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  List<String> _filteredBooks(String query) {
    final service = Get.find<BibleService>();
    return service.getBooks(
      query: query,
      testament: controller.selectedTestament.value,
    );
  }

  void _showChapterSelector(ThemeController themeController) {
    Get.bottomSheet(
      Container(
        color: themeController.surfaceColor,
        padding: const EdgeInsets.all(16),
        height: Get.height * 0.56,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choisir un chapitre',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: themeController.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Text(
                controller.currentBook.value,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: themeController.textSecondaryColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(
                () => SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: List.generate(controller.chapterCount, (index) {
                      final chapter = index + 1;
                      final selected =
                          controller.currentChapter.value == chapter;
                      return GestureDetector(
                        onTap: () {
                          controller.changeChapter(chapter);
                          Get.back();
                        },
                        child: Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? themeController.primaryColor.value
                                : themeController.backgroundColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '$chapter',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : themeController.textPrimaryColor,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _BibleChip extends StatelessWidget {
  const _BibleChip({
    required this.label,
    required this.selected,
    required this.primaryColor,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color primaryColor;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? primaryColor : borderColor),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({required this.verse, required this.themeController});

  final BibleVerse verse;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: SelectableText.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${verse.number}  ',
              style: GoogleFonts.inter(
                color: themeController.primaryColor.value,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            TextSpan(
              text: verse.text,
              style: GoogleFonts.inter(
                color: themeController.textPrimaryColor,
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
