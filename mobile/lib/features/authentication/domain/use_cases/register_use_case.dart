import '../entities/auth_user.dart';
import '../phone_numbers.dart';
import '../failures/auth_failure.dart';
import '../repositories/auth_repository.dart';

/// Validates registration fields and delegates to [AuthRepository].
class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call(RegisterRequest request) {
    if (request.fullName.trim().isEmpty) {
      throw const AuthFailure('Full name is required.');
    }
    if (request.email.trim().isEmpty) {
      throw const AuthFailure('Email address is required.');
    }
    if (!request.email.contains('@')) {
      throw const AuthFailure('Enter a valid email address.');
    }
    if (!RegExp(r'^\d{5}-\d{7}-\d$').hasMatch(request.cnic.trim())) {
      throw const AuthFailure('CNIC must be in the format 35202-1234567-1.');
    }
    final phoneIssue = PhoneNumbers.check(request.phone);
    if (phoneIssue != null) {
      throw AuthFailure(PhoneNumbers.message(phoneIssue));
    }
    if (request.password.length < 8) {
      throw const AuthFailure('Password must be at least 8 characters.');
    }
    if (request.password != request.confirmPassword) {
      throw const AuthFailure('Passwords do not match.');
    }

    return _repository.register(request);
  }
}
