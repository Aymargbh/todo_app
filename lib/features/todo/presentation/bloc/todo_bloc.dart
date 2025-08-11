import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/todo.dart';
import '../../domain/usecases/add_todo.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/get_all_todos.dart';
import '../../domain/usecases/get_todo.dart';
import '../../domain/usecases/update_todo.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodos getTodos;
  final GetTodo getTodo;
  final AddTodo addTodo;
  final UpdateTodo updateTodo;
  final DeleteTodo deleteTodo;

  TodoBloc({
    required this.getTodos,
    required this.getTodo,
    required this.addTodo,
    required this.updateTodo,
    required this.deleteTodo,
  }) : super(TodoInitial()) {
    on<GetTodosEvent>(_onGetTodos);
    on<GetTodoEvent>(_onGetTodo);
    on<AddTodoEvent>(_onAddTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
  }

  void _onGetTodos(GetTodosEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final failureOrTodos = await getTodos(NoParams());
    emit(_eitherLoadedOrErrorState(failureOrTodos, 'Tâches récupérées avec succès'));
  }

  void _onGetTodo(GetTodoEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final failureOrTodo = await getTodo(GetTodoParams(id: event.id));
    failureOrTodo.fold(
      (failure) => emit(TodoError(_mapFailureToMessage(failure))),
      (todo) => emit(TodoLoaded(todo)),
    );
  }

  void _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final todo = Todo(
      id: 0, // L'ID sera assigné par le backend
      title: event.title,
      description: event.description,
      completed: false,
    );
    final failureOrTodo = await addTodo(AddTodoParams(todo: todo));
    failureOrTodo.fold(
      (failure) => emit(TodoError(_mapFailureToMessage(failure))),
      (todo) {
        emit(TodoOperationSuccess('Tâche ajoutée avec succès'));
        // Recharger la liste des tâches
        add(GetTodosEvent());
      },
    );
  }

  void _onUpdateTodo(UpdateTodoEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final failureOrTodo = await updateTodo(UpdateTodoParams(todo: event.todo));
    failureOrTodo.fold(
      (failure) => emit(TodoError(_mapFailureToMessage(failure))),
      (todo) {
        emit(TodoOperationSuccess('Tâche mise à jour avec succès'));
        // Recharger la liste des tâches
        add(GetTodosEvent());
      },
    );
  }

  void _onDeleteTodo(DeleteTodoEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final failureOrSuccess = await deleteTodo(DeleteTodoParams(id: event.id));
    failureOrSuccess.fold(
      (failure) => emit(TodoError(_mapFailureToMessage(failure))),
      (_) {
        emit(TodoOperationSuccess('Tâche supprimée avec succès'));
        // Recharger la liste des tâches
        add(GetTodosEvent());
      },
    );
  }

  void _onToggleTodo(ToggleTodoEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final updatedTodo = Todo(
      id: event.todo.id,
      title: event.todo.title,
      description: event.todo.description,
      completed: !event.todo.completed,
    );
    final failureOrTodo = await updateTodo(UpdateTodoParams(todo: updatedTodo));
    failureOrTodo.fold(
      (failure) => emit(TodoError(_mapFailureToMessage(failure))),
      (todo) {
        emit(TodoOperationSuccess('Statut de la tâche modifié'));
        // Recharger la liste des tâches
        add(GetTodosEvent());
      },
    );
  }

  TodoState _eitherLoadedOrErrorState(
    Either<Failure, List<Todo>> either,
    String successMessage,
  ) {
    return either.fold(
      (failure) => TodoError(_mapFailureToMessage(failure)),
      (todos) => TodosLoaded(todos),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return 'Erreur du serveur. Veuillez réessayer plus tard.';
      case CacheFailure:
        return 'Erreur de cache. Veuillez réessayer.';
      case NetworkFailure:
        return 'Erreur de réseau. Vérifiez votre connexion internet.';
      case InvalidInputFailure:
        return 'Données invalides. Veuillez vérifier vos informations.';
      case NotFoundFailure:
        return 'Ressource non trouvée.';
      case UnauthorizedFailure:
        return 'Non autorisé. Veuillez vous connecter.';
      case ForbiddenFailure:
        return 'Accès interdit.';
      default:
        return 'Une erreur inattendue s\'est produite.';
    }
  }
}

