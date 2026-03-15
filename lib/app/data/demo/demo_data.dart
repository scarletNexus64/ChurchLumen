import '../models/chat_model.dart';
import '../models/church_model.dart';
import '../models/commission_model.dart';
import '../models/content_model.dart';
import '../models/donation_model.dart';
import '../models/notification_model.dart';
import '../models/notification_preferences_model.dart';
import '../models/testimony_model.dart';
import '../models/user_model.dart';

class DemoData {
  static final DateTime _now = DateTime.now();

  static ChurchMini get demoChurchMini => ChurchMini(
        id: 'demo-church',
        title: 'Christ Lumen Demo',
        code: 23701,
        city: 'Douala',
        country: 'Cameroun',
        status: 'APPROVED',
      );

  static UserModel demoUser() {
    return UserModel(
      id: 'demo-user',
      name: 'Roch Demo',
      phoneNumber: '+237699000111',
      pictureUrl:
          'https://ui-avatars.com/api/?name=Roch+Demo&background=2563eb&color=fff',
      role: 'USER',
      email: 'demo@christlumen.app',
      city: 'Douala',
      country: 'Cameroun',
      address: 'Akwa, Douala',
      currentChurch: demoChurchMini,
      churchRoles: [
        ChurchRole(
          church: demoChurchMini,
          role: 'OWNER',
          createdAt: _now.subtract(const Duration(days: 120)),
        ),
      ],
      notificationPreferences: const NotificationPreferencesModel(),
      createdAt: _now.subtract(const Duration(days: 240)),
      updatedAt: _now,
    );
  }

  static ChurchModel demoChurch() {
    return ChurchModel(
      id: demoChurchMini.id,
      code: demoChurchMini.code,
      title: demoChurchMini.title,
      status: 'APPROVED',
      lang: 'fr',
      description:
          'Version de demonstration autonome pour tester l’application sans backend.',
      logoUrl:
          'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
      city: demoChurchMini.city,
      country: demoChurchMini.country,
      membersCount: 124,
      adminsCount: 8,
      seats: 300,
      isPublic: true,
      isVerified: true,
      createdAt: _now.subtract(const Duration(days: 400)),
      updatedAt: _now,
    );
  }

  static List<UserModel> demoMembers() {
    final baseChurch = demoChurchMini;
    return [
      demoUser(),
      UserModel(
        id: 'member-1',
        name: 'Sarah Ndzi',
        phoneNumber: '+237677000222',
        pictureUrl:
            'https://ui-avatars.com/api/?name=Sarah+Ndzi&background=db2777&color=fff',
        role: 'USER',
        currentChurch: baseChurch,
        churchRoles: [
          ChurchRole(
            church: baseChurch,
            role: 'ADMIN',
            createdAt: _now.subtract(const Duration(days: 200)),
          ),
        ],
        createdAt: _now.subtract(const Duration(days: 200)),
        updatedAt: _now,
      ),
      UserModel(
        id: 'member-2',
        name: 'Joel Mbarga',
        phoneNumber: '+237655000333',
        pictureUrl:
            'https://ui-avatars.com/api/?name=Joel+Mbarga&background=059669&color=fff',
        role: 'USER',
        currentChurch: baseChurch,
        churchRoles: [
          ChurchRole(
            church: baseChurch,
            role: 'MEMBER',
            createdAt: _now.subtract(const Duration(days: 95)),
          ),
        ],
        createdAt: _now.subtract(const Duration(days: 95)),
        updatedAt: _now,
      ),
    ];
  }

