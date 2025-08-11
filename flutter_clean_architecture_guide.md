# Guide Complet : Flutter Todo App avec Clean Architecture et Django REST Framework

**Auteur :** Manus AI  
**Date :** 22 juillet 2025  
**Version :** 1.0

## Table des Matières

1. [Introduction à la Clean Architecture](#introduction)
2. [Principes Fondamentaux](#principes)
3. [Architecture du Projet Flutter](#architecture-flutter)
4. [Intégration avec Django REST Framework](#integration-django)
5. [Structure des Dossiers](#structure-dossiers)
6. [Implémentation Détaillée](#implementation)
7. [Gestion des États](#state-management)
8. [Tests et Qualité](#tests)
9. [Déploiement et Maintenance](#deploiement)

## 1. Introduction à la Clean Architecture {#introduction}

La Clean Architecture, conceptualisée par Robert C. Martin (Uncle Bob), représente une approche révolutionnaire dans la conception d'applications logicielles. Cette méthodologie vise à créer des systèmes qui sont indépendants des frameworks, testables, indépendants de l'interface utilisateur, indépendants de la base de données, et indépendants de tout agent externe.

Dans le contexte d'une application Flutter intégrée avec un backend Django REST Framework, la Clean Architecture nous permet de créer une séparation claire des responsabilités, facilitant ainsi la maintenance, les tests, et l'évolutivité de notre application de gestion de tâches (todo).

### Pourquoi la Clean Architecture pour Flutter ?

Flutter, en tant que framework de développement d'applications multiplateformes, bénéficie énormément de l'application des principes de Clean Architecture. Cette approche nous permet de :

- **Séparer la logique métier** de l'interface utilisateur, rendant notre code plus maintenable
- **Faciliter les tests** en isolant chaque couche de l'application
- **Améliorer la réutilisabilité** du code entre différentes plateformes
- **Simplifier l'intégration** avec des services externes comme notre API Django
- **Réduire le couplage** entre les différents composants de l'application

## 2. Principes Fondamentaux {#principes}

La Clean Architecture repose sur un ensemble de principes clés qui guident la conception et l'organisation du code. Le principe central est la **Règle de Dépendance**, qui stipule que les dépendances du code ne peuvent pointer que vers l'intérieur. Cela signifie que les couches intérieures ne doivent avoir aucune connaissance des couches extérieures. Les couches extérieures dépendent des couches intérieures, mais pas l'inverse.

Les couches principales de la Clean Architecture sont :

### a. Entités (Entities)

Les entités encapsulent les règles métier de l'entreprise. Elles sont les objets les plus stables de l'application et ne devraient jamais changer en raison d'une modification de l'interface utilisateur, de la base de données ou d'un framework externe. Dans notre cas, une entité `Todo` représenterait une tâche avec ses propriétés (titre, description, statut, etc.).

### b. Cas d'Utilisation (Use Cases / Interactors)

Les cas d'utilisation contiennent les règles métier spécifiques à l'application. Ils orchestrent le flux de données vers et depuis les entités. Un cas d'utilisation `AddTodo` par exemple, définirait comment une nouvelle tâche est ajoutée, incluant la validation et la persistance. Ils sont indépendants de l'interface utilisateur et de la base de données.

### c. Adaptateurs d'Interface (Interface Adapters)

Cette couche est responsable de la conversion des données des formats les plus pratiques pour les cas d'utilisation et les entités, vers les formats les plus pratiques pour les agents externes (base de données, web, UI). Elle comprend :

- **Passerelles (Gateways) / Référentiels (Repositories)** : Interfaces abstraites définies dans la couche Domain mais implémentées dans la couche Data. Elles permettent aux cas d'utilisation de communiquer avec les sources de données sans en connaître les détails d'implémentation.
- **Présentateurs (Presenters)** : Prépare les données pour l'interface utilisateur.
- **Contrôleurs (Controllers)** : Reçoit les entrées de l'interface utilisateur et les transmet aux cas d'utilisation.

### d. Frameworks et Pilotes (Frameworks & Drivers)

C'est la couche la plus externe, où se trouvent les frameworks et les outils concrets comme Flutter, Django REST Framework, les bases de données, etc. Cette couche contient les implémentations concrètes des interfaces définies dans les couches intérieures. Elle est la plus volatile et la plus susceptible de changer.

**Tableau 1: Résumé des Couches de la Clean Architecture**

| Couche                      | Description                               | Exemples dans notre projet                                                 | Dépendances                                                        | Stabilité    |
| --------------------------- | ----------------------------------------- | -------------------------------------------------------------------------- | ------------------------------------------------------------------ | ------------ |
| **Entités**                 | Règles métier de l'entreprise             | `Todo` (titre, description, complété)                                      | Aucune                                                             | Très stable  |
| **Cas d'Utilisation**       | Règles métier spécifiques à l'application | `AddTodoUseCase`, `GetTodosUseCase`                                        | Entités, Repositories (interfaces)                                 | Stable       |
| **Adaptateurs d'Interface** | Convertit les données entre les couches   | `TodoRepository` (interface), `TodoModel` (pour API), `TodoBloc` (pour UI) | Cas d'Utilisation, Entités, Frameworks & Pilotes (implémentations) | Moins stable |
| **Frameworks & Pilotes**    | Implémentations concrètes, UI, DB, API    | Flutter UI, `TodoApiDataSource`, `TodoRepositoryImpl`                      | Toutes les couches intérieures                                     | Volatile     |

## 3. Architecture du Projet Flutter {#architecture-flutter}

Dans un projet Flutter, la Clean Architecture se manifeste par une séparation logique des responsabilités en différentes couches, chacune ayant un rôle bien défini. Cette structure favorise la maintenabilité, la testabilité et l'évolutivité de l'application.

### a. Couche Domain (Cœur de l'application)

C'est la couche la plus interne et la plus abstraite. Elle contient la logique métier pure et ne dépend d'aucune autre couche. Elle est indépendante de l'UI, de la base de données ou de tout framework externe. Elle est composée de :

- **Entités (Entities)** : Objets Dart purs qui représentent les concepts métier de l'application. Par exemple, `TodoEntity` pour une tâche.
- **Interfaces de Référentiels (Repository Interfaces)** : Contrats (classes abstraites) qui définissent les opérations que les sources de données doivent implémenter. Par exemple, `TodoRepository` qui définit des méthodes comme `getTodos()`, `addTodo()`, etc.
- **Cas d'Utilisation (Use Cases / Interactors)** : Classes qui encapsulent des opérations métier spécifiques. Ils coordonnent le flux de données entre les entités et les référentiels. Par exemple, `GetTodosUseCase` ou `AddTodoUseCase`.

### b. Couche Data (Implémentation des sources de données)

Cette couche est responsable de la récupération et de la persistance des données. Elle implémente les interfaces de référentiels définies dans la couche Domain. Elle est composée de :

- **Modèles de Données (Data Models)** : Classes qui représentent la structure des données reçues ou envoyées aux sources externes (API, base de données locale). Elles peuvent inclure des méthodes de conversion vers et depuis les entités. Par exemple, `TodoModel` qui correspond à la structure JSON de l'API Django.
- **Sources de Données (Data Sources)** : Classes qui interagissent directement avec les sources de données externes (API REST, base de données locale, stockage partagé). Par exemple, `TodoRemoteDataSource` pour l'API Django et `TodoLocalDataSource` pour une base de données locale (si applicable).
- **Implémentations de Référentiels (Repository Implementations)** : Classes qui implémentent les interfaces de référentiels de la couche Domain. Elles coordonnent les différentes sources de données et gèrent la logique de cache ou de fallback. Par exemple, `TodoRepositoryImpl`.

### c. Couche Presentation (Interface Utilisateur)

C'est la couche la plus externe, responsable de l'affichage de l'interface utilisateur et de la gestion des interactions de l'utilisateur. Elle dépend des couches Domain et Data (via les cas d'utilisation et les référentiels). Elle est composée de :

- **Widgets (Widgets)** : Les composants UI de Flutter (StatelessWidget, StatefulWidget).
- **Gestionnaires d'État (State Management)** : Des solutions comme BLoC (Business Logic Component), Provider, Riverpod, ou GetX pour gérer l'état de l'application et séparer la logique de présentation de l'UI. Dans notre cas, nous utiliserons BLoC pour sa robustesse et sa testabilité.
- **Pages/Écrans (Pages/Screens)** : Les différentes vues de l'application qui composent l'interface utilisateur.

**Figure 1: Diagramme des Couches de la Clean Architecture dans Flutter**

```mermaid
graph TD
    subgraph Presentation
        UI[Widgets/Pages]
        StateManagement[BLoC/Provider]
    end

    subgraph Domain
        UseCases[Use Cases]
        RepositoriesInterface[Repository Interfaces]
        Entities[Entities]
    end

    subgraph Data
        RepositoryImpl[Repository Implementations]
        DataSources[Data Sources]
        DataModels[Data Models]
    end

    UI --> StateManagement
    StateManagement --> UseCases
    UseCases --> RepositoriesInterface
    UseCases --> Entities
    RepositoriesInterface --> RepositoryImpl
    RepositoryImpl --> DataSources
    DataSources --> DataModels

    style UI fill:#f9f,stroke:#333,stroke-width:2px
    style StateManagement fill:#f9f,stroke:#333,stroke-width:2px
    style UseCases fill:#bbf,stroke:#333,stroke-width:2px
    style RepositoriesInterface fill:#bbf,stroke:#333,stroke-width:2px
    style Entities fill:#bbf,stroke:#333,stroke-width:2px
    style RepositoryImpl fill:#bfb,stroke:#333,stroke-width:2px
    style DataSources fill:#bfb,stroke:#333,stroke-width:2px
    style DataModels fill:#bfb,stroke:#333,stroke-width:2px
```

_Note: Le diagramme ci-dessus illustre les dépendances entre les couches. Les flèches indiquent la direction des dépendances, toujours de l'extérieur vers l'intérieur._

## 4. Intégration avec Django REST Framework {#integration-django}

L'intégration de notre application Flutter avec un backend Django REST Framework (DRF) est un aspect crucial de ce projet. DRF fournit une API RESTful robuste et flexible, que notre application Flutter consommera pour gérer les tâches (CRUD : Create, Read, Update, Delete).

### a. Modélisation des Données

Il est essentiel que les modèles de données côté Flutter (`TodoModel` dans la couche Data) correspondent aux sérialiseurs et aux modèles définis dans votre backend Django. Par exemple, si votre modèle `Todo` en Django a des champs `title`, `description`, et `completed`, votre `TodoModel` Flutter devra refléter cette structure.

```python
# Exemple de modèle Django (backend)
from django.db import models

class Todo(models.Model):
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True, null=True)
    completed = models.BooleanField(default=False)

    def __str__(self):
        return self.title
```

```python
# Exemple de sérialiseur Django (backend)
from rest_framework import serializers
from .models import Todo

class TodoSerializer(serializers.ModelSerializer):
    class Meta:
        model = Todo
        fields = ['id', 'title', 'description', 'completed']
```

Côté Flutter, nous aurons un `TodoModel` qui pourra être converti depuis/vers JSON, et qui pourra être mappé vers notre `TodoEntity` de la couche Domain.

### b. Communication API

La communication avec l'API DRF se fera via la couche Data de notre application Flutter, spécifiquement via une `RemoteDataSource`. Nous utiliserons la bibliothèque `http` ou `dio` pour effectuer les requêtes HTTP (GET, POST, PUT, DELETE).

Les points d'extrémité (endpoints) de l'API Django devront être clairement définis. Par exemple :

- `GET /api/todos/` : Récupérer toutes les tâches
- `POST /api/todos/` : Créer une nouvelle tâche
- `GET /api/todos/<id>/` : Récupérer une tâche spécifique
- `PUT /api/todos/<id>/` : Mettre à jour une tâche spécifique
- `DELETE /api/todos/<id>/` : Supprimer une tâche spécifique

### c. Gestion des Erreurs

Une gestion robuste des erreurs est primordiale. Notre `RemoteDataSource` devra gérer les différents codes de statut HTTP (400 Bad Request, 401 Unauthorized, 404 Not Found, 500 Internal Server Error, etc.) et les convertir en exceptions ou en types d'échecs compréhensibles par la couche Domain (par exemple, `ServerException`, `NetworkException`).

### d. Authentification (si nécessaire)

Si votre backend Django REST Framework utilise un système d'authentification (par exemple, Token Authentication, JWT), la `RemoteDataSource` sera également responsable d'inclure les en-têtes d'authentification nécessaires dans chaque requête. Cela implique généralement de stocker le token d'authentification de manière sécurisée côté client (par exemple, avec `shared_preferences` ou `flutter_secure_storage`) et de l'ajouter aux requêtes HTTP.

**Tableau 2: Mappage des Opérations CRUD Flutter vers DRF**

| Opération Flutter  | Méthode HTTP | Endpoint DRF       | Description                               |
| ------------------ | ------------ | ------------------ | ----------------------------------------- |
| `getTodos()`       | `GET`        | `/api/todos/`      | Récupère la liste de toutes les tâches.   |
| `addTodo(todo)`    | `POST`       | `/api/todos/`      | Crée une nouvelle tâche.                  |
| `updateTodo(todo)` | `PUT`        | `/api/todos/<id>/` | Met à jour une tâche existante.           |
| `deleteTodo(id)`   | `DELETE`     | `/api/todos/<id>/` | Supprime une tâche.                       |
| `getTodo(id)`      | `GET`        | `/api/todos/<id>/` | Récupère une tâche spécifique par son ID. |

## 5. Structure des Dossiers {#structure-dossiers}

Une structure de dossiers bien organisée est cruciale pour maintenir la clarté et la conformité avec les principes de la Clean Architecture. Nous allons organiser notre projet Flutter en séparant clairement les couches Domain, Data et Presentation.

```
lib/
├── core/                  # Code générique et commun à toutes les couches (ex: gestion des erreurs, constantes)
│   ├── error/             # Définitions des exceptions et échecs personnalisés
│   │   └── failures.dart
│   └── usecases/          # Classe de base pour les cas d'utilisation
│       └── usecase.dart
├── features/              # Contient les fonctionnalités de l'application (ex: todo, auth)
│   └── todo/              # Module spécifique à la gestion des tâches
│       ├── data/          # Couche Data pour la fonctionnalité 'todo'
│       │   ├── datasources/ # Implémentations des sources de données (API, local)
│       │   │   ├── todo_remote_data_source.dart
│       │   │   └── todo_local_data_source.dart
│       │   ├── models/      # Modèles de données pour la sérialisation/désérialisation
│       │   │   └── todo_model.dart
│       │   └── repositories/ # Implémentation concrète du repository
│       │       └── todo_repository_impl.dart
│       ├── domain/        # Couche Domain pour la fonctionnalité 'todo'
│       │   ├── entities/    # Entités métier
│       │   │   └── todo.dart
│       │   ├── repositories/ # Interfaces des repositories
│       │   │   └── todo_repository.dart
│       │   └── usecases/    # Cas d'utilisation
│       │       ├── add_todo.dart
│       │       ├── delete_todo.dart
│       │       ├── get_all_todos.dart
│       │       ├── get_todo.dart
│       │       └── update_todo.dart
│       └── presentation/  # Couche Presentation pour la fonctionnalité 'todo'
│           ├── bloc/        # Logique de gestion d'état (BLoC)
│           │   ├── todo_bloc.dart
│           │   └── todo_event.dart
│           │   └── todo_state.dart
│           ├── pages/       # Écrans/Pages de l'application
│           │   └── todo_list_page.dart
│           └── widgets/     # Composants UI réutilisables
│               └── todo_card.dart
├── injection_container.dart # Fichier pour la configuration de l'injection de dépendances
└── main.dart              # Point d'entrée de l'application
```

### Explication de la Structure :

- **`lib/core/`** : Ce dossier contient le code générique et transversal qui peut être utilisé par n'importe quelle couche ou fonctionnalité. Cela inclut les définitions d'erreurs (`failures.dart`) et une classe de base pour les cas d'utilisation (`usecase.dart`).
- **`lib/features/`** : C'est le cœur de l'organisation par fonctionnalité. Chaque sous-dossier représente une fonctionnalité majeure de l'application (par exemple, `todo`, `auth`, `user_profile`). Cette approche est très efficace pour les grandes applications, car elle permet de travailler sur des modules isolés.
- **`lib/features/todo/`** : À l'intérieur de chaque fonctionnalité, nous retrouvons la structure classique de la Clean Architecture :
  - **`data/`** : Contient tout ce qui concerne la récupération et la persistance des données pour la fonctionnalité `todo`. Cela inclut les sources de données (`datasources`), les modèles de données (`models`) et l'implémentation du repository (`repositories`).
  - **`domain/`** : Contient la logique métier pure de la fonctionnalité `todo`. Cela inclut les entités (`entities`), les interfaces des repositories (`repositories`) et les cas d'utilisation (`usecases`). C'est la couche la plus indépendante.
  - **`presentation/`** : Contient l'interface utilisateur et la logique de présentation pour la fonctionnalité `todo`. Cela inclut la gestion d'état (`bloc`), les pages (`pages`) et les widgets réutilisables (`widgets`).
- **`injection_container.dart`** : Ce fichier centralisera la configuration de l'injection de dépendances, permettant de fournir les instances des classes (repositories, use cases, etc.) à travers l'application.
- **`main.dart`** : Le point d'entrée de l'application Flutter, où l'injection de dépendances sera initialisée et l'application démarrée.

Cette structure modulaire et par couches garantit que les dépendances vont toujours de l'extérieur vers l'intérieur, respectant ainsi la Règle de Dépendance de la Clean Architecture. Elle facilite également la navigation dans le projet et la compréhension de la place de chaque fichier.

## 6. Implémentation Détaillée {#implementation}

Nous allons maintenant plonger dans l'implémentation concrète de chaque couche, en commençant par le cœur de notre application : la couche Domain.

### 6.1. Couche Domain

La couche Domain est le cœur de notre application. Elle contient les entités, les interfaces des repositories et les cas d'utilisation. Elle est totalement indépendante de toute implémentation externe.

#### 6.1.1. Entités (Entities)

Les entités sont des objets Dart purs qui représentent les règles métier de notre application. Pour notre application de tâches, nous aurons une entité `Todo`.

**Fichier : `lib/features/todo/domain/entities/todo.dart`**

```dart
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
```

_Explication :_

- Nous utilisons `equatable` pour faciliter la comparaison d'objets `Todo` et la gestion de l'état dans les BLoC. En implémentant `Equatable`, nous n'avons pas besoin de surcharger manuellement les opérateurs `==` et `hashCode`.
- L'entité `Todo` contient les propriétés essentielles d'une tâche : `id`, `title`, `description` (optionnel) et `completed`.
- L'entité est `const` pour des raisons de performance et d'immutabilité.

#### 6.1.2. Interfaces de Référentiels (Repository Interfaces)

Les interfaces de référentiels définissent les contrats pour les opérations de données. Elles sont abstraites et ne contiennent aucune logique d'implémentation. Elles sont définies dans la couche Domain mais seront implémentées dans la couche Data.

**Fichier : `lib/features/todo/domain/repositories/todo_repository.dart`**

```dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/todo.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getTodos();
  Future<Either<Failure, Todo>> getTodo(int id);
  Future<Either<Failure, Todo>> addTodo(Todo todo);
  Future<Either<Failure, Todo>> updateTodo(Todo todo);
  Future<Either<Failure, Unit>> deleteTodo(int id);
}
```

_Explication :_

- Nous utilisons `dartz` pour la gestion des erreurs et des succès. `Either<Failure, Type>` est un type fonctionnel qui représente soit un échec (`Failure`) soit un succès (`Type`). Cela permet une gestion explicite des erreurs et évite de lancer des exceptions.
- `Failure` est une classe abstraite définie dans `lib/core/error/failures.dart` (nous la créerons plus tard) qui représente différents types d'erreurs (serveur, cache, etc.).
- `Unit` de `dartz` est utilisé pour les opérations qui ne retournent pas de valeur significative (comme la suppression).
- L'interface `TodoRepository` définit les méthodes CRUD pour les tâches.

#### 6.1.3. Cas d'Utilisation (Use Cases)

Les cas d'utilisation encapsulent la logique métier spécifique à l'application. Ils orchestrent les opérations en utilisant les interfaces de référentiels. Chaque cas d'utilisation représente une action métier spécifique.

Nous aurons besoin d'une classe de base pour tous nos cas d'utilisation.

**Fichier : `lib/core/usecases/usecase.dart`**

```dart
import 'package:dartz/dartz.dart';
import '../error/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}
```

_Explication :_

- `UseCase` est une classe abstraite générique qui définit une méthode `call`. Cette méthode sera le point d'entrée pour exécuter le cas d'utilisation.
- `Type` est le type de retour du cas d'utilisation (par exemple, `List<Todo>`, `Todo`, `Unit`).
- `Params` est le type des paramètres d'entrée du cas d'utilisation. Si un cas d'utilisation n'a pas de paramètres, nous utiliserons la classe `NoParams`.

Maintenant, implémentons les cas d'utilisation spécifiques pour notre application de tâches :

**Fichier : `lib/features/todo/domain/usecases/get_all_todos.dart`**

```dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class GetTodos implements UseCase<List<Todo>, NoParams> {
  final TodoRepository repository;

  GetTodos(this.repository);

  @override
  Future<Either<Failure, List<Todo>>> call(NoParams params) async {
    return await repository.getTodos();
  }
}
```

**Fichier : `lib/features/todo/domain/usecases/get_todo.dart`**

```dart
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
```

**Fichier : `lib/features/todo/domain/usecases/add_todo.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class AddTodo implements UseCase<Todo, AddTodoParams> {
  final TodoRepository repository;

  AddTodo(this.repository);

  @override
  Future<Either<Failure, Todo>> call(AddTodoParams params) async {
    return await repository.addTodo(params.todo);
  }
}

class AddTodoParams extends Equatable {
  final Todo todo;

  const AddTodoParams({required this.todo});

  @override
  List<Object?> get props => [todo];
}
```

**Fichier : `lib/features/todo/domain/usecases/update_todo.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class UpdateTodo implements UseCase<Todo, UpdateTodoParams> {
  final TodoRepository repository;

  UpdateTodo(this.repository);

  @override
  Future<Either<Failure, Todo>> call(UpdateTodoParams params) async {
    return await repository.updateTodo(params.todo);
  }
}

class UpdateTodoParams extends Equatable {
  final Todo todo;

  const UpdateTodoParams({required this.todo});

  @override
  List<Object?> get props => [todo];
}
```

**Fichier : `lib/features/todo/domain/usecases/delete_todo.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/todo_repository.dart';

class DeleteTodo implements UseCase<Unit, DeleteTodoParams> {
  final TodoRepository repository;

  DeleteTodo(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DeleteTodoParams params) async {
    return await repository.deleteTodo(params.id);
  }
}

class DeleteTodoParams extends Equatable {
  final int id;

  const DeleteTodoParams({required this.id});

  @override
  List<Object?> get props => [id];
}
```

_Explication des cas d'utilisation :_

- Chaque cas d'utilisation prend une instance de `TodoRepository` dans son constructeur, respectant ainsi le principe d'inversion de dépendance.
- La méthode `call` de chaque cas d'utilisation délègue l'opération au repository correspondant.
- Des classes `Params` spécifiques sont définies pour chaque cas d'utilisation qui nécessite des paramètres, assurant la clarté et la sécurité des types.

### 6.2. Couche Data

La couche Data est responsable de la récupération et de la persistance des données. Elle implémente les interfaces de référentiels définies dans la couche Domain et interagit avec les sources de données externes (dans notre cas, l'API Django REST Framework).

#### 6.2.1. Modèles de Données (Data Models)

Les modèles de données sont des classes qui représentent la structure des données telles qu'elles sont reçues ou envoyées aux sources externes (par exemple, JSON de l'API REST). Ils sont également responsables de la conversion entre le format de données externe et les entités de la couche Domain.

**Fichier : `lib/features/todo/data/models/todo_model.dart`**

```dart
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
```

_Explication :_

- `TodoModel` étend `Todo` (notre entité), ce qui signifie qu'un `TodoModel` est aussi un `Todo`. Cela facilite le mappage.
- La méthode `fromJson` est un constructeur d'usine qui permet de créer une instance de `TodoModel` à partir d'un objet JSON (Map).
- La méthode `toJson` convertit une instance de `TodoModel` en un objet Map, qui peut ensuite être encodé en JSON pour être envoyé à l'API.

#### 6.2.2. Sources de Données (Data Sources)

Les sources de données sont des classes qui interagissent directement avec les sources de données externes. Pour notre application, nous aurons une source de données distante (`TodoRemoteDataSource`) qui communiquera avec l'API Django REST Framework.

**Fichier : `lib/features/todo/data/datasources/todo_remote_data_source.dart`**

```dart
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
  final String baseUrl = 'http://127.0.0.1:8000/api'; // Remplacez par l'URL de votre backend Django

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
```

_Explication :_

- Nous utilisons le package `http` pour les requêtes HTTP. Assurez-vous de l'avoir ajouté à votre `pubspec.yaml`.
- `TodoRemoteDataSource` est une interface abstraite qui définit les méthodes pour interagir avec l'API distante.
- `TodoRemoteDataSourceImpl` est l'implémentation concrète de cette interface. Elle prend un `http.Client` en paramètre pour faciliter les tests.
- La `baseUrl` doit être mise à jour avec l'URL réelle de votre backend Django REST Framework.
- La gestion des erreurs est implémentée en vérifiant les codes de statut HTTP et en lançant des exceptions personnalisées (`ServerException`, `NotFoundException`, etc.). Ces exceptions seront mappées à des `Failure` dans le repository.

**Fichier : `lib/core/error/exceptions.dart`**

```dart
class ServerException implements Exception {}

class CacheException implements Exception {}

class NetworkException implements Exception {}

class InvalidInputException implements Exception {}

class NotFoundException implements Exception {}

class UnauthorizedException implements Exception {}

class ForbiddenException implements Exception {}
```

_Explication :_

- Ces classes d'exception sont des marqueurs pour différents types d'erreurs qui peuvent survenir lors de l'interaction avec les sources de données. Elles seront utilisées par la couche Data et converties en `Failure` par la couche Repository.

#### 6.2.3. Implémentations de Référentiels (Repository Implementations)

L'implémentation du référentiel est le pont entre la couche Domain et la couche Data. Elle implémente l'interface `TodoRepository` définie dans la couche Domain et utilise les sources de données pour récupérer et persister les données. Elle est également responsable de la gestion des erreurs en mappant les exceptions des sources de données aux `Failure` de la couche Domain.

**Fichier : `lib/features/todo/data/repositories/todo_repository_impl.dart`**

```dart
import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_remote_data_source.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;

  TodoRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<Todo>>> getTodos() async {
    try {
      final remoteTodos = await remoteDataSource.getTodos();
      return Right(remoteTodos);
    } on ServerException {
      return Left(ServerFailure());
    } on NotFoundException {
      return Left(NotFoundFailure());
    } on UnauthorizedException {
      return Left(UnauthorizedFailure());
    } on ForbiddenException {
      return Left(ForbiddenFailure());
    } on NetworkException {
      return Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Todo>> getTodo(int id) async {
    try {
      final remoteTodo = await remoteDataSource.getTodo(id);
      return Right(remoteTodo);
    } on ServerException {
      return Left(ServerFailure());
    } on NotFoundException {
      return Left(NotFoundFailure());
    } on UnauthorizedException {
      return Left(UnauthorizedFailure());
    } on ForbiddenException {
      return Left(ForbiddenFailure());
    } on NetworkException {
      return Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Todo>> addTodo(Todo todo) async {
    try {
      final todoModel = TodoModel(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        completed: todo.completed,
      );
      final newTodo = await remoteDataSource.addTodo(todoModel);
      return Right(newTodo);
    } on ServerException {
      return Left(ServerFailure());
    } on InvalidInputException {
      return Left(InvalidInputFailure());
    } on UnauthorizedException {
      return Left(UnauthorizedFailure());
    } on ForbiddenException {
      return Left(ForbiddenFailure());
    } on NetworkException {
      return Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(Todo todo) async {
    try {
      final todoModel = TodoModel(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        completed: todo.completed,
      );
      final updatedTodo = await remoteDataSource.updateTodo(todoModel);
      return Right(updatedTodo);
    } on ServerException {
      return Left(ServerFailure());
    } on InvalidInputException {
      return Left(InvalidInputFailure());
    } on NotFoundException {
      return Left(NotFoundFailure());
    } on UnauthorizedException {
      return Left(UnauthorizedFailure());
    } on ForbiddenException {
      return Left(ForbiddenFailure());
    } on NetworkException {
      return Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTodo(int id) async {
    try {
      await remoteDataSource.deleteTodo(id);
      return Right(unit);
    } on ServerException {
      return Left(ServerFailure());
    } on NotFoundException {
      return Left(NotFoundFailure());
    } on UnauthorizedException {
      return Left(UnauthorizedFailure());
    } on ForbiddenException {
      return Left(ForbiddenFailure());
    } on NetworkException {
      return Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure());
    }
  }
}
```

_Explication :_

- `TodoRepositoryImpl` implémente `TodoRepository` et prend une instance de `TodoRemoteDataSource` dans son constructeur.
- Chaque méthode du repository appelle la méthode correspondante de la source de données distante.
- La gestion des erreurs est effectuée à l'aide de blocs `try-catch`. Les exceptions lancées par la source de données sont capturées et mappées aux `Failure` appropriées de la couche Domain. Cela garantit que la couche Domain ne traite que des `Failure` et n'a pas connaissance des détails d'implémentation des exceptions de la couche Data.
- `Right(value)` représente un succès et `Left(failure)` représente un échec, conformément à la convention `Either` de `dartz`.

### 6.3. Couche Presentation

La couche Presentation est responsable de l'interface utilisateur et de la gestion de l'état de l'application. Elle utilise les cas d'utilisation de la couche Domain pour effectuer des opérations métier et affiche les résultats à l'utilisateur. Dans notre implémentation, nous utiliserons le pattern BLoC (Business Logic Component) pour la gestion d'état.

#### 6.3.1. Gestion d'État avec BLoC

Le pattern BLoC sépare la logique de présentation de l'interface utilisateur. Il utilise des streams pour gérer l'état de l'application et réagir aux événements de l'utilisateur. BLoC est particulièrement adapté à la Clean Architecture car il respecte la séparation des responsabilités.

**Fichier : `lib/features/todo/presentation/bloc/todo_event.dart`**

```dart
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
```

_Explication :_

- `TodoEvent` est la classe de base abstraite pour tous les événements liés aux tâches.
- Chaque événement représente une action que l'utilisateur peut effectuer (récupérer les tâches, ajouter une tâche, etc.).
- Les événements étendent `Equatable` pour faciliter la comparaison et éviter les reconstructions inutiles de l'interface utilisateur.

**Fichier : `lib/features/todo/presentation/bloc/todo_state.dart`**

```dart
import 'package:equatable/equatable.dart';
import '../../domain/entities/todo.dart';

abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

class TodoInitial extends TodoState {}

class TodoLoading extends TodoState {}

class TodosLoaded extends TodoState {
  final List<Todo> todos;

  const TodosLoaded(this.todos);

  @override
  List<Object?> get props => [todos];
}

class TodoLoaded extends TodoState {
  final Todo todo;

  const TodoLoaded(this.todo);

  @override
  List<Object?> get props => [todo];
}

class TodoOperationSuccess extends TodoState {
  final String message;

  const TodoOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class TodoError extends TodoState {
  final String message;

  const TodoError(this.message);

  @override
  List<Object?> get props => [message];
}
```

_Explication :_

- `TodoState` est la classe de base abstraite pour tous les états liés aux tâches.
- Chaque état représente un état possible de l'interface utilisateur (chargement, données chargées, erreur, etc.).
- Les états étendent également `Equatable` pour optimiser les reconstructions de l'interface utilisateur.

**Fichier : `lib/features/todo/presentation/bloc/todo_bloc.dart`**

```dart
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
```

_Explication :_

- `TodoBloc` étend `Bloc<TodoEvent, TodoState>` et gère la logique de présentation pour les tâches.
- Il prend tous les cas d'utilisation nécessaires dans son constructeur, respectant ainsi le principe d'inversion de dépendance.
- Chaque méthode `_on...` gère un type d'événement spécifique et émet les états appropriés.
- La méthode `_mapFailureToMessage` convertit les `Failure` de la couche Domain en messages d'erreur compréhensibles par l'utilisateur.
- Après certaines opérations (ajout, mise à jour, suppression), le BLoC recharge automatiquement la liste des tâches pour maintenir l'interface utilisateur à jour.

#### 6.3.2. Interface Utilisateur

Maintenant, créons l'interface utilisateur qui utilise notre BLoC pour afficher et gérer les tâches.

**Fichier : `lib/features/todo/presentation/widgets/todo_card.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/todo.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';

class TodoCard extends StatelessWidget {
  final Todo todo;

  const TodoCard({
    Key? key,
    required this.todo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: ListTile(
        leading: Checkbox(
          value: todo.completed,
          onChanged: (_) {
            context.read<TodoBloc>().add(ToggleTodoEvent(todo));
          },
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
            color: todo.completed ? Colors.grey : null,
          ),
        ),
        subtitle: todo.description != null && todo.description!.isNotEmpty
            ? Text(
                todo.description!,
                style: TextStyle(
                  color: todo.completed ? Colors.grey : null,
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () {
                _showEditDialog(context, todo);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                _showDeleteConfirmation(context, todo);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, Todo todo) {
    final titleController = TextEditingController(text: todo.title);
    final descriptionController = TextEditingController(text: todo.description ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la tâche'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Titre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                final updatedTodo = Todo(
                  id: todo.id,
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim().isEmpty
                      ? null
                      : descriptionController.text.trim(),
                  completed: todo.completed,
                );
                context.read<TodoBloc>().add(UpdateTodoEvent(updatedTodo));
                Navigator.of(context).pop();
              }
            },
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Todo todo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${todo.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TodoBloc>().add(DeleteTodoEvent(todo.id));
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
```

_Explication :_

- `TodoCard` est un widget réutilisable qui affiche une tâche individuelle.
- Il utilise `context.read<TodoBloc>()` pour accéder au BLoC et déclencher des événements.
- Le widget inclut des fonctionnalités pour basculer le statut de la tâche, la modifier et la supprimer.
- Les dialogues de modification et de suppression offrent une expérience utilisateur intuitive.

**Fichier : `lib/features/todo/presentation/pages/todo_list_page.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/todo_card.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({Key? key}) : super(key: key);

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  @override
  void initState() {
    super.initState();
    // Charger les tâches au démarrage
    context.read<TodoBloc>().add(GetTodosEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Tâches'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: BlocConsumer<TodoBloc, TodoState>(
        listener: (context, state) {
          if (state is TodoError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is TodoOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodosLoaded) {
            if (state.todos.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Aucune tâche pour le moment',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Appuyez sur + pour ajouter une tâche',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                context.read<TodoBloc>().add(GetTodosEvent());
              },
              child: ListView.builder(
                itemCount: state.todos.length,
                itemBuilder: (context, index) {
                  return TodoCard(todo: state.todos[index]);
                },
              ),
            );
          } else if (state is TodoError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TodoBloc>().add(GetTodosEvent());
                    },
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('État inconnu'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        tooltip: 'Ajouter une tâche',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle tâche'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Titre *',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                context.read<TodoBloc>().add(
                      AddTodoEvent(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                      ),
                    );
                Navigator.of(context).pop();
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
```

_Explication :_

- `TodoListPage` est la page principale qui affiche la liste des tâches.
- Elle utilise `BlocConsumer` pour écouter les changements d'état et réagir en conséquence.
- Le `listener` gère les messages de succès et d'erreur via des SnackBar.
- Le `builder` construit l'interface utilisateur en fonction de l'état actuel.
- La page inclut un `RefreshIndicator` pour permettre à l'utilisateur de recharger les données.
- Un `FloatingActionButton` permet d'ajouter de nouvelles tâches.

### 6.4. Injection de Dépendances

L'injection de dépendances est un principe fondamental de la Clean Architecture qui permet de découpler les composants de l'application et de faciliter les tests. Dans notre implémentation Flutter, nous utilisons le package `get_it` pour gérer l'injection de dépendances.

#### 6.4.1. Configuration de GetIt

GetIt est un service locator simple mais puissant pour Dart et Flutter. Il permet d'enregistrer des instances de classes et de les récupérer n'importe où dans l'application sans avoir à les passer explicitement dans les constructeurs.

**Fichier : `lib/injection_container/injection_container.dart`**

```dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../features/todo/data/datasources/todo_remote_data_source.dart';
import '../features/todo/data/repositories/todo_repository_impl.dart';
import '../features/todo/domain/repositories/todo_repository.dart';
import '../features/todo/domain/usecases/add_todo.dart';
import '../features/todo/domain/usecases/delete_todo.dart';
import '../features/todo/domain/usecases/get_all_todos.dart';
import '../features/todo/domain/usecases/get_todo.dart';
import '../features/todo/domain/usecases/update_todo.dart';
import '../features/todo/presentation/bloc/todo_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Todo
  // Bloc
  sl.registerFactory(
    () => TodoBloc(
      getTodos: sl(),
      getTodo: sl(),
      addTodo: sl(),
      updateTodo: sl(),
      deleteTodo: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTodos(sl()));
  sl.registerLazySingleton(() => GetTodo(sl()));
  sl.registerLazySingleton(() => AddTodo(sl()));
  sl.registerLazySingleton(() => UpdateTodo(sl()));
  sl.registerLazySingleton(() => DeleteTodo(sl()));

  // Repository
  sl.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSourceImpl(client: sl()),
  );

  //! Core

  //! External
  sl.registerLazySingleton(() => http.Client());
}
```

_Explication :_

- `sl` est une instance globale de GetIt qui sera utilisée dans toute l'application.
- `registerFactory` crée une nouvelle instance à chaque fois qu'elle est demandée. C'est idéal pour les BLoCs qui doivent être recréés.
- `registerLazySingleton` crée une instance unique qui est créée seulement lors de la première demande.
- L'ordre d'enregistrement est important : les dépendances doivent être enregistrées avant les classes qui les utilisent.

#### 6.4.2. Intégration dans l'Application Principale

**Fichier : `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/todo/presentation/bloc/todo_bloc.dart';
import 'features/todo/presentation/pages/todo_list_page.dart';
import 'injection_container/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App - Clean Architecture',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (_) => di.sl<TodoBloc>(),
        child: const TodoListPage(),
      ),
    );
  }
}
```

_Explication :_

- `WidgetsFlutterBinding.ensureInitialized()` s'assure que le binding Flutter est initialisé avant d'exécuter du code asynchrone.
- `await di.init()` initialise toutes les dépendances avant de démarrer l'application.
- `di.sl<TodoBloc>()` récupère une instance de `TodoBloc` depuis le service locator.

### 6.5. Tests Unitaires

Les tests sont essentiels pour garantir la qualité et la fiabilité de l'application. La Clean Architecture facilite grandement les tests en isolant chaque couche et en utilisant l'injection de dépendances.

#### 6.5.1. Tests de la Couche Domain

Les tests de la couche Domain sont les plus simples car ils ne dépendent d'aucune infrastructure externe.

**Fichier : `test/features/todo/domain/usecases/get_todos_test.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/entities/todo.dart';
import 'package:todo_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:todo_app/features/todo/domain/usecases/get_all_todos.dart';

import 'get_todos_test.mocks.dart';

@GenerateMocks([TodoRepository])
void main() {
  late GetTodos usecase;
  late MockTodoRepository mockTodoRepository;

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    usecase = GetTodos(mockTodoRepository);
  });

  const tTodoList = [
    Todo(id: 1, title: 'Test Todo 1', completed: false),
    Todo(id: 2, title: 'Test Todo 2', completed: true),
  ];

  test(
    'should get todos from the repository',
    () async {
      // arrange
      when(mockTodoRepository.getTodos())
          .thenAnswer((_) async => const Right(tTodoList));

      // act
      final result = await usecase(NoParams());

      // assert
      expect(result, const Right(tTodoList));
      verify(mockTodoRepository.getTodos());
      verifyNoMoreInteractions(mockTodoRepository);
    },
  );
}
```

#### 6.5.2. Tests de la Couche Data

Les tests de la couche Data vérifient que les données sont correctement mappées et que les erreurs sont gérées appropriément.

**Fichier : `test/features/todo/data/models/todo_model_test.dart`**

```dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/features/todo/data/models/todo_model.dart';
import 'package:todo_app/features/todo/domain/entities/todo.dart';

import '../../../../fixtures/fixture_reader.dart';

void main() {
  const tTodoModel = TodoModel(
    id: 1,
    title: 'Test Todo',
    description: 'Test Description',
    completed: false,
  );

  test(
    'should be a subclass of Todo entity',
    () async {
      // assert
      expect(tTodoModel, isA<Todo>());
    },
  );

  group('fromJson', () {
    test(
      'should return a valid model when the JSON contains all fields',
      () async {
        // arrange
        final Map<String, dynamic> jsonMap = json.decode(fixture('todo.json'));

        // act
        final result = TodoModel.fromJson(jsonMap);

        // assert
        expect(result, tTodoModel);
      },
    );

    test(
      'should return a valid model when description is null',
      () async {
        // arrange
        final Map<String, dynamic> jsonMap = json.decode(fixture('todo_no_description.json'));

        // act
        final result = TodoModel.fromJson(jsonMap);

        // assert
        expect(result.description, null);
      },
    );
  });

  group('toJson', () {
    test(
      'should return a JSON map containing the proper data',
      () async {
        // act
        final result = tTodoModel.toJson();

        // assert
        final expectedMap = {
          "id": 1,
          "title": "Test Todo",
          "description": "Test Description",
          "completed": false,
        };
        expect(result, expectedMap);
      },
    );
  });
}
```

#### 6.5.3. Tests de la Couche Presentation

Les tests de la couche Presentation vérifient que les BLoCs réagissent correctement aux événements et émettent les bons états.

**Fichier : `test/features/todo/presentation/bloc/todo_bloc_test.dart`**

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/entities/todo.dart';
import 'package:todo_app/features/todo/domain/usecases/add_todo.dart';
import 'package:todo_app/features/todo/domain/usecases/delete_todo.dart';
import 'package:todo_app/features/todo/domain/usecases/get_all_todos.dart';
import 'package:todo_app/features/todo/domain/usecases/get_todo.dart';
import 'package:todo_app/features/todo/domain/usecases/update_todo.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_event.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_state.dart';

import 'todo_bloc_test.mocks.dart';

@GenerateMocks([
  GetTodos,
  GetTodo,
  AddTodo,
  UpdateTodo,
  DeleteTodo,
])
void main() {
  late TodoBloc bloc;
  late MockGetTodos mockGetTodos;
  late MockGetTodo mockGetTodo;
  late MockAddTodo mockAddTodo;
  late MockUpdateTodo mockUpdateTodo;
  late MockDeleteTodo mockDeleteTodo;

  setUp(() {
    mockGetTodos = MockGetTodos();
    mockGetTodo = MockGetTodo();
    mockAddTodo = MockAddTodo();
    mockUpdateTodo = MockUpdateTodo();
    mockDeleteTodo = MockDeleteTodo();

    bloc = TodoBloc(
      getTodos: mockGetTodos,
      getTodo: mockGetTodo,
      addTodo: mockAddTodo,
      updateTodo: mockUpdateTodo,
      deleteTodo: mockDeleteTodo,
    );
  });

  test('initialState should be TodoInitial', () {
    expect(bloc.state, equals(TodoInitial()));
  });

  group('GetTodosEvent', () {
    const tTodoList = [
      Todo(id: 1, title: 'Test Todo 1', completed: false),
      Todo(id: 2, title: 'Test Todo 2', completed: true),
    ];

    blocTest<TodoBloc, TodoState>(
      'should emit [TodoLoading, TodosLoaded] when data is gotten successfully',
      build: () {
        when(mockGetTodos(any))
            .thenAnswer((_) async => const Right(tTodoList));
        return bloc;
      },
      act: (bloc) => bloc.add(GetTodosEvent()),
      expect: () => [
        TodoLoading(),
        const TodosLoaded(tTodoList),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'should emit [TodoLoading, TodoError] when getting data fails',
      build: () {
        when(mockGetTodos(any))
            .thenAnswer((_) async => Left(ServerFailure()));
        return bloc;
      },
      act: (bloc) => bloc.add(GetTodosEvent()),
      expect: () => [
        TodoLoading(),
        const TodoError('Erreur du serveur. Veuillez réessayer plus tard.'),
      ],
    );
  });

  group('AddTodoEvent', () {
    const tTodo = Todo(id: 1, title: 'New Todo', completed: false);

    blocTest<TodoBloc, TodoState>(
      'should emit [TodoLoading, TodoOperationSuccess, TodoLoading, TodosLoaded] when todo is added successfully',
      build: () {
        when(mockAddTodo(any))
            .thenAnswer((_) async => const Right(tTodo));
        when(mockGetTodos(any))
            .thenAnswer((_) async => const Right([tTodo]));
        return bloc;
      },
      act: (bloc) => bloc.add(const AddTodoEvent(title: 'New Todo')),
      expect: () => [
        TodoLoading(),
        const TodoOperationSuccess('Tâche ajoutée avec succès'),
        TodoLoading(),
        const TodosLoaded([tTodo]),
      ],
    );
  });
}
```

### 6.6. Configuration des Tests

Pour exécuter les tests, nous devons ajouter les dépendances de test nécessaires et créer quelques fichiers utilitaires.

**Ajout des dépendances de test dans `pubspec.yaml`:**

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.2
  bloc_test: ^9.1.4
  build_runner: ^2.4.7
```

**Fichier : `test/fixtures/fixture_reader.dart`**

```dart
import 'dart:io';

String fixture(String name) => File('test/fixtures/$name').readAsStringSync();
```

**Fichier : `test/fixtures/todo.json`**

```json
{
  "id": 1,
  "title": "Test Todo",
  "description": "Test Description",
  "completed": false
}
```

**Fichier : `test/fixtures/todo_no_description.json`**

```json
{
  "id": 1,
  "title": "Test Todo",
  "description": null,
  "completed": false
}
```

### 6.7. Intégration avec Django REST Framework

Pour que l'application Flutter fonctionne correctement avec votre backend Django REST Framework, voici les points importants à considérer :

#### 6.7.1. Structure de l'API Django

Votre API Django devrait exposer les endpoints suivants :

- `GET /api/todos/` - Récupérer toutes les tâches
- `POST /api/todos/` - Créer une nouvelle tâche
- `GET /api/todos/{id}/` - Récupérer une tâche spécifique
- `PUT /api/todos/{id}/` - Mettre à jour une tâche
- `DELETE /api/todos/{id}/` - Supprimer une tâche

#### 6.7.2. Format des Données

Le format JSON attendu pour les tâches devrait correspondre à notre modèle :

```json
{
  "id": 1,
  "title": "Titre de la tâche",
  "description": "Description optionnelle",
  "completed": false
}
```

#### 6.7.3. Gestion des Erreurs

L'API Django devrait retourner les codes de statut HTTP appropriés :

- `200 OK` - Succès pour GET et PUT
- `201 Created` - Succès pour POST
- `204 No Content` - Succès pour DELETE
- `400 Bad Request` - Données invalides
- `401 Unauthorized` - Non authentifié
- `403 Forbidden` - Non autorisé
- `404 Not Found` - Ressource non trouvée
- `500 Internal Server Error` - Erreur serveur

#### 6.7.4. Configuration CORS

Si vous testez l'application sur un émulateur ou un appareil, assurez-vous que Django est configuré pour accepter les requêtes CORS :

```python
# settings.py
INSTALLED_APPS = [
    # ...
    'corsheaders',
]

MIDDLEWARE = [
    # ...
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.common.CommonMiddleware',
    # ...
]

# Pour le développement uniquement
CORS_ALLOW_ALL_ORIGINS = True
```

#### 6.7.5. Configuration de l'URL de Base

N'oubliez pas de mettre à jour l'URL de base dans `TodoRemoteDataSourceImpl` :

```dart
final String baseUrl = 'http://votre-serveur-django.com/api'; // Remplacez par votre URL
```

Pour les tests locaux :

- Émulateur Android : `http://10.0.2.2:8000/api`
- Simulateur iOS : `http://localhost:8000/api`
- Appareil physique : `http://[IP_DE_VOTRE_MACHINE]:8000/api`

### 6.8. Gestion des Thèmes (Clair et Sombre)

Pour offrir une meilleure expérience utilisateur, l'application inclut la possibilité de basculer entre un thème clair et un thème sombre. Cette fonctionnalité est implémentée en utilisant le package `provider` pour la gestion de l'état du thème et des `ThemeData` personnalisés.

#### 6.8.1. Définition des Thèmes

Les thèmes clair et sombre sont définis dans un fichier séparé pour une meilleure organisation et réutilisabilité.

**Fichier : `lib/core/theme/app_themes.dart`**

```dart
import 'package:flutter/material.dart';

class AppThemes {
  // Thème clair
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 2,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 4,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // Thème sombre
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 2,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 4,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
```

_Explication :_

- `AppThemes` fournit deux `ThemeData` statiques : `lightTheme` et `darkTheme`.
- Chaque thème est configuré avec `useMaterial3: true` pour utiliser les dernières spécifications de Material Design.
- `colorScheme.fromSeed` est utilisé pour générer une palette de couleurs cohérente à partir d'une couleur de base (`Colors.deepPurple`).
- Des styles spécifiques sont appliqués pour `AppBarTheme`, `CardTheme`, `FloatingActionButtonThemeData` et `ElevatedButtonThemeData` pour assurer une cohérence visuelle.

#### 6.8.2. Fournisseur de Thème (Theme Provider)

Un `ChangeNotifier` est utilisé pour gérer l'état actuel du thème et notifier les auditeurs des changements.

**Fichier : `lib/core/theme/theme_provider.dart`**

```dart
import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme(bool isDarkMode) {
    _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
```

_Explication :_

- `ThemeProvider` étend `ChangeNotifier`, ce qui lui permet de notifier ses auditeurs lorsque le thème change.
- `_themeMode` stocke le mode de thème actuel (`ThemeMode.system`, `ThemeMode.light`, `ThemeMode.dark`). Initialement, il est défini sur `ThemeMode.system` pour respecter les préférences du système d'exploitation.
- La méthode `toggleTheme` met à jour `_themeMode` en fonction de l'entrée `isDarkMode` et appelle `notifyListeners()` pour reconstruire les widgets qui dépendent de ce fournisseur.

#### 6.8.3. Intégration dans `main.dart`

Le `ThemeProvider` est injecté au niveau le plus élevé de l'arbre des widgets pour que l'ensemble de l'application puisse accéder et réagir aux changements de thème.

**Fichier : `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_themes.dart';
import 'core/theme/theme_provider.dart';
import 'features/todo/presentation/bloc/todo_bloc.dart';
import 'features/todo/presentation/pages/todo_list_page.dart';
import 'injection_container/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(ChangeNotifierProvider(
    create: (context) => ThemeProvider(),
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Todo App - Clean Architecture',
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          themeMode: themeProvider.themeMode,
          home: BlocProvider(
            create: (_) => di.sl<TodoBloc>(),
            child: const TodoListPage(),
          ),
        );
      },
    );
  }
}
```

_Explication :_

- `ChangeNotifierProvider` de `provider` est utilisé pour fournir une instance de `ThemeProvider` à l'arbre des widgets.
- `MyApp` est enveloppé dans un `Consumer<ThemeProvider>` pour écouter les changements de thème.
- `MaterialApp` utilise `AppThemes.lightTheme` et `AppThemes.darkTheme` pour les thèmes clair et sombre, et `themeMode` est lié à `themeProvider.themeMode`.

#### 6.8.4. Basculement du Thème dans l'UI

Un bouton dans l'AppBar de `TodoListPage` permet à l'utilisateur de basculer entre les thèmes clair et sombre.

**Fichier : `lib/features/todo/presentation/pages/todo_list_page.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme_provider.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/todo_card.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({Key? key}) : super(key: key);

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  @override
  void initState() {
    super.initState();
    // Charger les tâches au démarrage
    context.read<TodoBloc>().add(GetTodosEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Tâches'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme(
                Theme.of(context).brightness == Brightness.light,
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<TodoBloc, TodoState>(
        listener: (context, state) {
          if (state is TodoError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is TodoOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodosLoaded) {
            if (state.todos.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Aucune tâche pour le moment',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Appuyez sur + pour ajouter une tâche',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                context.read<TodoBloc>().add(GetTodosEvent());
              },
              child: ListView.builder(
                itemCount: state.todos.length,
                itemBuilder: (context, index) {
                  return TodoCard(todo: state.todos[index]);
                },
              ),
            );
          } else if (state is TodoError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TodoBloc>().add(GetTodosEvent());
                    },
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('État inconnu'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        tooltip: 'Ajouter une tâche',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle tâche'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Titre *',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                context.read<TodoBloc>().add(
                      AddTodoEvent(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                      ),
                    );
                Navigator.of(context).pop();
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
```

_Explication :_

- Un `IconButton` est ajouté à l'AppBar de `TodoListPage`.
- L'icône du bouton change en fonction du thème actuel (`Icons.light_mode` pour le thème sombre, `Icons.dark_mode` pour le thème clair).
- Lorsque le bouton est pressé, `Provider.of<ThemeProvider>(context, listen: false).toggleTheme()` est appelé pour basculer le thème. `listen: false` est utilisé car nous ne voulons pas reconstruire le widget `TodoListPage` lorsque le thème change, mais plutôt déclencher une action sur le `ThemeProvider`.
