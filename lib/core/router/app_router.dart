import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/offers/presentation/screens/offers_list_screen.dart';
import '../../features/offers/presentation/screens/offer_detail_screen.dart';
import '../../features/offers/presentation/screens/create_offer_screen.dart';
import '../../features/offers/presentation/screens/edit_offer_screen.dart';
import '../../features/offers/presentation/screens/my_offers_screen.dart';
import '../../features/chats/presentation/screens/chats_list_screen.dart';
import '../../features/chats/presentation/screens/chat_room_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/wishlists/presentation/screens/wishlist_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/users/presentation/screens/seller_profile_screen.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: auth,
      redirect: (context, state) {
        final isLogging =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';

        if (auth.state == AuthState.initial ||
            auth.state == AuthState.loading) {
          return null;
        }

        final isAuthed = auth.isAuthenticated;

        final isProtected =
            state.matchedLocation.startsWith('/home') ||
            state.matchedLocation.startsWith('/offers') ||
            state.matchedLocation.startsWith('/chats') ||
            state.matchedLocation.startsWith('/profile') ||
            state.matchedLocation.startsWith('/wishlists');

        if (!isAuthed && isProtected && !isLogging) {
          return '/login';
        }

        if (isAuthed && isLogging) {
          return '/home';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),

        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const OffersListScreen(),
        ),

        GoRoute(
          path: '/offers',
          name: 'offers',
          builder: (context, state) => const OffersListScreen(),
        ),
        GoRoute(
          path: '/offers/create',
          name: 'create-offer',
          builder: (context, state) => const CreateOfferScreen(),
        ),
        GoRoute(
          path: '/offers/my',
          name: 'my-offers',
          builder: (context, state) => const MyOffersScreen(),
        ),
        GoRoute(
          path: '/offers/:id',
          name: 'offer-detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return OfferDetailScreen(offerId: id);
          },
        ),
        GoRoute(
          path: '/offers/:id/edit',
          name: 'offer-edit',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return EditOfferScreen(offerId: id);
          },
        ),

        GoRoute(
          path: '/chats',
          name: 'chats',
          builder: (context, state) => const ChatsListScreen(),
        ),
        GoRoute(
          path: '/chats/:id',
          name: 'chat-room',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ChatRoomScreen(chatId: id);
          },
        ),

        GoRoute(
          path: '/users/:id',
          name: 'seller-profile',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return SellerProfileScreen(userId: id);
          },
        ),

        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/profile/edit',
          name: 'profile-edit',
          builder: (context, state) => const EditProfileScreen(),
        ),

        GoRoute(
          path: '/wishlists',
          name: 'wishlists',
          builder: (context, state) => const WishlistScreen(),
        ),
      ],
      errorBuilder: (context, state) =>
          Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),
    );
  }
}
