import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// States
abstract class KycState extends Equatable {
  const KycState();
  @override
  List<Object?> get props => [];
}

class KycInitial extends KycState {
  const KycInitial();
}

class KycLoading extends KycState {
  const KycLoading();
}

class KycLoaded extends KycState {
  final String
  overallStatus; // 'not_started' | 'in_progress' | 'pending_review' | 'verified' | 'rejected'
  final List<KycStep> steps;

  const KycLoaded({required this.overallStatus, required this.steps});

  bool get isVerified => overallStatus == 'verified';
  bool get canSubmit => steps.any(
    (s) => s.status == 'not_started' || s.status == 'action_required',
  );

  @override
  List<Object?> get props => [overallStatus, steps];
}

class KycSubmitting extends KycState {
  const KycSubmitting();
}

class KycSubmitted extends KycState {
  const KycSubmitted();
}

class KycError extends KycState {
  final String message;
  const KycError({required this.message});
  @override
  List<Object?> get props => [message];
}

// Model
class KycStep extends Equatable {
  final String id;
  final String title;
  final String description;
  final String
  status; // 'completed' | 'in_progress' | 'not_started' | 'action_required'
  final String? rejectionReason;

  const KycStep({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.rejectionReason,
  });

  bool get isCompleted => status == 'completed';
  bool get isActionRequired => status == 'action_required';

  @override
  List<Object?> get props => [id, title, description, status, rejectionReason];
}

// Cubit
class KycCubit extends Cubit<KycState> {
  KycCubit() : super(const KycInitial());

  Future<void> load() async {
    emit(const KycLoading());
    await Future.delayed(const Duration(milliseconds: 600));

    emit(
      const KycLoaded(
        overallStatus: 'in_progress',
        steps: [
          KycStep(
            id: 'personal_info',
            title: 'Personal Information',
            description: 'Name, date of birth, address',
            status: 'completed',
          ),
          KycStep(
            id: 'document',
            title: 'Identity Document',
            description: 'Passport, national ID, or driver\'s license',
            status: 'not_started',
          ),
          KycStep(
            id: 'selfie',
            title: 'Selfie Verification',
            description: 'Photo of your face matching your document',
            status: 'not_started',
          ),
          KycStep(
            id: 'review',
            title: 'Under Review',
            description: 'Our team will review your submission',
            status: 'not_started',
          ),
        ],
      ),
    );
  }

  Future<void> submitDocument({
    required String documentType,
    required String documentNumber,
  }) async {
    if (state is! KycLoaded) return;
    emit(const KycSubmitting());
    await Future.delayed(const Duration(milliseconds: 1200));
    emit(const KycSubmitted());
    await Future.delayed(const Duration(milliseconds: 300));
    // Reload with updated steps
    final updated = KycLoaded(
      overallStatus: 'pending_review',
      steps: const [
        KycStep(
          id: 'personal_info',
          title: 'Personal Information',
          description: 'Name, date of birth, address',
          status: 'completed',
        ),
        KycStep(
          id: 'document',
          title: 'Identity Document',
          description: 'Passport, national ID, or driver\'s license',
          status: 'completed',
        ),
        KycStep(
          id: 'selfie',
          title: 'Selfie Verification',
          description: 'Photo of your face matching your document',
          status: 'completed',
        ),
        KycStep(
          id: 'review',
          title: 'Under Review',
          description: 'Your documents are being reviewed (1-3 business days)',
          status: 'in_progress',
        ),
      ],
    );
    emit(updated);
  }
}
