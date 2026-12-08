import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/comments/domain/comment.dart';
import 'package:flutter_practice/features/comments/presentation/comments_state.dart';
import 'package:flutter_practice/features/comments/presentation/comments_view_model.dart';

/// Sección embebida de reseñas y comentarios debajo del detalle de un ítem.
///
/// Funciona como widget autónomo con su propio ViewModel; `ItemDetailPage`
/// la recibe ya instanciada mediante `commentsBuilder` sin importar esta feature.
///
/// 🔌 COMMENTS — para quitarla: borra `commentsBuilder` en `MainPage._openDetail`,
/// el bloque 🔌 COMMENTS del DI (con sus imports) y esta carpeta.
class CommentsSection extends StatefulWidget {
  final CommentsViewModel viewModel;
  final int itemId;

  const new({super.key, required this.viewModel, required this.itemId});

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _textController = TextEditingController();
  int _rating = 5;
  int _lastSentCount = 0;

  @override
  void initState() {
    super.initState();
    widget.viewModel.load(widget.itemId);
  }

  @override
  void dispose() {
    _textController.dispose();
    // registerFactory → el ViewModel es de esta sección: se cierra aquí.
    widget.viewModel.close();
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    widget.viewModel.send(
      itemId: widget.itemId,
      text: _textController.text,
      rating: _rating,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<CommentsViewModel, CommentsState>(
      bloc: widget.viewModel,
      listener: (context, state) {
        // Se publicó uno nuevo → limpia el formulario.
        if (state.sentCount != _lastSentCount) {
          _lastSentCount = state.sentCount;
          _textController.clear();
          setState(() => _rating = 5);
        }
        final message = state.message;
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Text('Opiniones', style: textTheme.titleLarge),
                const Spacer(),
                if (state.comments.isNotEmpty) ...[
                  const Icon(Icons.star_rounded, size: 18),
                  Text(
                    ' ${state.averageRating.toStringAsFixed(1)} '
                    '(${state.comments.length})',
                  ),
                ],
              ],
            ),
            _buildForm(state),
            ..._buildList(state),
          ],
        );
      },
    );
  }

  Widget _buildForm(CommentsState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            _StarsInput(
              value: _rating,
              onChanged: (value) => setState(() => _rating = value),
            ),
            TextField(
              controller: _textController,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Comparte tu opinión...',
              ),
            ),
            FilledButton.icon(
              onPressed: state.isSending ? null : _send,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Enviar opinión'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildList(CommentsState state) {
    if (state.isLoading) {
      return const [Center(child: CircularProgressIndicator())];
    }
    final errorMessage = state.errorMessage;
    if (errorMessage != null) return [Text(errorMessage)];
    if (state.comments.isEmpty) {
      return const [Text('Aún no hay opiniones. ¡Sé el primero!')];
    }
    // Se retornan widgets individuales porque la sección vive dentro del ListView del detalle.
    return [for (final comment in state.comments) _CommentTile(comment)];
  }
}

class _CommentTile extends StatelessWidget {
  final Comment comment;

  const _CommentTile(this.comment);

  @override
  Widget build(BuildContext context) {
    final createdAt = comment.createdAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        child: Text(
          comment.userName.isEmpty ? '?' : comment.userName[0].toUpperCase(),
        ),
      ),
      title: Row(
        children: [
          Expanded(child: Text(comment.userName)),
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= comment.rating ? Icons.star : Icons.star_border,
              size: 16,
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(comment.text),
          if (createdAt != null)
            Text(
              // Sin paquete intl: dd/mm/aaaa a mano.
              '${createdAt.day.toString().padLeft(2, '0')}/'
              '${createdAt.month.toString().padLeft(2, '0')}/'
              '${createdAt.year}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

/// Fila de 5 estrellas tocables (calificación del comentario).
class _StarsInput extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _StarsInput({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= value ? Icons.star : Icons.star_border,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ),
      ],
    );
  }
}
