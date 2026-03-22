/// Centralized API Endpoints - Maps to Django backend routes
class ApiEndpoints {
  ApiEndpoints._();

  // ==================== Authentication ====================
  static const String sendOtp = '/api/auth/send-otp/';
  static const String verifyOtp = '/api/auth/verify-otp/';

  // ==================== User ====================
  static const String currentUser = '/api/user/me/';
  static String userDetail(String userId) => '/api/user/$userId/';
  static const String updateSelf = '/api/user/me/update/';
  static const String deleteSelf = '/api/user/me/delete/';

  // ==================== Church ====================
  static const String createChurch = '/api/church/create/';
  static const String myChurches = '/api/church/my/';
  static String churchDetail(String churchId) => '/api/church/$churchId/';
  static String joinChurch(int churchCode) => '/api/church/$churchCode/join/';
  static String leaveChurch(String churchId) => '/api/church/$churchId/leave/';
  static String churchMembers(String churchId) =>
      '/api/church/$churchId/members/';
  static String updateChurchByOwner(String churchId) =>
      '/api/owner/church/$churchId/update/';
  static String createSubChurch(String churchId) =>
      '/api/subchurch/create/$churchId/';
  static String subChurches(String churchId) =>
      '/api/church/$churchId/sub_churches/';
  static String verifyChurch(String churchId) =>
      '/api/church/verify/$churchId/';
  static String addChurchAdmin(String churchId) =>
      '/api/church/$churchId/admins/add/';

  // ==================== Content ====================
  static const String listContents = '/api/contents/';
  static String contentDetail(String contentId) => '/api/contents/$contentId/';
  static String createContent(String churchId) =>
      '/api/contents/$churchId/add/';
  static String updateContent(String contentId) =>
      '/api/contents/$contentId/update/';
  static String deleteContent(String contentId) =>
      '/api/contents/$contentId/delete/';
  static String toggleLikeContent(String contentId) =>
      '/api/contents/$contentId/toggle_like/';
  static String reportContent(String contentId) =>
      '/api/contents/$contentId/report/';
  static String viewContent(String contentId) =>
      '/api/contents/$contentId/view/';
  static String listComments(String contentId) =>
      '/api/contents/$contentId/comments/';
  static String addComment(String contentId) =>
      '/api/contents/$contentId/comments/add/';
  static String deleteComment(String commentId) =>
      '/api/comments/$commentId/delete/';

  // Content Feed & Discovery
  static String churchFeed(String churchId) => '/api/church/$churchId/feed/';
  static String publicFeed(String churchId) =>
      '/api/church/$churchId/public-feed/';
  static String trending(String churchId) => '/api/trending/$churchId/';
  static String recommended(String churchId) => '/api/recommend/$churchId/';
  static String comingSoon(String churchId) =>
      '/api/church/$churchId/coming-soon/';

  // Content Subscriptions (Coming Soon)
  static String subscribeToContent(String contentId) =>
      '/api/contents/$contentId/coming-soon/subscribe/';
  static String unsubscribeFromContent(String contentId) =>
      '/api/contents/$contentId/coming-soon/unsubscribe/';
  static String contentSubscribers(String contentId) =>
      '/api/contents/$contentId/coming-soon/subscribers/';
  static const String mySubscriptions =
      '/api/user/me/coming-soon-subscriptions/';

  // ==================== Notifications ====================
  static const String notifications = '/api/notifications/';
  static const String markAllNotificationsRead = '/api/notifications/read-all/';
  static const String notificationPreferences =
      '/api/notifications/preferences/';
  static String markNotificationRead(String notificationId) =>
      '/api/notifications/$notificationId/read/';

  // ==================== Categories & Tags ====================
  static const String listCategories = '/api/categories/';
  static const String createCategory = '/api/categories/create/';
  static String categoryDetail(String categoryId) =>
      '/api/categories/$categoryId/';
  static const String listTags = '/api/tags/';
  static const String createTag = '/api/tags/create/';

  // ==================== Playlists ====================
  static const String createPlaylist = '/api/playlists/create/';
  static const String listPlaylists = '/api/playlist/';
  static String playlistDetail(String playlistId) =>
      '/api/playlists/$playlistId/';
  static String addToPlaylist(String playlistId) =>
      '/api/playlists/$playlistId/add/';

  // ==================== Ticket Types ====================
  static String listTicketTypes(String contentId) =>
      '/api/contents/$contentId/ticket-types/';
  static String createTicketType(String contentId) =>
      '/api/contents/$contentId/ticket-types/create/';

  // ==================== Donations ====================
  static String makeDonation(String churchId) =>
      '/api/church/$churchId/donate/';
  static const String myDonations = '/api/my-donations/';
  static String churchDonations(String churchId) =>
      '/api/church/$churchId/donations/';
  static String donationStats(String churchId) =>
      '/api/church/$churchId/donation-stats/';
  static const String donationCategories = '/api/donation-categories/list/';
  static const String createDonationCategory =
      '/api/donation-categories/create/';

