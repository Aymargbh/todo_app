import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class GetTodo implements UseCase<Todo, GetTodoParams> {
  final TodoRepository repository;

  GetTodo(this.repository);

  @override
  Future<Either<Failure, Todo>> call(GetTodoParams params) async {
    return await repository.getTodo(params.id);
  }
}

class GetTodoParams extends Equatable {
  final int id;

  const GetTodoParams({required this.id});

  @override
  List<Object?> get props => [id];
}

