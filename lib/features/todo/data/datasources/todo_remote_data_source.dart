import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/error/exceptions.dart';
import '../models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();
  Future<TodoModel> getTodo(int id);
  Future<TodoModel> addTodo(TodoModel todo);
  Future<TodoModel> updateTodo(TodoModel todo);
  Future<void> deleteTodo(int id);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final http.Client client;
  final String baseUrl = 'http://127.0.0.1:8000/api/todo'; // Remplacez par l'URL de votre backend Django

  TodoRemoteDataSourceImpl({required this.client});

  @override
  Future<List<TodoModel>> getTodos() async {
    final response = await client.get(
      Uri.parse('$baseUrl/todos/'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => TodoModel.fromJson(json)).toList();
    } else if (response.statusCode == 404) {
      throw NotFoundException();
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 403) {
      throw ForbiddenException();
    } else {
      throw ServerException();
    }
  }

  @override
  Future<TodoModel> getTodo(int id) async {
    final response = await client.get(
      Uri.parse('$baseUrl/todos/$id/'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return TodoModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 404) {
      throw NotFoundException();
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 403) {
      throw ForbiddenException();
    } else {
      throw ServerException();
    }
  }

  @override
  Future<TodoModel> addTodo(TodoModel todo) async {
    final response = await client.post(
      Uri.parse('$baseUrl/todos/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(todo.toJson()),
    );

    if (response.statusCode == 201) { // 201 Created pour les POST réussis
      return TodoModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 400) {
      throw InvalidInputException();
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 403) {
      throw ForbiddenException();
    } else {
      throw ServerException();
    }
  }

  @override
  Future<TodoModel> updateTodo(TodoModel todo) async {
    final response = await client.put(
      Uri.parse('$baseUrl/todos/${todo.id}/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(todo.toJson()),
    );

    if (response.statusCode == 200) {
      return TodoModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 400) {
      throw InvalidInputException();
    } else if (response.statusCode == 404) {
      throw NotFoundException();
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 403) {
      throw ForbiddenException();
    } else {
      throw ServerException();
    }
  }

  @override
  Future<void> deleteTodo(int id) async {
    final response = await client.delete(
      Uri.parse('$baseUrl/todos/$id/'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 204) { // 204 No Content pour les DELETE réussis
      return;
    } else if (response.statusCode == 404) {
      throw NotFoundException();
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 403) {
      throw ForbiddenException();
    } else {
      throw ServerException();
    }
  }
}

