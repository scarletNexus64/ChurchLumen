import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import 'storage_service.dart';

class BibleBook {
  const BibleBook({
    required this.name,
    required this.queryName,
    required this.chapters,
    required this.testament,
  });

  final String name;
  final String queryName;
  final int chapters;
  final String testament;
}

class BibleVerse {
  const BibleVerse({required this.number, required this.text});

  final int number;
  final String text;
}

class BibleReference {
  const BibleReference({
    required this.book,
    required this.chapter,
    required this.translation,
  });

  final String book;
  final int chapter;
  final String translation;

  String get label => '$book $chapter';

  Map<String, dynamic> toJson() => {
    'book': book,
    'chapter': chapter,
    'translation': translation,
  };

  factory BibleReference.fromJson(Map<String, dynamic> json) {
    return BibleReference(
      book: json['book']?.toString() ?? 'Genèse',
      chapter: int.tryParse(json['chapter']?.toString() ?? '1') ?? 1,
      translation: json['translation']?.toString() ?? 'web',
    );
  }
}

class BibleChapterContent {
  const BibleChapterContent({
    required this.reference,
    required this.book,
    required this.chapter,
    required this.translation,
    required this.verses,
    required this.isRemote,
  });

  final String reference;
  final String book;
  final int chapter;
  final String translation;
  final List<BibleVerse> verses;
  final bool isRemote;

  String get fullText => verses
      .map((verse) => '${verse.number}. ${verse.text.trim()}')
      .join('\n\n');
}

