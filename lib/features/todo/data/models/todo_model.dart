import '../../domain/entities/todo.dart';

class TodoModel extends Todo {
  const TodoModel({
    required int id,
    required String title,
    String? description,
    required bool completed,
  }) : super(
          id: id,
          title: title,
          description: description,
          completed: completed,
        );

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json["id"],
      title: json["title"],
      description: json["description"],
      completed: json["completed"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "completed": completed,
    };
  }
}

