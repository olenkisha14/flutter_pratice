import 'package:flutter/material.dart';

/// Campo de texto reutilizable para contraseñas con botón de visibilidad.
/// Utilizado tanto en el inicio de sesión como en el registro.
class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;

  const new({super.key, required this.controller, this.labelText = 'Contraseña'});

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _isHidden,
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _isHidden = !_isHidden),
          icon: Icon(_isHidden ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    );
  }
}