  static List<ContentModel> demoFeed() {
    return [
      ContentModel(
        id: 'demo-post-1',
        contentType: 'POST',
        title: 'Bienvenue dans la demo Christ Lumen',
        description:
            'Cette version fonctionne sans backend et permet de tester les ecrans principaux.',
        mediaUrls: const [
          'https://images.unsplash.com/photo-1515169067868-5387ec356754?w=1200',
        ],
        church: ChurchInfo(
          id: demoChurchMini.id,
          name: demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: 'member-1',
          name: 'Sarah Ndzi',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Sarah+Ndzi&background=db2777&color=fff',
        ),
        likesCount: 184,
        commentsCount: 23,
        viewsCount: 910,
        createdAt: _now.subtract(const Duration(hours: 2)),
        comments: CommentModel.getMockComments().take(3).toList(),
      ),
      ContentModel(
        id: 'demo-event-1',
        contentType: 'EVENT',
        title: 'Veillee de priere et d’adoration',
        description:
            'Vendredi 20h. Une veillee ouverte a tous avec moments de priere, chants et enseignement.',
        mediaUrls: const [
          'https://images.unsplash.com/photo-1504052434569-70ad5836ab65?w=1200',
        ],
        church: ChurchInfo(
          id: demoChurchMini.id,
          name: demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: 'demo-user',
          name: 'Roch Demo',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Roch+Demo&background=2563eb&color=fff',
        ),
        likesCount: 96,
        commentsCount: 12,
        viewsCount: 420,
        createdAt: _now.subtract(const Duration(hours: 6)),
        eventDate: _now.add(const Duration(days: 3)),
        location: 'Temple principal, Douala',
        price: 0,
      ),
      ...ContentModel.getMockData().map(
        (item) => ContentModel(
          id: item.id,
          contentType: item.contentType,
          title: item.title,
          description: item.description,
          mediaUrls: item.mediaUrls,
          thumbnailUrl: item.thumbnailUrl,
          church: item.church,
          author: item.author,
          likesCount: item.likesCount,
          commentsCount: item.commentsCount,
          viewsCount: item.viewsCount,
          createdAt: item.createdAt,
          isLiked: item.isLiked,
          isBookmarked: item.isBookmarked,
          comments: item.comments,
          userSubscribed: item.userSubscribed,
          subscriberCount: item.subscriberCount,
          eventDate: item.eventDate,
          location: item.location,
          price: item.price,
        ),
      ),
    ];
  }

  static List<ContentModel> demoStories() {
    return [
      ContentModel(
        id: 'demo-story-1',
        contentType: 'STORY',
        title: 'Preparation du culte',
        description: 'Les equipes se mettent en place.',
        mediaUrls: const [
          'https://images.unsplash.com/photo-1507692049790-de58290a4334?w=900',
        ],
        church: ChurchInfo(
          id: demoChurchMini.id,
          name: demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: 'member-1',
          name: 'Sarah Ndzi',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Sarah+Ndzi&background=db2777&color=fff',
        ),
        createdAt: _now.subtract(const Duration(minutes: 40)),
      ),
      ContentModel(
        id: 'demo-story-2',
        contentType: 'STORY',
        title: 'Chorale en repetition',
        description: 'Derniers reglages avant la celebration.',
        mediaUrls: const [
          'https://images.unsplash.com/photo-1465847899084-d164df4dedc6?w=900',
        ],
        church: ChurchInfo(
          id: demoChurchMini.id,
          name: demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: 'member-1',
          name: 'Sarah Ndzi',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Sarah+Ndzi&background=db2777&color=fff',
        ),
        createdAt: _now.subtract(const Duration(minutes: 15)),
      ),
      ContentModel(
        id: 'demo-story-3',
        contentType: 'STORY',
        title: 'Accueil des nouveaux',
        description: 'Cafe, sourire et integration.',
        mediaUrls: const [
          'https://images.unsplash.com/photo-1511632765486-a01980e01a18?w=900',
        ],
        church: ChurchInfo(
          id: demoChurchMini.id,
          name: demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: 'member-2',
          name: 'Joel Mbarga',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Joel+Mbarga&background=059669&color=fff',
        ),
        createdAt: _now.subtract(const Duration(minutes: 5)),
      ),
    ];
  }

  static List<ContentModel> demoEvents() {
    return demoFeed().where((item) => item.contentType == 'EVENT').toList();
  }

