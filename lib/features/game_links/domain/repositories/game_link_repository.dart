import '../../../../core/api/api_result.dart';
import '../../../../core/utils/pagination.dart';
import '../entities/game_link_entity.dart';

abstract class GameLinkRepository {
  ApiResult<PaginatedResult<GameLinkEntity>> getAll({
    required int page,
    int? subjectId,
    String? search,
  });

  ApiResult<GameLinkEntity> getById(int id);
}
