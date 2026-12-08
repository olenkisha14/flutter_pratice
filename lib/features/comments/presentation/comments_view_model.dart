import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/comments/application/add_comment_use_case.dart';
import 'package:flutter_practice/features/comments/application/get_comments_use_case.dart';
import 'package:flutter_practice/features/comments/presentation/comments_state.dart';

class CommentsViewModel extends Cubit<CommentsState> {
  final GetCommentsUseCase getCommentsUseCase;
  final AddCommentUseCase addCommentUseCase;

  CommentsViewModel({
    required this.getCommentsUseCase,
    required this.addCommentUseCase,
  }) : super(const CommentsState());

  Future<void> load(int itemId) async {
    emit(state.copyWith(isLoading: true));
    try {
      final comments = await getCommentsUseCase.execute(itemId);
      emit(state.copyWith(isLoading: false, comments: comments));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> send({
    required int itemId,
    required String text,
    required int rating,
  }) async {
    emit(state.copyWith(isSending: true));
    try {
      await addCommentUseCase.execute(
        itemId: itemId,
        text: text,
        rating: rating,
      );
      // Recarga para ver el comentario nuevo (con nombre y fecha del server).
      final comments = await getCommentsUseCase.execute(itemId);
      emit(
        state.copyWith(
          isLoading: false,
          isSending: false,
          comments: comments,
          sentCount: state.sentCount + 1,
          message: 'Comentario publicado',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSending: false,
          message: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }
}
