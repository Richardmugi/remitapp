import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/entities/user_entity.dart';

// States
abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final UserEntity user;
  const ProfileLoaded({required this.user});
  @override
  List<Object?> get props => [user];
}

class ProfileUpdating extends ProfileState {
  final UserEntity user;
  const ProfileUpdating({required this.user});
  @override
  List<Object?> get props => [user];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError({required this.message});
  @override
  List<Object?> get props => [message];
}

// Cubit
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(const ProfileInitial());

  Future<void> load() async {
    emit(const ProfileLoading());
    await Future.delayed(const Duration(milliseconds: 600));
    emit(ProfileLoaded(user: _mockUser()));
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    if (state is! ProfileLoaded) return;
    final current = (state as ProfileLoaded).user;
    emit(ProfileUpdating(user: current));
    await Future.delayed(const Duration(milliseconds: 800));
    emit(
      ProfileLoaded(
        user: UserEntity(
          id: current.id,
          firstName: firstName ?? current.firstName,
          lastName: lastName ?? current.lastName,
          email: email ?? current.email,
          phoneNumber: current.phoneNumber,
          kycStatus: current.kycStatus,
          walletBalance: current.walletBalance,
          defaultCurrency: current.defaultCurrency,
          isBiometricEnabled: current.isBiometricEnabled,
          isPhoneVerified: current.isPhoneVerified,
          isEmailVerified: current.isEmailVerified,
          createdAt: current.createdAt,
        ),
      ),
    );
  }

  UserEntity _mockUser() {
    return UserEntity(
      id: 'user_001',
      firstName: 'Alex',
      lastName: 'Johnson',
      email: 'alex.johnson@email.com',
      phoneNumber: '+1 (555) 123-4567',
      kycStatus: 'verified',
      walletBalance: 2450.75,
      defaultCurrency: 'USD',
      isBiometricEnabled: true,
      isPhoneVerified: true,
      isEmailVerified: true,
      createdAt: DateTime(2023, 6, 15),
    );
  }
}