  static List<ChatRoomModel> demoChatRooms() {
    return [
      ChatRoomModel(
        id: 'demo-room-general',
        churchId: demoChurchMini.id,
        churchTitle: demoChurchMini.title,
        roomType: 'CHURCH',
        roomTypeDisplay: 'Communaute',
        name: 'Communaute generale',
        description: 'Annonces et echanges de la famille d’eglise.',
        membersCount: demoMembers().length,
        membersList: demoMembers()
            .map(
              (member) => ChatMember(
                id: member.id,
                name: member.name,
                phoneNumber: member.phoneNumber,
                email: member.email,
                pictureUrl: member.pictureUrl,
              ),
            )
            .toList(),
        createdById: 'member-1',
        createdByName: 'Sarah Ndzi',
        lastMessage: 'Bienvenue dans la demo autonome.',
        createdAt: _now.subtract(const Duration(days: 40)),
        updatedAt: _now.subtract(const Duration(minutes: 10)),
      ),
      ChatRoomModel(
        id: 'demo-room-chorale',
        churchId: demoChurchMini.id,
        churchTitle: demoChurchMini.title,
        roomType: 'CUSTOM',
        roomTypeDisplay: 'Groupe',
        name: 'Equipe Chorale',
        description: 'Organisation des repetitions et chants.',
        onlyAdminsCanSend: false,
        membersCount: 3,
        membersList: demoMembers()
            .map(
              (member) => ChatMember(
                id: member.id,
                name: member.name,
                phoneNumber: member.phoneNumber,
                email: member.email,
                pictureUrl: member.pictureUrl,
              ),
            )
            .toList(),
        createdById: 'demo-user',
        createdByName: 'Roch Demo',
        lastMessage: 'On repete samedi a 16h.',
        createdAt: _now.subtract(const Duration(days: 12)),
        updatedAt: _now.subtract(const Duration(hours: 2)),
      ),
    ];
  }

  static List<ChatMessageModel> demoMessages(String roomId) {
    if (roomId == 'demo-room-chorale') {
      return [
        ChatMessageModel(
          id: 'chorale-1',
          userId: 'demo-user',
          userName: 'Roch Demo',
          message:
              'On repete samedi a 16h. Pensez a revoir le chant d’ouverture.',
          createdAt: _now.subtract(const Duration(hours: 5)),
          isRead: true,
          readCount: 3,
        ),
        ChatMessageModel(
          id: 'chorale-2',
          userId: 'member-1',
          userName: 'Sarah Ndzi',
          message: 'Bien recu, je partage la tonalite cet apres-midi.',
          createdAt: _now.subtract(const Duration(hours: 4, minutes: 35)),
          isRead: true,
          readCount: 3,
        ),
      ];
    }

    return [
      ChatMessageModel(
        id: 'general-1',
        userId: 'member-1',
        userName: 'Sarah Ndzi',
        message: 'Bienvenue dans la demo autonome de Christ Lumen.',
        createdAt: _now.subtract(const Duration(hours: 3)),
        isRead: true,
        readCount: 3,
      ),
      ChatMessageModel(
        id: 'general-2',
        userId: 'demo-user',
        userName: 'Roch Demo',
        message:
            'Vous pouvez tester les conversations, reponses et suppression locale.',
        createdAt: _now.subtract(const Duration(hours: 2, minutes: 45)),
        isRead: true,
        readCount: 3,
      ),
    ];
  }

