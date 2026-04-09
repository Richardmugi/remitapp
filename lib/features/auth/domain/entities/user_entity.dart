import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? profileImageUrl;
  final String kycStatus;
  final bool isBiometricEnabled;
  final String defaultCurrency;
  final double walletBalance;
  final DateTime createdAt;
  final bool isPhoneVerified;
  final bool isEmailVerified;

  const UserEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.profileImageUrl,
    this.kycStatus = 'pending',
    this.isBiometricEnabled = false,
    this.defaultCurrency = 'USD',
    this.walletBalance = 0.0,
    required this.createdAt,
    this.isPhoneVerified = false,
    this.isEmailVerified = false,
  });

  String get fullName => '$firstName $lastName';
  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();
  bool get isKycVerified => kycStatus == 'verified';

  UserEntity copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? profileImageUrl,
    String? kycStatus,
    bool? isBiometricEnabled,
    String? defaultCurrency,
    double? walletBalance,
    DateTime? createdAt,
    bool? isPhoneVerified,
    bool? isEmailVerified,
  }) {
    return UserEntity(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      kycStatus: kycStatus ?? this.kycStatus,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      walletBalance: walletBalance ?? this.walletBalance,
      createdAt: createdAt ?? this.createdAt,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    phoneNumber,
    profileImageUrl,
    kycStatus,
    isBiometricEnabled,
    defaultCurrency,
    walletBalance,
    createdAt,
    isPhoneVerified,
    isEmailVerified,
  ];
}
