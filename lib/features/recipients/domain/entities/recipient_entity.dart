import 'package:equatable/equatable.dart';

class RecipientEntity extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phoneNumber;
  final String countryCode;
  final String countryName;
  final String? bankName;
  final String? bankAccountNumber;
  final String? bankRoutingNumber;
  final String? mobileMoneyProvider;
  final String? mobileMoneyNumber;
  final String deliveryMethod;
  final DateTime createdAt;
  final bool isFavorite;

  const RecipientEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phoneNumber,
    required this.countryCode,
    required this.countryName,
    this.bankName,
    this.bankAccountNumber,
    this.bankRoutingNumber,
    this.mobileMoneyProvider,
    this.mobileMoneyNumber,
    required this.deliveryMethod,
    required this.createdAt,
    this.isFavorite = false,
  });

  String get fullName => '$firstName $lastName';
  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    phoneNumber,
    countryCode,
    bankName,
    bankAccountNumber,
    deliveryMethod,
    isFavorite,
  ];
}
