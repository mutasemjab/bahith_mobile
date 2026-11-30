import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/api/api_result.dart';
import '../../../../core/api/dio_error_mapper.dart';
import '../../../../core/utils/json_parsing.dart';
import '../../../../core/utils/pagination.dart';
import '../../domain/entities/game_link_entity.dart';
import '../../domain/repositories/game_link_repository.dart';
import '../models/game_link_model.dart';

class GameLinkRepositoryImpl implements GameLinkRepository {
  final ApiClient _api;
  const GameLinkRepositoryImpl(this._api);

  @override
  ApiResult<PaginatedResult<GameLinkEntity>> getAll({
    required int page,
    int? subjectId,
    String? search,
  }) async {
    try {
      // Class filtering is applied server-side from the student's token.
      final response = await _api.get(
        ApiEndpoints.gameLinks,
        queryParams: {
          'page': page,
          'subject_id': ?subjectId,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      final list = response.data['data'] as List<dynamic>;
      final items = list
          .map((e) => GameLinkModel.fromJson(e as Map<String, dynamic>))
          .where((g) => g.url.isNotEmpty)
          .toList();
      final meta = response.data['pagination'] != null
          ? PaginationMeta.fromJson(response.data['pagination'])
          : PaginationMeta.single(items.length);
      return Right(PaginatedResult(items: items, meta: meta));
    } on DioException catch (e) {
      return Left(mapDioError(e));
    }
  }

  @override
  ApiResult<GameLinkEntity> getById(int id) async {
    try {
      final response = await _api.get(ApiEndpoints.gameLink(id));
      final data = response.data['data'] as Map<String, dynamic>;
      return Right(GameLinkModel.fromJson(unwrapResource(data, 'game_link')));
    } on DioException catch (e) {
      return Left(mapDioError(e));
    }
  }
}
