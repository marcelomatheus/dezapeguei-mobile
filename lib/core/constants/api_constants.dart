import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl => dotenv.env['API_URL'] ?? 'http://10.0.2.2:8080';
  static String get wsUrl => dotenv.env['WS_URL'] ?? 'http://10.0.2.2:8080';

  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh-token';
  static const String authLogout = '/auth/logout';
  static const String authProfile = '/auth/profile';

  static const String users = '/users';
  static String userById(String id) => '/users/$id';

  static const String offers = '/offers';
  static String offerById(String id) => '/offers/$id';
  static const String offersUploadImages = '/offers/upload-images';

  static const String categories = '/categories';
  static String categoryById(String id) => '/categories/$id';

  static const String chats = '/chats';
  static String chatById(String id) => '/chats/$id';

  static const String messages = '/messages';
  static String messageById(String id) => '/messages/$id';

  static const String sales = '/sales';
  static String saleById(String id) => '/sales/$id';

  static const String wishlists = '/wishlists';
  static String wishlistById(String id) => '/wishlists/$id';
  static const String wishlistItems = '/wishlists/items';

  static const String notifications = '/notifications';
  static String notificationById(String id) => '/notifications/$id';
  static String markNotificationAsRead(String id) => '/notifications/$id/read';
}
