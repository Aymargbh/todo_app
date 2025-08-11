import 'package:equatable/equatable.dart';

class Todo extends Equatable {
  final int id;
  final String title;
  final String? description;
  final bool completed;

  const Todo({
    required this.id,
    required this.title,
    this.description,
    required this.completed,
  });

  @override
  List<Object?> get props => [id, title, description, completed];
}


