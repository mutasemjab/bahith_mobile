import '../../../../core/utils/json_parsing.dart';
import '../../domain/entities/game_link_entity.dart';

class GameLinkModel extends GameLinkEntity {
  const GameLinkModel({
    required super.id,
    required super.title,
    required super.url,
    super.subjectId,
    super.subjectName,
    super.teacherName,
    super.className,
  });

  factory GameLinkModel.fromJson(Map<String, dynamic> json) {
    final subject = json['subject'];
    return GameLinkModel(
      id: toInt(json['id']),
      title: (json['title'] ?? json['title_ar'] ?? json['title_en'] ?? '')
          .toString(),
      url: (json['url'] ?? '').toString(),
      subjectId: toIntOrNull(subject is Map ? subject['id'] : null),
      subjectName: relatedName(subject),
      teacherName: relatedName(json['teacher']),
      className: relatedName(json['class']),
    );
  }
}
