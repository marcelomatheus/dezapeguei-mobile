import 'package:hive_flutter/hive_flutter.dart';
import '../constants/storage_constants.dart';

class HiveService {
  static late Box authBox;
  static late Box cacheBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    authBox = await Hive.openBox(StorageConstants.authBox);
    cacheBox = await Hive.openBox(StorageConstants.cacheBox);
  }

  static Future<void> saveAccessToken(String token) async {
    await authBox.put(StorageConstants.accessTokenKey, token);
  }

  static String? getAccessToken() {
    return authBox.get(StorageConstants.accessTokenKey);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    await authBox.put(StorageConstants.userKey, user);
  }

  static Map<String, dynamic>? getUser() {
    return authBox.get(StorageConstants.userKey);
  }

  static Future<void> clearAuth() async {
    await authBox.delete(StorageConstants.accessTokenKey);
    await authBox.delete(StorageConstants.userKey);
    await authBox.delete(StorageConstants.refreshTokenCache);
  }

  static Future<void> saveRefreshTokenCache(String token) async {
    await authBox.put(StorageConstants.refreshTokenCache, token);
  }

  static String? getRefreshTokenCache() {
    return authBox.get(StorageConstants.refreshTokenCache);
  }

  static Future<void> cacheOffers(List<Map<String, dynamic>> offers) async {
    await cacheBox.put(StorageConstants.offersCache, offers);
  }

  static List<Map<String, dynamic>>? getCachedOffers() {
    final cached = cacheBox.get(StorageConstants.offersCache);
    if (cached != null && cached is List) {
      return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return null;
  }

  static Future<void> cacheCategories(
    List<Map<String, dynamic>> categories,
  ) async {
    await cacheBox.put(StorageConstants.categoriesCache, categories);
  }

  static List<Map<String, dynamic>>? getCachedCategories() {
    final cached = cacheBox.get(StorageConstants.categoriesCache);
    if (cached != null && cached is List) {
      return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return null;
  }

  static Future<void> cacheChats(List chats) async {
    final serialized = chats.map((chat) {
      if (chat is Map<String, dynamic>) {
        return chat;
      } else {
        return (chat as dynamic).toJson();
      }
    }).toList();
    await cacheBox.put(StorageConstants.chatsCache, serialized);
  }

  static Future<List<Map<String, dynamic>>?> getCachedChats() async {
    final cached = cacheBox.get(StorageConstants.chatsCache);
    if (cached != null && cached is List) {
      return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return null;
  }

  static Future<void> clearCache() async {
    await cacheBox.clear();
  }

  static Future<void> saveLastMessageCreatedAt(DateTime dateTime) async {
    await cacheBox.put(
      StorageConstants.lastMessageCreatedAt,
      dateTime.toIso8601String(),
    );
  }

  static DateTime? getLastMessageCreatedAt() {
    final value = cacheBox.get(StorageConstants.lastMessageCreatedAt);
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      return parsed;
    }
    return null;
  }

  static Future<void> cacheMessages(
    String chatId,
    List<dynamic> messages,
  ) async {
    final serialized = messages.map((message) {
      if (message is Map<String, dynamic>) {
        return message;
      }
      return (message as dynamic).toJson();
    }).toList();

    await cacheBox.put(
      '${StorageConstants.messagesCachePrefix}_$chatId',
      serialized,
    );
  }

  static List<Map<String, dynamic>>? getCachedMessages(String chatId) {
    final cached = cacheBox.get(
      '${StorageConstants.messagesCachePrefix}_$chatId',
    );
    if (cached != null && cached is List) {
      return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return null;
  }

  static Future<void> clearAll() async {
    await authBox.clear();
    await cacheBox.clear();
  }
}
