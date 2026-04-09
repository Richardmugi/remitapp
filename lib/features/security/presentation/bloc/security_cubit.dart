import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// States
abstract class SecurityState extends Equatable {
  const SecurityState();
  @override
  List<Object?> get props => [];
}

class SecurityInitial extends SecurityState {
  const SecurityInitial();
}

class SecurityLoading extends SecurityState {
  const SecurityLoading();
}

class SecurityLoaded extends SecurityState {
  final bool isBiometricEnabled;
  final bool isBiometricAvailable;
  final List<LoginHistoryEntry> loginHistory;

  const SecurityLoaded({
    required this.isBiometricEnabled,
    required this.isBiometricAvailable,
    required this.loginHistory,
  });

  SecurityLoaded copyWith({
    bool? isBiometricEnabled,
    bool? isBiometricAvailable,
    List<LoginHistoryEntry>? loginHistory,
  }) {
    return SecurityLoaded(
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      loginHistory: loginHistory ?? this.loginHistory,
    );
  }

  @override
  List<Object?> get props => [
    isBiometricEnabled,
    isBiometricAvailable,
    loginHistory,
  ];
}

class SecurityPinChanging extends SecurityState {
  const SecurityPinChanging();
}

class SecurityPinChanged extends SecurityState {
  const SecurityPinChanged();
}

class SecurityError extends SecurityState {
  final String message;
  const SecurityError({required this.message});
  @override
  List<Object?> get props => [message];
}

// Model
class LoginHistoryEntry extends Equatable {
  final String device;
  final String location;
  final DateTime timestamp;
  final bool isCurrentDevice;

  const LoginHistoryEntry({
    required this.device,
    required this.location,
    required this.timestamp,
    required this.isCurrentDevice,
  });

  @override
  List<Object?> get props => [device, location, timestamp, isCurrentDevice];
}

// Cubit
class SecurityCubit extends Cubit<SecurityState> {
  SecurityCubit() : super(const SecurityInitial());

  Future<void> load() async {
    emit(const SecurityLoading());
    await Future.delayed(const Duration(milliseconds: 600));

    final history = [
      LoginHistoryEntry(
        device: 'iPhone 15 Pro',
        location: 'Lagos, Nigeria',
        timestamp: DateTime.now(),
        isCurrentDevice: true,
      ),
      LoginHistoryEntry(
        device: 'Chrome on Windows',
        location: 'Abuja, Nigeria',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        isCurrentDevice: false,
      ),
      LoginHistoryEntry(
        device: 'Samsung Galaxy S24',
        location: 'London, UK',
        timestamp: DateTime.now().subtract(const Duration(days: 7)),
        isCurrentDevice: false,
      ),
    ];

    emit(
      SecurityLoaded(
        isBiometricEnabled: false,
        isBiometricAvailable: true,
        loginHistory: history,
      ),
    );
  }

  Future<void> toggleBiometric({required bool enable}) async {
    if (state is! SecurityLoaded) return;
    final current = state as SecurityLoaded;
    emit(const SecurityLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    emit(current.copyWith(isBiometricEnabled: enable));
  }

  Future<void> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    emit(const SecurityPinChanging());
    await Future.delayed(const Duration(milliseconds: 800));
    // Mock validation — accept any 6-digit pin
    if (currentPin.length < 6) {
      emit(const SecurityError(message: 'Incorrect current PIN'));
      return;
    }
    emit(const SecurityPinChanged());
  }
}