  static List<NotificationModel> demoNotifications() {
    return [
      NotificationModel(
        id: 'notif-1',
        title: 'Nouveau message',
        message: 'Sarah Ndzi a envoye un message dans Communaute generale.',
        type: 'INFO',
        channel: 'IN_APP',
        isRead: false,
        sent: true,
        createdAt: _now.subtract(const Duration(minutes: 12)),
        meta: {
          'room_id': 'demo-room-general',
          'room_name': 'Communaute generale',
          'room_action': 'NEW_MESSAGE',
          'church_id': demoChurchMini.id,
        },
      ),
      NotificationModel(
        id: 'notif-2',
        title: 'Contenu partage en story',
        message: 'Votre publication a ete repartagee en story.',
        type: 'INFO',
        channel: 'IN_APP',
        isRead: false,
        sent: true,
        createdAt: _now.subtract(const Duration(hours: 1)),
        meta: {
          'content_id': 'demo-post-1',
          'content_type': 'POST',
          'interaction_type': 'STORY_SHARE',
          'content_title': 'Bienvenue dans la demo Christ Lumen',
          'church_id': demoChurchMini.id,
        },
      ),
      NotificationModel(
        id: 'notif-3',
        title: 'Don enregistre',
        message: 'Votre don demo a bien ete pris en compte.',
        type: 'SUCCESS',
        channel: 'IN_APP',
        isRead: true,
        sent: true,
        createdAt: _now.subtract(const Duration(hours: 4)),
        meta: {
          'donation_id': 'donation-1',
          'church_id': demoChurchMini.id,
        },
      ),
      NotificationModel(
        id: 'notif-4',
        title: 'Temoignage approuve',
        message: 'Votre temoignage est maintenant visible par la communaute.',
        type: 'INFO',
        channel: 'IN_APP',
        isRead: true,
        sent: true,
        createdAt: _now.subtract(const Duration(days: 1)),
        meta: {
          'testimony_id': 'testimony-1',
          'testimony_title': 'Dieu a ouvert une porte',
          'interaction_type': 'TESTIMONY_APPROVED',
          'target_type': 'TESTIMONY',
          'church_id': demoChurchMini.id,
        },
      ),
    ];
  }

  static List<DonationCategoryModel> demoDonationCategories() {
    return [
      DonationCategoryModel(
        id: 'don-cat-1',
        name: 'Offrande',
        description: 'Soutien general a l’oeuvre.',
      ),
      DonationCategoryModel(
        id: 'don-cat-2',
        name: 'Projet temple',
        description: 'Construction et amenagement.',
      ),
      DonationCategoryModel(
        id: 'don-cat-3',
        name: 'Aide sociale',
        description: 'Soutien aux familles et actions sociales.',
      ),
    ];
  }

  static List<DonationModel> demoDonations() {
    return [
      DonationModel(
        id: 'donation-1',
        user: DonationUser(
          id: 'demo-user',
          phoneNumber: '+237699000111',
          name: 'Roch Demo',
        ),
        church: DonationChurch(
          id: demoChurchMini.id,
          title: demoChurchMini.title,
          code: demoChurchMini.code,
        ),
        category: DonationCategoryInfo(id: 'don-cat-1', name: 'Offrande'),
        amount: 25000,
        message: 'Merci Seigneur.',
        withdrawed: true,
        createdAt: _now.subtract(const Duration(days: 2)),
      ),
      DonationModel(
        id: 'donation-2',
        user: DonationUser(
          id: 'demo-user',
          phoneNumber: '+237699000111',
          name: 'Roch Demo',
        ),
        church: DonationChurch(
          id: demoChurchMini.id,
          title: demoChurchMini.title,
          code: demoChurchMini.code,
        ),
        category: DonationCategoryInfo(id: 'don-cat-2', name: 'Projet temple'),
        amount: 50000,
        gateway: 'MOMO',
        createdAt: _now.subtract(const Duration(days: 12)),
      ),
    ];
  }

  static Map<String, dynamic> demoDonationStats() {
    final total =
        demoDonations().fold<double>(0, (sum, item) => sum + item.amount);
    return {
      'total_amount': total,
      'total_count': demoDonations().length,
      'completed_count':
          demoDonations().where((item) => item.withdrawed).length,
    };
  }