class BibleService extends GetxService {
  BibleService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://bible-api.com/',
          connectTimeout: const Duration(milliseconds: 10000),
          receiveTimeout: const Duration(milliseconds: 10000),
        ),
      );

  static const String _recentsKey = 'bible.recents';
  static const String _favoritesKey = 'bible.favorites';

  final StorageService _storage = Get.find<StorageService>();
  final Dio _dio;
  final Map<String, BibleChapterContent> _memoryCache = {};

  final List<BibleBook> _books = const [
    BibleBook(
      name: 'Genèse',
      queryName: 'Genesis',
      chapters: 50,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Exode',
      queryName: 'Exodus',
      chapters: 40,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Lévitique',
      queryName: 'Leviticus',
      chapters: 27,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Nombres',
      queryName: 'Numbers',
      chapters: 36,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Deutéronome',
      queryName: 'Deuteronomy',
      chapters: 34,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Josué',
      queryName: 'Joshua',
      chapters: 24,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Juges',
      queryName: 'Judges',
      chapters: 21,
      testament: 'OLD',
    ),
    BibleBook(name: 'Ruth', queryName: 'Ruth', chapters: 4, testament: 'OLD'),
    BibleBook(
      name: '1 Samuel',
      queryName: '1 Samuel',
      chapters: 31,
      testament: 'OLD',
    ),
    BibleBook(
      name: '2 Samuel',
      queryName: '2 Samuel',
      chapters: 24,
      testament: 'OLD',
    ),
    BibleBook(
      name: '1 Rois',
      queryName: '1 Kings',
      chapters: 22,
      testament: 'OLD',
    ),
    BibleBook(
      name: '2 Rois',
      queryName: '2 Kings',
      chapters: 25,
      testament: 'OLD',
    ),
    BibleBook(
      name: '1 Chroniques',
      queryName: '1 Chronicles',
      chapters: 29,
      testament: 'OLD',
    ),
    BibleBook(
      name: '2 Chroniques',
      queryName: '2 Chronicles',
      chapters: 36,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Esdras',
      queryName: 'Ezra',
      chapters: 10,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Néhémie',
      queryName: 'Nehemiah',
      chapters: 13,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Esther',
      queryName: 'Esther',
      chapters: 10,
      testament: 'OLD',
    ),
    BibleBook(name: 'Job', queryName: 'Job', chapters: 42, testament: 'OLD'),
    BibleBook(
      name: 'Psaumes',
      queryName: 'Psalms',
      chapters: 150,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Proverbes',
      queryName: 'Proverbs',
      chapters: 31,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Ecclésiaste',
      queryName: 'Ecclesiastes',
      chapters: 12,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Cantique des Cantiques',
      queryName: 'Song of Solomon',
      chapters: 8,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Ésaïe',
      queryName: 'Isaiah',
      chapters: 66,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Jérémie',
      queryName: 'Jeremiah',
      chapters: 52,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Lamentations',
      queryName: 'Lamentations',
      chapters: 5,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Ézéchiel',
      queryName: 'Ezekiel',
      chapters: 48,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Daniel',
      queryName: 'Daniel',
      chapters: 12,
      testament: 'OLD',
    ),
    BibleBook(name: 'Osée', queryName: 'Hosea', chapters: 14, testament: 'OLD'),
    BibleBook(name: 'Joël', queryName: 'Joel', chapters: 3, testament: 'OLD'),
    BibleBook(name: 'Amos', queryName: 'Amos', chapters: 9, testament: 'OLD'),
    BibleBook(
      name: 'Abdias',
      queryName: 'Obadiah',
      chapters: 1,
      testament: 'OLD',
    ),
    BibleBook(name: 'Jonas', queryName: 'Jonah', chapters: 4, testament: 'OLD'),
    BibleBook(
      name: 'Michée',
      queryName: 'Micah',
      chapters: 7,
      testament: 'OLD',
    ),
    BibleBook(name: 'Nahum', queryName: 'Nahum', chapters: 3, testament: 'OLD'),
    BibleBook(
      name: 'Habacuc',
      queryName: 'Habakkuk',
      chapters: 3,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Sophonie',
      queryName: 'Zephaniah',
      chapters: 3,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Aggée',
      queryName: 'Haggai',
      chapters: 2,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Zacharie',
      queryName: 'Zechariah',
      chapters: 14,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Malachie',
      queryName: 'Malachi',
      chapters: 4,
      testament: 'OLD',
    ),
    BibleBook(
      name: 'Matthieu',
      queryName: 'Matthew',
      chapters: 28,
      testament: 'NEW',
    ),
    BibleBook(name: 'Marc', queryName: 'Mark', chapters: 16, testament: 'NEW'),
    BibleBook(name: 'Luc', queryName: 'Luke', chapters: 24, testament: 'NEW'),
    BibleBook(name: 'Jean', queryName: 'John', chapters: 21, testament: 'NEW'),
    BibleBook(name: 'Actes', queryName: 'Acts', chapters: 28, testament: 'NEW'),
    BibleBook(
      name: 'Romains',
      queryName: 'Romans',
      chapters: 16,
      testament: 'NEW',
    ),
    BibleBook(
      name: '1 Corinthiens',
      queryName: '1 Corinthians',
      chapters: 16,
      testament: 'NEW',
    ),
    BibleBook(
      name: '2 Corinthiens',
      queryName: '2 Corinthians',
      chapters: 13,
      testament: 'NEW',
    ),
    BibleBook(
      name: 'Galates',
      queryName: 'Galatians',
      chapters: 6,
      testament: 'NEW',
    ),
    BibleBook(
      name: 'Éphésiens',
      queryName: 'Ephesians',
      chapters: 6,
      testament: 'NEW',
    ),
    BibleBook(
      name: 'Philippiens',
      queryName: 'Philippians',
      chapters: 4,
      testament: 'NEW',
    ),
    BibleBook(
      name: 'Colossiens',
      queryName: 'Colossians',
      chapters: 4,
      testament: 'NEW',
    ),
    BibleBook(
      name: '1 Thessaloniciens',
      queryName: '1 Thessalonians',
      chapters: 5,
      testament: 'NEW',
    ),
    BibleBook(
      name: '2 Thessaloniciens',
      queryName: '2 Thessalonians',
      chapters: 3,
      testament: 'NEW',
    ),
    BibleBook(
      name: '1 Timothée',
      queryName: '1 Timothy',
      chapters: 6,
      testament: 'NEW',
    ),
    BibleBook(
      name: '2 Timothée',
      queryName: '2 Timothy',
      chapters: 4,
      testament: 'NEW',
    ),
    BibleBook(name: 'Tite', queryName: 'Titus', chapters: 3, testament: 'NEW'),
    BibleBook(
      name: 'Philémon',
      queryName: 'Philemon',
      chapters: 1,
      testament: 'NEW',
    ),
    BibleBook(
      name: 'Hébreux',
      queryName: 'Hebrews',
      chapters: 13,
      testament: 'NEW',
    ),
    BibleBook(
      name: 'Jacques',
      queryName: 'James',
      chapters: 5,
      testament: 'NEW',
    ),
    BibleBook(
      name: '1 Pierre',
      queryName: '1 Peter',
      chapters: 5,
      testament: 'NEW',
    ),
    BibleBook(
      name: '2 Pierre',
      queryName: '2 Peter',
      chapters: 3,
      testament: 'NEW',
    ),
    BibleBook(
      name: '1 Jean',
      queryName: '1 John',
      chapters: 5,
      testament: 'NEW',
    ),
    BibleBook(
      name: '2 Jean',
      queryName: '2 John',
      chapters: 1,
      testament: 'NEW',
    ),
    BibleBook(
      name: '3 Jean',
      queryName: '3 John',
      chapters: 1,
      testament: 'NEW',
    ),
    BibleBook(name: 'Jude', queryName: 'Jude', chapters: 1, testament: 'NEW'),
    BibleBook(
      name: 'Apocalypse',
      queryName: 'Revelation',
      chapters: 22,
      testament: 'NEW',
    ),
  ];

  List<BibleBook> getBookItems({String query = '', String testament = 'ALL'}) {
    final normalizedQuery = query.trim().toLowerCase();
    return _books.where((book) {
      final testamentMatches =
          testament == 'ALL' || testament == book.testament;
      final queryMatches =
          normalizedQuery.isEmpty ||
          book.name.toLowerCase().contains(normalizedQuery);
      return testamentMatches && queryMatches;
    }).toList();
  }

  List<String> getBooks({String query = '', String testament = 'ALL'}) {
    return getBookItems(
      query: query,
      testament: testament,
    ).map((book) => book.name).toList();
  }

  int getChapterCount(String book) {
    return _books.firstWhereOrNull((item) => item.name == book)?.chapters ?? 0;
  }

  Future<BibleChapterContent> getChapter(
    String book,
    int chapter, {
    String translation = 'web',
  }) async {
    final cacheKey = '$book|$chapter|$translation';
    final cached = _memoryCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    try {
      final bookInfo = _books.firstWhere((item) => item.name == book);
      final response = await _dio.get(
        Uri.encodeComponent('${bookInfo.queryName} $chapter'),
        queryParameters: {
          'translation': translation,
          'single_chapter_book_matching': 'indifferent',
        },
      );

      final payload = response.data;
      if (payload is Map<String, dynamic>) {
        final versesRaw = payload['verses'];
        if (versesRaw is List && versesRaw.isNotEmpty) {
          final verses = versesRaw
              .whereType<Map<String, dynamic>>()
              .map(
                (verse) => BibleVerse(
                  number: int.tryParse(verse['verse']?.toString() ?? '0') ?? 0,
                  text: verse['text']?.toString().trim() ?? '',
                ),
              )
              .where((verse) => verse.text.isNotEmpty)
              .toList();

          final result = BibleChapterContent(
            reference: payload['reference']?.toString() ?? '$book $chapter',
            book: book,
            chapter: chapter,
            translation: payload['translation_id']?.toString() ?? translation,
            verses: verses,
            isRemote: true,
          );
          _memoryCache[cacheKey] = result;
          return result;
        }
      }
    } catch (_) {
      // Fall back to local excerpts if network/API is unavailable.
    }

    final fallback = _fallbackChapter(book, chapter, translation);
    _memoryCache[cacheKey] = fallback;
    return fallback;
  }

  Future<String> getChapterText(
    String book,
    int chapter, {
    String translation = 'web',
  }) async {
    final passage = await getChapter(book, chapter, translation: translation);
    return passage.fullText;
  }

  Future<void> saveRecentChapter(
    String book,
    int chapter, {
    String translation = 'web',
  }) async {
    final items = getRecentChapters()
        .where(
          (item) =>
              !(item.book == book &&
                  item.chapter == chapter &&
                  item.translation == translation),
        )
        .toList();
    items.insert(
      0,
      BibleReference(book: book, chapter: chapter, translation: translation),
    );
    final trimmed = items.take(10).map((item) => item.toJson()).toList();
    await _storage.saveString(_recentsKey, jsonEncode(trimmed));
  }

  List<BibleReference> getRecentChapters() {
    return _decodeReferenceList(_storage.getString(_recentsKey));
  }

  List<BibleReference> getFavoriteChapters() {
    return _decodeReferenceList(_storage.getString(_favoritesKey));
  }

  bool isFavoriteChapter(
    String book,
    int chapter, {
    String translation = 'web',
  }) {
    return getFavoriteChapters().any(
      (item) =>
          item.book == book &&
          item.chapter == chapter &&
          item.translation == translation,
    );
  }

  Future<void> toggleFavoriteChapter(
    String book,
    int chapter, {
    String translation = 'web',
  }) async {
    final favorites = getFavoriteChapters();
    final exists = favorites.any(
      (item) =>
          item.book == book &&
          item.chapter == chapter &&
          item.translation == translation,
    );

    final updated = exists
        ? favorites
              .where(
                (item) =>
                    !(item.book == book &&
                        item.chapter == chapter &&
                        item.translation == translation),
              )
              .toList()
        : [
            BibleReference(
              book: book,
              chapter: chapter,
              translation: translation,
            ),
            ...favorites,
          ];

    await _storage.saveString(
      _favoritesKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
  }

  List<BibleReference> _decodeReferenceList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(BibleReference.fromJson)
            .toList();
      }
    } catch (_) {
      // Ignore invalid cached payload.
    }
    return const [];
  }

  BibleChapterContent _fallbackChapter(
    String book,
    int chapter,
    String translation,
  ) {
    final key = '$book|$chapter';
    final fallbackVerses = _fallbackTexts[key];
    if (fallbackVerses != null) {
      return BibleChapterContent(
        reference: '$book $chapter',
        book: book,
        chapter: chapter,
        translation: translation,
        verses: fallbackVerses
            .asMap()
            .entries
            .map(
              (entry) => BibleVerse(number: entry.key + 1, text: entry.value),
            )
            .toList(),
        isRemote: false,
      );
    }

    return BibleChapterContent(
      reference: '$book $chapter',
      book: book,
      chapter: chapter,
      translation: translation,
      verses: const [
        BibleVerse(
          number: 1,
          text:
              'Le texte complet de ce chapitre nécessite une connexion vers la source biblique distante.',
        ),
        BibleVerse(
          number: 2,
          text:
              'Vous pouvez toutefois continuer à naviguer, enregistrer ce chapitre en favori et consulter votre historique hors-ligne.',
        ),
      ],
      isRemote: false,
    );
  }

  static const Map<String, List<String>> _fallbackTexts = {
    'Genèse|1': [
      'Au commencement, Dieu créa les cieux et la terre.',
      'La terre était informe et vide; il y avait des ténèbres à la surface de l’abîme, et l’Esprit de Dieu se mouvait au-dessus des eaux.',
      'Dieu dit: Que la lumière soit! Et la lumière fut.',
      'Dieu vit que la lumière était bonne; et Dieu sépara la lumière d’avec les ténèbres.',
      'Dieu appela la lumière jour, et il appela les ténèbres nuit.',
    ],
    'Psaumes|23': [
      'L’Éternel est mon berger: je ne manquerai de rien.',
      'Il me fait reposer dans de verts pâturages, il me dirige près des eaux paisibles.',
      'Il restaure mon âme, il me conduit dans les sentiers de la justice, à cause de son nom.',
      'Quand je marche dans la vallée de l’ombre de la mort, je ne crains aucun mal, car tu es avec moi.',
      'Oui, le bonheur et la grâce m’accompagneront tous les jours de ma vie.',
    ],
    'Jean|3': [
      'Or, il y avait parmi les pharisiens un chef des Juifs, nommé Nicodème.',
      'Il vint, lui, auprès de Jésus, de nuit, et lui dit: Rabbi, nous savons que tu es un docteur venu de Dieu.',
      'Jésus lui répondit: En vérité, en vérité, je te le dis, si un homme ne naît de nouveau, il ne peut voir le royaume de Dieu.',
      'Car Dieu a tant aimé le monde qu’il a donné son Fils unique, afin que quiconque croit en lui ne périsse point, mais qu’il ait la vie éternelle.',
    ],
    'Romains|8': [
      'Il n’y a donc maintenant aucune condamnation pour ceux qui sont en Jésus-Christ.',
      'En effet, la loi de l’Esprit de vie en Jésus-Christ m’a affranchi de la loi du péché et de la mort.',
      'Nous savons, du reste, que toutes choses concourent au bien de ceux qui aiment Dieu.',
      'Si Dieu est pour nous, qui sera contre nous?',
    ],
  };
}
