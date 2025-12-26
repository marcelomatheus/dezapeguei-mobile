import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/database/hive_service.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/categories/data/repositories/category_repository.dart';
import 'features/categories/presentation/providers/category_provider.dart';
import 'features/offers/data/repositories/offer_repository.dart';
import 'features/offers/presentation/providers/offers_provider.dart';
import 'features/chats/data/repositories/chat_repository.dart';
import 'features/chats/data/websocket/chat_socket_client.dart';
import 'features/chats/presentation/providers/chat_list_provider.dart';
import 'features/wishlists/data/repositories/wishlists_repository.dart';
import 'features/wishlists/presentation/providers/wishlists_provider.dart';
import 'features/users/data/repositories/users_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();

  await dotenv.load(fileName: '.env');

  runApp(const DezapegueiApp());
}

class DezapegueiApp extends StatelessWidget {
  const DezapegueiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dioClient = DioClient();

    final authRepository = AuthRepository(dioClient);
    final offerRepository = OfferRepository(dioClient);
    final categoryRepository = CategoryRepository(dioClient);
    final chatRepository = ChatRepository(dioClient);
    final wishlistsRepository = WishlistsRepository(dioClient);
    final usersRepository = UsersRepository(dioClient);

    final chatSocketClient = ChatSocketClient();

    return MultiProvider(
      providers: [
        Provider<DioClient>.value(value: dioClient),
        Provider<ChatSocketClient>.value(value: chatSocketClient),
        Provider<UsersRepository>.value(value: usersRepository),
        Provider<CategoryRepository>.value(value: categoryRepository),
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),

        ChangeNotifierProvider(
          create: (_) => OffersProvider(offerRepository, categoryRepository),
        ),

        ChangeNotifierProvider(
          create: (_) => CategoryProvider(categoryRepository),
        ),

        ChangeNotifierProvider(
          create: (_) => ChatListProvider(chatRepository, chatSocketClient),
        ),

        ChangeNotifierProvider(
          create: (_) => WishlistsProvider(wishlistsRepository),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final router = AppRouter.createRouter(authProvider);
          return MaterialApp.router(
            title: 'Dezapeguei',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
