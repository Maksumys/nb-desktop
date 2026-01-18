import 'package:flutter_bloc/flutter_bloc.dart';

abstract class AuthEvent {}

class AppInitial extends AuthEvent {}

class AppStarted extends AuthEvent {}

class ServerUrlChanged extends AuthEvent {
    final String url;
    ServerUrlChanged(this.url);
}

class LoginRequested extends AuthEvent {
    final String login;
    final String password;

    LoginRequested(this.login, this.password);
}

class LogoutRequested extends AuthEvent {}







abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
    final String accessToken;
    final String updateToken;

    AuthAuthenticated(this.accessToken, this.updateToken);
}

class AuthUnauthenticated extends AuthState {
final String? errorMessage;

AuthUnauthenticated([this.errorMessage]);
}

class AuthServerNotConfigured extends AuthState {}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
    AuthBloc() : super(AuthInitial()) {
      on<AppStarted>(_onAppStarted);
    }

    Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
      emit(AuthServerNotConfigured()); 
    }
}