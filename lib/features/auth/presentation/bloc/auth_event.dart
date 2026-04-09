import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginWithPin extends AuthEvent {
  final String identifier; // phone or email
  final String pin;
  const AuthLoginWithPin({required this.identifier, required this.pin});

  @override
  List<Object?> get props => [identifier, pin];
}

class AuthLoginWithBiometric extends AuthEvent {
  const AuthLoginWithBiometric();
}

class AuthRegisterRequested extends AuthEvent {
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  const AuthRegisterRequested({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [firstName, lastName, email, phoneNumber];
}

class AuthVerifyOtp extends AuthEvent {
  final String phoneNumber;
  final String otp;
  const AuthVerifyOtp({required this.phoneNumber, required this.otp});

  @override
  List<Object?> get props => [phoneNumber, otp];
}

class AuthResendOtp extends AuthEvent {
  final String phoneNumber;
  const AuthResendOtp({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class AuthSetPin extends AuthEvent {
  final String pin;
  final String confirmPin;
  const AuthSetPin({required this.pin, required this.confirmPin});

  @override
  List<Object?> get props => [pin, confirmPin];
}

class AuthLogout extends AuthEvent {
  const AuthLogout();
}

class AuthForgotPin extends AuthEvent {
  final String identifier;
  const AuthForgotPin({required this.identifier});

  @override
  List<Object?> get props => [identifier];
}
