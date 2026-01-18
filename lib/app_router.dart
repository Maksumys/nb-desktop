
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/bloc/auth_bloc.dart';
import 'package:flutter_application_1/pages/server_page.dart';
import 'package:flutter_application_1/pages/splash_page.dart';
import 'package:go_router/go_router.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  final AuthBloc authBloc;

  AppRouter(this.authBloc);

  late final GoRouter router = GoRouter(
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      print('Redirect called with state: ${this.authBloc.state}');
      
      if ((authBloc.state is AuthInitial) && (state.matchedLocation != '/splash')) {
        return '/splash';
      }
      if ((authBloc.state is AuthInitial) && (state.matchedLocation == '/splash')) {
        return null;
      }

      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToServerConfig = state.matchedLocation == '/server-config';

      if (authBloc.state is AuthServerNotConfigured) {
        return isGoingToServerConfig ? null : '/server-config';
      }

      if (authBloc.state is! AuthAuthenticated) {
        return isGoingToLogin ? null : '/login';
      }

      if (isGoingToLogin || isGoingToServerConfig) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: "/splash",
        builder: (context, state) => SplashPage(),
      ),

      GoRoute(
        path: '/server-config',
        builder: (context, state) => ServerConfigScreen(),
      ),
      
      // Login
      // GoRoute(
      //   path: '/login',
      //   builder: (context, state) => LoginScreen(),
      // ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
}