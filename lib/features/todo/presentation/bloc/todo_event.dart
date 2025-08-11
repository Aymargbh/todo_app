import 'package:equatable/equatable.dart';
import '../../domain/entities/todo.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class GetTodosEvent extends TodoEvent {}

class GetTodoEvent extends TodoEvent {
  final int id;

  const GetTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class AddTodoEvent extends TodoEvent {
  final String title;
  final String? description;

  const AddTodoEvent({
    required this.title,
    this.description,
  });

  @override
  List<Object?> get props => [title, description];
}

class UpdateTodoEvent extends TodoEvent {
  final Todo todo;

  const UpdateTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

class DeleteTodoEvent extends TodoEvent {
  final int id;

  const DeleteTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleTodoEvent extends TodoEvent {
  final Todo todo;

  const ToggleTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

