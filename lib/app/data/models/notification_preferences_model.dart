class NotificationPreferencesModel {
  final bool general;
  final bool content;
  final bool social;
  final bool chat;
  final bool donation;

  const NotificationPreferencesModel({
    this.general = true,
    this.content = true,
    this.social = true,
    this.chat = true,
    this.donation = true,
  });

  factory NotificationPreferencesModel.fromJson(Map<String, dynamic>? json) {
    return NotificationPreferencesModel(
      general: json?['general'] != false,
      content: json?['content'] != false,
      social: json?['social'] != false,
      chat: json?['chat'] != false,
      donation: json?['donation'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'general': general,
      'content': content,
      'social': social,
      'chat': chat,
      'donation': donation,
    };
  }

  NotificationPreferencesModel copyWith({
    bool? general,
    bool? content,
    bool? social,
    bool? chat,
    bool? donation,
  }) {
    return NotificationPreferencesModel(
      general: general ?? this.general,
      content: content ?? this.content,
      social: social ?? this.social,
      chat: chat ?? this.chat,
      donation: donation ?? this.donation,
    );
  }

  NotificationPreferencesModel setValue(String key, bool value) {
    switch (key) {
      case 'general':
        return copyWith(general: value);
      case 'content':
        return copyWith(content: value);
      case 'social':
        return copyWith(social: value);
      case 'chat':
        return copyWith(chat: value);
      case 'donation':
        return copyWith(donation: value);
      default:
        return this;
    }
  }
}
