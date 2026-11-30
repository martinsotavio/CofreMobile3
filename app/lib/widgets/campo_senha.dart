import 'package:material_ui/material_ui.dart';

/// Campo de senha com botão de mostrar/ocultar.
class CampoSenha extends StatefulWidget {
  const CampoSenha({
    super.key,
    required this.controller,
    this.rotulo = 'Senha',
    this.validator,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.helperText,
    this.sufixoExtra,
  });

  final TextEditingController controller;
  final String rotulo;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final String? helperText;
  final Widget? sufixoExtra;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _oculta,
        enableSuggestions: false,
        autocorrect: false,
        validator: widget.validator,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        autofillHints: widget.autofillHints,
        decoration: InputDecoration(
          labelText: widget.rotulo,
          helperText: widget.helperText,
          prefixIcon: const Icon(Icons.key_outlined),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?widget.sufixoExtra,
              IconButton(
                tooltip: _oculta ? 'Mostrar' : 'Ocultar',
                icon: Icon(_oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _oculta = !_oculta),
              ),
            ],
          ),
        ),
      );
}