  static List<TestimonyModel> demoChurchTestimonies() {
    return [
      TestimonyModel(
        id: 'testimony-1',
        churchId: demoChurchMini.id,
        churchTitle: demoChurchMini.title,
        userId: 'demo-user',
        userName: 'Roch Demo',
        userPicture:
            'https://ui-avatars.com/api/?name=Roch+Demo&background=2563eb&color=fff',
        type: 'TEXT',
        title: 'Dieu a ouvert une porte',
        textContent:
            'Apres plusieurs mois d’attente, Dieu a pourvu un emploi au bon moment.',
        status: 'APPROVED',
        isPublic: true,
        viewsCount: 98,
        likesCount: 17,
        createdAt: _now.subtract(const Duration(days: 4)),
        approvedAt: _now.subtract(const Duration(days: 3)),
      ),
      TestimonyModel(
        id: 'testimony-2',
        churchId: demoChurchMini.id,
        churchTitle: demoChurchMini.title,
        userId: 'member-2',
        userName: 'Joel Mbarga',
        userPicture:
            'https://ui-avatars.com/api/?name=Joel+Mbarga&background=059669&color=fff',
        type: 'AUDIO',
        title: 'Temoignage audio',
        audioUrl:
            'https://archive.org/download/esemiraclefranciswww.amenradio.net/Ese%20-%20Miracle%20Francis%20%5Bwww.AmenRadio.net%5D.mp3',
        duration: 72,
        status: 'APPROVED',
        isPublic: true,
        viewsCount: 41,
        likesCount: 9,
        createdAt: _now.subtract(const Duration(days: 1)),
        approvedAt: _now.subtract(const Duration(hours: 20)),
      ),
    ];
  }

  static List<TestimonyModel> demoMyTestimonies() {
    return [
      ...demoChurchTestimonies().where((item) => item.userId == 'demo-user'),
      TestimonyModel(
        id: 'testimony-3',
        churchId: demoChurchMini.id,
        churchTitle: demoChurchMini.title,
        userId: 'demo-user',
        userName: 'Roch Demo',
        userPicture:
            'https://ui-avatars.com/api/?name=Roch+Demo&background=2563eb&color=fff',
        type: 'TEXT',
        title: 'Sujet en attente',
        textContent: 'Ceci reste visible uniquement dans la demo locale.',
        status: 'PENDING',
        isPublic: false,
        createdAt: _now.subtract(const Duration(hours: 10)),
      ),
    ];
  }

  static List<CommissionModel> demoCommissions() {
    return [
      CommissionModel(
        id: 'commission-1',
        name: 'Chorale',
        description: 'Equipe de louange et de chant.',
      ),
      CommissionModel(
        id: 'commission-2',
        name: 'Accueil',
        description: 'Reception et integration des visiteurs.',
      ),
      CommissionModel(
        id: 'commission-3',
        name: 'Intercession',
        description: 'Temps de priere et soutien spirituel.',
      ),
    ];
  }

  static List<ChurchCommissionModel> demoChurchMemberships() {
    return [
      ChurchCommissionModel(
        id: 'church-commission-1',
        churchId: demoChurchMini.id,
        commission: CommissionInfo(id: 'commission-1', name: 'Chorale'),
        user: CommissionMemberInfo(
          id: 'demo-user',
          name: 'Roch Demo',
          phoneNumber: '+237699000111',
          pictureUrl:
              'https://ui-avatars.com/api/?name=Roch+Demo&background=2563eb&color=fff',
        ),
        role: 'LEADER',
      ),
      ChurchCommissionModel(
        id: 'church-commission-2',
        churchId: demoChurchMini.id,
        commission: CommissionInfo(id: 'commission-2', name: 'Accueil'),
        user: CommissionMemberInfo(
          id: 'member-2',
          name: 'Joel Mbarga',
          phoneNumber: '+237655000333',
          pictureUrl:
              'https://ui-avatars.com/api/?name=Joel+Mbarga&background=059669&color=fff',
        ),
        role: 'MEMBER',
      ),
    ];
  }
}
