class ContentModel {
  final String id;
  final String contentType; // ARTICLE, VIDEO, EVENT, AUDIO, POST, BOOK
  final String title;
  final String description;
  final List<String> mediaUrls;
  final String? thumbnailUrl;
  final ChurchInfo church;
  final AuthorInfo author;
  final int likesCount;
  final int commentsCount;
  final int viewsCount;
  final DateTime createdAt;
  final bool isLiked;
  final bool isBookmarked;
  final List<CommentModel> comments;

  // For events
  final DateTime? eventDate;
  final String? location;
  final double? price;

  ContentModel({
    required this.id,
    required this.contentType,
    required this.title,
    required this.description,
    this.mediaUrls = const [],
    this.thumbnailUrl,
    required this.church,
    required this.author,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.viewsCount = 0,
    required this.createdAt,
    this.isLiked = false,
    this.isBookmarked = false,
    this.comments = const [],
    this.eventDate,
    this.location,
    this.price,
  });

  ContentModel copyWith({
    bool? isLiked,
    int? likesCount,
    bool? isBookmarked,
    int? commentsCount,
    List<CommentModel>? comments,
  }) {
    return ContentModel(
      id: id,
      contentType: contentType,
      title: title,
      description: description,
      mediaUrls: mediaUrls,
      thumbnailUrl: thumbnailUrl,
      church: church,
      author: author,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      viewsCount: viewsCount,
      createdAt: createdAt,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      comments: comments ?? this.comments,
      eventDate: eventDate,
      location: location,
      price: price,
    );
  }

