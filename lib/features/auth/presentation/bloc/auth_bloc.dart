import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginWithPin>(_onLoginWithPin);
    on<AuthLoginWithBiometric>(_onLoginWithBiometric);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthVerifyOtp>(_onVerifyOtp);
    on<AuthResendOtp>(_onResendOtp);
    on<AuthSetPin>(_onSetPin);
    on<AuthLogout>(_onLogout);
    on<AuthForgotPin>(_onForgotPin);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1500));
    // Simulate not logged in for demo
    emit(const AuthUnauthenticated());
  }

  Future<void> _onLoginWithPin(
    AuthLoginWithPin event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1200));

    if (event.pin.length == 6) {
      emit(AuthAuthenticated(user: _mockUser()));
    } else {
      emit(const AuthError(message: 'Invalid credentials. Please try again.'));
    }
  }

  Future<void> _onLoginWithBiometric(
    AuthLoginWithBiometric event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));
    emit(AuthAuthenticated(user: _mockUser()));
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    emit(AuthOtpSent(phoneNumber: event.phoneNumber));
  }

  Future<void> _onVerifyOtp(
    AuthVerifyOtp event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    if (event.otp.length == 6) {
      emit(const AuthPinSetupRequired());
    } else {
      emit(const AuthError(message: 'Invalid OTP. Please try again.'));
    }
  }

  Future<void> _onResendOtp(
    AuthResendOtp event,
    Emitter<AuthState> emit,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    emit(AuthOtpSent(phoneNumber: event.phoneNumber));
  }

  Future<void> _onSetPin(AuthSetPin event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    if (event.pin == event.confirmPin) {
      emit(const AuthPinSet());
    } else {
      emit(const AuthError(message: 'PINs do not match. Please try again.'));
    }
  }

  Future<void> _onLogout(AuthLogout event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    emit(const AuthUnauthenticated());
  }

  Future<void> _onForgotPin(
    AuthForgotPin event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    emit(const AuthPasswordResetSent());
  }

  UserEntity _mockUser() {
    return UserEntity(
      id: 'user_001',
      firstName: 'Alex',
      lastName: 'Johnson',
      email: 'alex.johnson@email.com',
      phoneNumber: '+1 (555) 123-4567',
      kycStatus: 'verified',
      isBiometricEnabled: true,
      defaultCurrency: 'USD',
      walletBalance: 2450.75,
      createdAt: DateTime(2024, 1, 15),
      isPhoneVerified: true,
      isEmailVerified: true,
    );
  }
}