  // ==================== Book Orders ====================
  static String createBookOrder(String bookId) => '/api/books/$bookId/order/';
  static const String myBookOrders = '/api/books/orders/';
  static String bookOrderDetail(String orderId) =>
      '/api/books/orders/$orderId/';

  // ==================== Chat ====================
  static String chatRooms(String churchId) =>
      '/api/chat/church/$churchId/rooms/';
  static String roomDetail(String roomId) => '/api/chat/room/$roomId/';
  static String roomMessages(String roomId) =>
      '/api/chat/room/$roomId/messages/';
  static String markRoomMessagesRead(String roomId) =>
      '/api/chat/room/$roomId/messages/read/';
  static String messageDetail(String roomId, String messageId) =>
      '/api/chat/room/$roomId/messages/$messageId/';
  static String addMemberToRoom(String roomId) =>
      '/api/chat/room/$roomId/members/add/';
  static String removeMemberFromRoom(String roomId) =>
      '/api/chat/room/$roomId/members/remove/';

  // ==================== Testimonies ====================
  static String churchTestimonies(String churchId) =>
      '/api/church/$churchId/testimonies/';
  static String createTestimony(String churchId) =>
      '/api/church/$churchId/testimonies/create/';
  static String pendingTestimonies(String churchId) =>
      '/api/church/$churchId/testimonies/pending/';
  static String testimonyDetail(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/';
  static String updateTestimony(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/update/';
  static String deleteTestimony(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/delete/';
  static String approveTestimony(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/approve/';
  static String rejectTestimony(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/reject/';
  static String incrementTestimonyView(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/view/';
  static String toggleLikeTestimony(String churchId, String testimonyId) =>
      '/api/church/$churchId/testimonies/$testimonyId/toggle-like/';
  static const String myTestimonies = '/api/user/me/testimonies/';

  // ==================== Programmes ====================
  static String churchProgrammes(String churchId) =>
      '/api/church/$churchId/programmes/';
  static String createProgramme(String churchId) =>
      '/api/church/$churchId/programmes/create/';
  static String programmeDetail(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/';
  static String joinProgramme(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/join/';
  static String leaveProgramme(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/leave/';
  static String programmeContent(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/content/';
  static String programmeMembers(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/members/';

  // Programme Chat
  static String programmeChatCreate(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/chat/create/';
  static String programmeChat(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/chat/';
  static String programmeChatMessages(String churchId, String programmeId) =>
      '/api/church/$churchId/programmes/$programmeId/chat/messages/';

  // ==================== Commissions ====================
  static const String listCommissions = '/api/commissions/';
  static const String createCommission = '/api/commissions/create/';
  static String churchCommissions(String churchId) =>
      '/api/church/$churchId/commissions/';
  static String churchCommissionsSummary(String churchId) =>
      '/api/church/$churchId/commissions/summary/';
  static String churchCommissionsWithMembers(String churchId) =>
      '/api/church/$churchId/commissions-with-members/';
  static String commissionMembers(String churchId, String commissionId) =>
      '/api/church/$churchId/commissions/$commissionId/members/';
  static String addMemberToCommission(String churchId, String commissionId) =>
      '/api/church/$churchId/commissions/$commissionId/members/add/';
  static String joinCommission(String churchId, String commissionId) =>
      '/api/church/$churchId/commissions/$commissionId/join/';
  static String leaveCommission(String churchId, String commissionId) =>
      '/api/church/$churchId/commissions/$commissionId/leave/';

  // ==================== Collaborations ====================
  static String churchCollaborations(String churchId) =>
      '/api/church/$churchId/collaborations/';
  static String createCollaboration(String churchId) =>
      '/api/church/$churchId/collaborations/create/';

  // ==================== Subscriptions ====================
  static String churchSubscription(String churchId) =>
      '/api/subscription/$churchId/';
  static String updateSubscription(String churchId) =>
      '/api/subscription/$churchId/update/';
  static String subscriptionStatus(String churchId) =>
      '/api/subscription/$churchId/status/';
  static String changeSubscriptionPlan(String churchId) =>
      '/api/subscription/$churchId/change-plan/';
  static const String subscriptionPlans = '/api/subscription-plans/';
  static String subscriptionPlanDetail(String planId) =>
      '/api/subscription-plans/$planId/';

  // ==================== Receipts ====================
  static const String allReceipts = '/api/receipts/all/';
  static String createReceipt(String churchId) =>
      '/api/receipts/create/$churchId/';

  // ==================== Stats ====================
  static const String contentStatsGlobal = '/api/stats/contents/';
  static String contentStatsChurch(String churchId) =>
      '/api/stats/contents/church/$churchId/';

  // ==================== Super Admin ====================
  static const String sadminUsers = '/api/sadmin/users/';
  static const String sadminOwners = '/api/sadmin/owners/';
  static const String sadminChurches = '/api/sadmin/churches/';
  static const String sadminChurchesMetrics = '/api/sadmin/churches/metrics/';
}