  factory ContentModel.fromJson(Map<String, dynamic> json) {
    List<String> medias = [];
    if (json['media_urls'] != null) {
      if (json['media_urls'] is List) {
        medias = List<String>.from(json['media_urls']);
      } else if (json['media_urls'] is String) {
        medias = [json['media_urls']];
      }
    }

    return ContentModel(
      id: json['id']?.toString() ?? '',
      contentType: json['content_type'] ?? 'POST',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      mediaUrls: medias,
      thumbnailUrl: json['thumbnail_url'],
      church: ChurchInfo.fromJson(json['church'] ?? {}),
      author: AuthorInfo(
        id: json['author_id']?.toString() ?? '',
        name: json['author_name'] ?? 'Inconnu',
        avatarUrl: json['author_picture'] ?? '',
      ),
      likesCount: json['likes_count'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
      viewsCount: json['views_count'] ?? 0,
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      isLiked: json['is_liked'] ?? false,
      isBookmarked: json['is_bookmarked'] ?? false,
      eventDate: json['event_date'] != null ? DateTime.tryParse(json['event_date']) : null,
      location: json['event_location'],
      price: json['event_price'] != null ? double.tryParse(json['event_price'].toString()) : null,
    );
  }

  // Mock data generator
  static List<ContentModel> getMockData() {
    return [
      ContentModel(
        id: '1',
        contentType: 'POST',
        title: 'Culte de louange et d\'adoration',
        description: 'Rejoignez-nous ce dimanche pour un moment puissant de louange et d\'adoration. Venez célébrer la présence de Dieu avec nous! 🙏✨',
        mediaUrls: [
          'https://images.unsplash.com/photo-1438032005730-c779502df39b?w=800',
        ],
        church: ChurchInfo(
          id: '1',
          name: 'Église de la Victoire',
          logoUrl: 'https://ui-avatars.com/api/?name=Église+Victoire&background=6366f1&color=fff',
        ),
        author: AuthorInfo(
          id: '1',
          name: 'Pasteur Jean Mukendi',
          avatarUrl: 'https://ui-avatars.com/api/?name=Jean+Mukendi&background=f59e0b&color=fff',
        ),
        likesCount: 245,
        commentsCount: 12,
        viewsCount: 1240,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        isLiked: false,
      ),
      ContentModel(
        id: '2',
        contentType: 'EVENT',
        title: 'Conférence: La Foi qui Transforme',
        description: 'Une soirée exceptionnelle avec le Dr. Marie Kabila. Découvrez comment la foi peut transformer votre vie. Inscription gratuite!',
        mediaUrls: [
          'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
        ],
        church: ChurchInfo(
          id: '2',
          name: 'Centre Chrétien Bethel',
          logoUrl: 'https://ui-avatars.com/api/?name=Centre+Bethel&background=ec4899&color=fff',
        ),
        author: AuthorInfo(
          id: '2',
          name: 'Dr. Marie Kabila',
          avatarUrl: 'https://ui-avatars.com/api/?name=Marie+Kabila&background=8b5cf6&color=fff',
        ),
        likesCount: 567,
        commentsCount: 34,
        viewsCount: 3420,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        eventDate: DateTime.now().add(const Duration(days: 7)),
        location: 'Kinshasa, RDC',
        price: 0,
      ),
      ContentModel(
        id: '3',
        contentType: 'VIDEO',
        title: 'Message du dimanche: L\'Amour de Dieu',
        description: 'Regardez le message puissant du dimanche dernier. Le Pasteur David nous parle de l\'amour inconditionnel de Dieu pour chacun de nous.',
        mediaUrls: [
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800',
        ],
        thumbnailUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800',
        church: ChurchInfo(
          id: '1',
          name: 'Église de la Victoire',
          logoUrl: 'https://ui-avatars.com/api/?name=Église+Victoire&background=6366f1&color=fff',
        ),
        author: AuthorInfo(
          id: '3',
          name: 'Pasteur David Nsayi',
          avatarUrl: 'https://ui-avatars.com/api/?name=David+Nsayi&background=10b981&color=fff',
        ),
        likesCount: 892,
        commentsCount: 67,
        viewsCount: 5240,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        isLiked: true,
      ),
      ContentModel(
        id: '4',
        contentType: 'ARTICLE',
        title: '5 Clés pour une Vie de Prière Efficace',
        description: 'La prière est le souffle de l\'âme. Découvrez ces 5 principes bibliques qui transformeront votre vie de prière et approfondiront votre relation avec Dieu.',
        mediaUrls: [
          'https://images.unsplash.com/photo-1519491050282-cf00c82424b4?w=800',
        ],
        church: ChurchInfo(
          id: '3',
          name: 'Église Évangélique Nouvelle Vie',
          logoUrl: 'https://ui-avatars.com/api/?name=Nouvelle+Vie&background=14b8a6&color=fff',
        ),
        author: AuthorInfo(
          id: '4',
          name: 'Évangéliste Sarah Lumbu',
          avatarUrl: 'https://ui-avatars.com/api/?name=Sarah+Lumbu&background=f97316&color=fff',
        ),
        likesCount: 1240,
        commentsCount: 89,
        viewsCount: 8750,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ContentModel(
        id: '5',
        contentType: 'POST',
        title: 'Témoignage: Dieu m\'a guéri!',
        description: 'Gloire à Dieu! Je veux partager avec vous comment Dieu m\'a miraculeusement guéri après 5 ans de maladie. Rien n\'est impossible à Dieu! 🙌',
        church: ChurchInfo(
          id: '2',
          name: 'Centre Chrétien Bethel',
          logoUrl: 'https://ui-avatars.com/api/?name=Centre+Bethel&background=ec4899&color=fff',
        ),
        author: AuthorInfo(
          id: '5',
          name: 'Grace Mbuyi',
          avatarUrl: 'https://ui-avatars.com/api/?name=Grace+Mbuyi&background=ef4444&color=fff',
        ),
        likesCount: 456,
        commentsCount: 28,
        viewsCount: 2340,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];
  }
}

class ChurchInfo {
  final String id;
  final String name;
  final String logoUrl;

  ChurchInfo({
    required this.id,
    required this.name,
    required this.logoUrl,
  });

  factory ChurchInfo.fromJson(Map<String, dynamic> json) {
    return ChurchInfo(
      id: json['id']?.toString() ?? '',
      name: json['title'] ?? 'Église Inconnue',
      logoUrl: json['logo_url'] ?? 'https://ui-avatars.com/api/?name=Church&background=6366f1&color=fff',
    );
  }
}

class AuthorInfo {
  final String id;
  final String name;
  final String avatarUrl;

  AuthorInfo({
    required this.id,
    required this.name,
    required this.avatarUrl,
  });
}

class CommentModel {
  final String id;
  final AuthorInfo author;
  final String content;
  final DateTime createdAt;
  final int likesCount;
  final bool isLiked;

  CommentModel({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.likesCount = 0,
    this.isLiked = false,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id']?.toString() ?? '',
      author: AuthorInfo(
        id: json['user_id']?.toString() ?? '',
        name: json['user_name'] ?? 'Inconnu',
        avatarUrl: json['user_picture'] ?? 'https://ui-avatars.com/api/?name=User',
      ),
      content: json['content'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      likesCount: json['likes_count'] ?? 0,
      isLiked: json['is_liked'] ?? false,
    );
  }

  static List<CommentModel> getMockComments() {
    return [
      CommentModel(
        id: '1',
        author: AuthorInfo(
          id: '10',
          name: 'Pierre Kalala',
          avatarUrl: 'https://ui-avatars.com/api/?name=Pierre+Kalala&background=3b82f6&color=fff',
        ),
        content: 'Amen! Que Dieu vous bénisse pour ce message 🙏',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        likesCount: 5,
      ),
      CommentModel(
        id: '2',
        author: AuthorInfo(
          id: '11',
          name: 'Esther Tshala',
          avatarUrl: 'https://ui-avatars.com/api/?name=Esther+Tshala&background=a855f7&color=fff',
        ),
        content: 'Merci pour ce partage inspirant! Gloire à Dieu',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        likesCount: 12,
        isLiked: true,
      ),
    ];
  }
}
