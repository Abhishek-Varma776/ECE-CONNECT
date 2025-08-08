import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier() : super(Settings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = Settings(
      jobAlerts: prefs.getBool('job_alerts') ?? true,
      chatMessages: prefs.getBool('chat_messages') ?? true,
      achievementUpdates: prefs.getBool('achievement_updates') ?? true,
      profileVisibility: prefs.getBool('profile_visibility') ?? true,
      showOnlineStatus: prefs.getBool('show_online_status') ?? true,
      theme: prefs.getString('theme') ?? 'system',
      textSize: prefs.getString('text_size') ?? 'medium',
    );
  }

  Future<void> updateJobAlerts(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('job_alerts', value);
    state = state.copyWith(jobAlerts: value);
  }

  Future<void> updateChatMessages(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('chat_messages', value);
    state = state.copyWith(chatMessages: value);
  }

  Future<void> updateAchievementUpdates(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('achievement_updates', value);
    state = state.copyWith(achievementUpdates: value);
  }

  Future<void> updateProfileVisibility(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('profile_visibility', value);
    state = state.copyWith(profileVisibility: value);
  }

  Future<void> updateShowOnlineStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_online_status', value);
    state = state.copyWith(showOnlineStatus: value);
  }

  Future<void> updateTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    state = state.copyWith(theme: theme);
  }

  Future<void> updateTextSize(String textSize) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('text_size', textSize);
    state = state.copyWith(textSize: textSize);
  }
}

class Settings {
  final bool jobAlerts;
  final bool chatMessages;
  final bool achievementUpdates;
  final bool profileVisibility;
  final bool showOnlineStatus;
  final String theme;
  final String textSize;

  Settings({
    this.jobAlerts = true,
    this.chatMessages = true,
    this.achievementUpdates = true,
    this.profileVisibility = true,
    this.showOnlineStatus = true,
    this.theme = 'system',
    this.textSize = 'medium',
  });

  Settings copyWith({
    bool? jobAlerts,
    bool? chatMessages,
    bool? achievementUpdates,
    bool? profileVisibility,
    bool? showOnlineStatus,
    String? theme,
    String? textSize,
  }) {
    return Settings(
      jobAlerts: jobAlerts ?? this.jobAlerts,
      chatMessages: chatMessages ?? this.chatMessages,
      achievementUpdates: achievementUpdates ?? this.achievementUpdates,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      showOnlineStatus: showOnlineStatus ?? this.showOnlineStatus,
      theme: theme ?? this.theme,
      textSize: textSize ?? this.textSize,
    );
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>((ref) {
  return SettingsNotifier();
}); 