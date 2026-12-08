import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/auth/application/register_use_case.dart';
import 'package:flutter_practice/features/auth/presentation/register_state.dart';

/// 🔌 REGISTER
class RegisterViewModel extends Cubit<RegisterState> {
  final RegisterUseCase registerUseCase;

  RegisterViewModel({required this.registerUseCase})
    : super(const RegisterInitial());

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    emit(const RegisterLoading());
    try {
      await registerUseCase.execute(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      emit(RegisterSuccess(email.trim()));
    } catch (e) {
      emit(RegisterFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
