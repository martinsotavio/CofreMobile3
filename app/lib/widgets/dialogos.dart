import 'package:material_ui/material_ui.dart';

/// Pergunta de confirmação. Devolve `true` só se o usuário confirmar.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String acao = 'Confirmar',
  bool destrutiva = false,
}) async {
  final cores = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(
          style: destrutiva ? FilledButton.styleFrom(backgroundColor: cores.error, foregroundColor: cores.onError) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(acao),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Diálogo com um campo de texto (criar/renomear pasta). Devolve o texto ou `null` se cancelar.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  required String rotulo,
  String inicial = '',
  String acao = 'Salvar',
}) {
  final controller = TextEditingController(text: inicial);
  final form = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Form(
        key: form,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(labelText: rotulo),
          validator: (v) => (v == null || v.trim().isEmpty) ? '$rotulo é obrigatório' : null,
          onFieldSubmitted: (_) {
            if (form.currentState!.validate()) Navigator.pop(ctx, controller.text.trim());
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(ctx, controller.text.trim());
          },
          child: Text(acao),
        ),
      ],
    ),
  );
}
