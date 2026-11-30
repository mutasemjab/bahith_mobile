import 'package:equatable/equatable.dart';

class GameLinkEntity extends Equatable {
  final int id;
  final String title;
  final String url;
  final int? subjectId;
  final String? subjectName;
  final String? teacherName;
  final String? className;

  const GameLinkEntity({
    required this.id,
    required this.title,
    required this.url,
    this.subjectId,
    this.subjectName,
    this.teacherName,
    this.className,
  });

  @override
  List<Object?> get props => [id, title, url];
}
