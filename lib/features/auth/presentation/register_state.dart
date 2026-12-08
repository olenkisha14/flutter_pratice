/// 🔌 REGISTER — estados del registro. `sealed` obliga a cubrirlos todos.
sealed class RegisterState {
  const RegisterState();
}

class RegisterInitial extends RegisterState {
  const RegisterInitial();
}

class RegisterLoading extends RegisterState {
  const RegisterLoading();
}

class RegisterSuccess extends RegisterState {
  /// Email registrado: se devuelve al login para rellenarlo.
  final String email;

  const RegisterSuccess(this.email);
}

class RegisterFailure extends RegisterState {
  final String message;

  const RegisterFailure(this.message);
}
