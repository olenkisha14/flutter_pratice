import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/auth/application/login_use_case.dart';
import 'package:flutter_practice/features/auth/presentation/login_state.dart';

class LoginViewModel extends Cubit<LoginState> {
  final LoginUseCase loginUseCase;

  LoginViewModel({required this.loginUseCase}) : super(const LoginInitial());

  Future<void> signIn(String email, String password) async {
    emit(const LoginLoading());
    try {
      final user = await loginUseCase.execute(email, password);
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
