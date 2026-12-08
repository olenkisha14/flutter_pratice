import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/auth/presentation/password_text_field.dart';
import 'package:flutter_practice/features/auth/presentation/register_state.dart';
import 'package:flutter_practice/features/auth/presentation/register_view_model.dart';

/// 🔌 REGISTER — formulario de creación de cuenta.
///
/// Al completarse el registro retorna al login mediante `Navigator.pop(context, email)`
/// para prellenar el correo, ya que el endpoint de registro no emite un token de sesión.
class RegisterPage extends StatefulWidget {
  final RegisterViewModel viewModel;

  const new({super.key, required this.viewModel});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // ⚠️ CAMBIA: un controller por campo que pida el enunciado.
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    widget.viewModel.close();
    super.dispose();
  }

  void _submit() {
    widget.viewModel.register(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de usuario')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: BlocConsumer<RegisterViewModel, RegisterState>(
            bloc: widget.viewModel,
            listener: (context, state) {
              if (state is RegisterSuccess) {
                Navigator.pop(context, state.email);
              } else if (state is RegisterFailure) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (context, state) {
              final isLoading = state is RegisterLoading;
              return Column(
                spacing: 16,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildField(_firstNameController, 'Nombre', Icons.person),
                  _buildField(
                    _lastNameController,
                    'Apellido',
                    Icons.person_outline,
                  ),
                  _buildField(
                    _emailController,
                    'Correo electrónico',
                    Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  PasswordTextField(
                    controller: _passwordController,
                    labelText: 'Contraseña',
                  ),
                  PasswordTextField(
                    controller: _confirmController,
                    labelText: 'Repetir contraseña',
                  ),
                  FilledButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Crear mi cuenta'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: keyboardType == null
          ? TextCapitalization.words
          : TextCapitalization.none,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
