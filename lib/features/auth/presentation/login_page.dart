import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/auth/presentation/login_state.dart';
import 'package:recipe_app/features/auth/presentation/login_view_model.dart';
import 'package:recipe_app/features/auth/presentation/password_text_field.dart';


class LoginPage extends StatefulWidget {
  final LoginViewModel viewModel;

  final void Function(BuildContext context) onLoginSuccess;


  const new({
    super.key,
    required this.viewModel,
    required this.onLoginSuccess,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    widget.viewModel.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: BlocConsumer<LoginViewModel, LoginState>(
              bloc: widget.viewModel,
              listener: (context, state) {
                if (state is LoginSuccess) {
                  widget.onLoginSuccess(context);
                } else if (state is LoginFailure) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              // builder construye la interfaz según el estado actual del Cubit.
              builder: (context, state) {
                final isLoading = state is LoginLoading;
                return Column(
                  spacing: 16,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 44,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      'Mi Catálogo',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Inicia sesión para continuar',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    PasswordTextField(
                      controller: _passwordController,
                      labelText: 'Contraseña',
                    ),
                    FilledButton(
                      onPressed: isLoading
                          ? null
                          : () => widget.viewModel.signIn(
                              _emailController.text,
                              _passwordController.text,
                            ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Ingresar'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}