import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/paginated_list_view.dart';
import '../../domain/entities/game_link_entity.dart';
import '../cubit/game_links_cubit.dart';

/// "الألعاب التعليمية" — list of game links for the student's class
/// (class filtering is done by the API). Tapping a game opens it in an
/// in-app WebView.
class GameLinksPage extends StatefulWidget {
  final int? subjectId;
  final String? subjectName;

  const GameLinksPage({super.key, this.subjectId, this.subjectName});

  @override
  State<GameLinksPage> createState() => _GameLinksPageState();
}

class _GameLinksPageState extends State<GameLinksPage> {
  late final GameLinksCubit _cubit = sl<GameLinksCubit>()
    ..subjectId = widget.subjectId
    ..loadFirstPage();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _cubit.close();
    _searchController.dispose();
    super.dispose();
  }

  void _open(GameLinkEntity game) {
    context.push(
      Uri(
        path: '/game-links/play',
        queryParameters: {'url': game.url, 'title': game.title},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.subjectName ?? 'الألعاب التعليمية')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _cubit.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن لعبة...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ),
          ),
          Expanded(
            child: PaginatedListView<GameLinkEntity>(
              cubit: _cubit,
              emptyMessage: 'لا توجد ألعاب متاحة حالياً',
              emptyIcon: Icons.sports_esports_rounded,
              itemBuilder: (context, game) =>
                  _GameLinkTile(game: game, onTap: () => _open(game)),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameLinkTile extends StatelessWidget {
  final GameLinkEntity game;
  final VoidCallback onTap;

  const _GameLinkTile({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Subject / teacher are hidden when the API returns null.
    final subtitle = [
      if (game.subjectName != null && game.subjectName!.isNotEmpty)
        game.subjectName!,
      if (game.teacherName != null && game.teacherName!.isNotEmpty)
        game.teacherName!,
    ].join(' · ');

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.sports_esports_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
