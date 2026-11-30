import 'package:dartz/dartz.dart';

import '../../../../core/cubit/paginated_cubit.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/pagination.dart';
import '../../domain/entities/game_link_entity.dart';
import '../../domain/repositories/game_link_repository.dart';

class GameLinksCubit extends PaginatedCubit<GameLinkEntity> {
  final GameLinkRepository _repository;
  String? searchQuery;
  int? subjectId;

  GameLinksCubit(this._repository);

  void search(String query) {
    searchQuery = query;
    loadFirstPage();
  }

  @override
  Future<Either<Failure, PaginatedResult<GameLinkEntity>>> fetchPage(
    int page,
  ) => _repository.getAll(
    page: page,
    subjectId: subjectId,
    search: searchQuery,
  );
}
