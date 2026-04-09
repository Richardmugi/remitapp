import 'package:get_it/get_it.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/send_money/presentation/bloc/send_money_bloc.dart';
import 'features/recipients/presentation/bloc/recipients_cubit.dart';
import 'features/transactions/presentation/bloc/transactions_cubit.dart';
import 'features/profile/presentation/bloc/profile_cubit.dart';
import 'features/notifications/presentation/bloc/notifications_cubit.dart';
import 'features/exchange_rate/presentation/bloc/exchange_rate_cubit.dart';
import 'features/security/presentation/bloc/security_cubit.dart';
import 'features/kyc/presentation/bloc/kyc_cubit.dart';

final sl = GetIt.instance;

void setupInjection() {
  // Auth
  sl.registerFactory<AuthBloc>(() => AuthBloc());

  // Send Money
  sl.registerFactory<SendMoneyBloc>(() => SendMoneyBloc());

  // Recipients — implemented as Bloc but named RecipientsBloc
  sl.registerFactory<RecipientsBloc>(() => RecipientsBloc());

  // Transactions
  sl.registerFactory<TransactionsCubit>(() => TransactionsCubit());

  // Profile
  sl.registerFactory<ProfileCubit>(() => ProfileCubit());

  // Notifications
  sl.registerFactory<NotificationsCubit>(() => NotificationsCubit());

  // Exchange Rate
  sl.registerFactory<ExchangeRateCubit>(() => ExchangeRateCubit());

  // Security
  sl.registerFactory<SecurityCubit>(() => SecurityCubit());

  // KYC
  sl.registerFactory<KycCubit>(() => KycCubit());
}
