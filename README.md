# Todo App - Clean Architecture avec Flutter

Une application de gestion de tâches (Todo) développée avec Flutter en suivant les principes de la Clean Architecture, intégrée avec un backend Django REST Framework.

## 🏗️ Architecture

Cette application suit les principes de la **Clean Architecture** de Robert C. Martin, organisée en trois couches principales :

### 📱 Couche Presentation
- **BLoC Pattern** pour la gestion d'état
- **Widgets** réutilisables et modulaires
- **Pages** pour l'interface utilisateur

### 🔧 Couche Domain
- **Entités** : Modèles métier purs
- **Use Cases** : Logique métier de l'application
- **Repositories** : Interfaces abstraites

### 💾 Couche Data
- **Models** : Modèles de données avec sérialisation JSON
- **Data Sources** : Communication avec l'API REST
- **Repository Implementations** : Implémentations concrètes

## 🚀 Fonctionnalités

- ✅ Affichage de la liste des tâches
- ➕ Ajout de nouvelles tâches
- ✏️ Modification des tâches existantes
- 🗑️ Suppression des tâches
- ☑️ Basculement du statut (complété/non complété)
- 🔄 Actualisation des données
- 🎨 Interface utilisateur moderne avec Material Design 3

## 📋 Prérequis

- Flutter SDK (version 3.0 ou supérieure)
- Dart SDK
- Un backend Django REST Framework fonctionnel
- Un émulateur Android/iOS ou un appareil physique

## 🛠️ Installation

1. **Cloner le projet** (si applicable) ou utiliser le code fourni

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Configurer l'URL du backend**
   
   Modifiez l'URL dans `lib/features/todo/data/datasources/todo_remote_data_source.dart` :
   ```dart
   final String baseUrl = 'http://votre-serveur-django.com/api';
   ```
   
   Pour les tests locaux :
   - Émulateur Android : `http://10.0.2.2:8000/api`
   - Simulateur iOS : `http://localhost:8000/api`
   - Appareil physique : `http://[IP_DE_VOTRE_MACHINE]:8000/api`

4. **Lancer l'application**
   ```bash
   flutter run
   ```

## 🧪 Tests

### Exécuter tous les tests
```bash
flutter test
```

### Générer les mocks (si nécessaire)
```bash
flutter packages pub run build_runner build
```

### Structure des tests
- **Tests unitaires** : Couches Domain et Data
- **Tests de widgets** : Couche Presentation
- **Tests d'intégration** : Flux complets

## 📁 Structure du Projet

```
lib/
├── core/
│   ├── error/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   └── usecases/
│       └── usecase.dart
├── features/
│   └── todo/
│       ├── data/
│       │   ├── datasources/
│       │   ├── models/
│       │   └── repositories/
│       ├── domain/
│       │   ├── entities/
│       │   ├── repositories/
│       │   └── usecases/
│       └── presentation/
│           ├── bloc/
│           ├── pages/
│           └── widgets/
├── injection_container/
│   └── injection_container.dart
└── main.dart
```

## 🔧 Configuration du Backend Django

Votre API Django doit exposer les endpoints suivants :

- `GET /api/todos/` - Liste des tâches
- `POST /api/todos/` - Créer une tâche
- `GET /api/todos/{id}/` - Détail d'une tâche
- `PUT /api/todos/{id}/` - Modifier une tâche
- `DELETE /api/todos/{id}/` - Supprimer une tâche

### Format JSON attendu
```json
{
  "id": 1,
  "title": "Titre de la tâche",
  "description": "Description optionnelle",
  "completed": false
}
```

### Configuration CORS (pour le développement)
```python
# settings.py
INSTALLED_APPS = [
    # ...
    'corsheaders',
]

MIDDLEWARE = [
    # ...
    'corsheaders.middleware.CorsMiddleware',
    # ...
]

CORS_ALLOW_ALL_ORIGINS = True  # Pour le développement uniquement
```

## 📦 Dépendances Principales

- `flutter_bloc` : Gestion d'état avec le pattern BLoC
- `equatable` : Comparaison d'objets simplifiée
- `dartz` : Programmation fonctionnelle (Either, Option)
- `get_it` : Injection de dépendances
- `http` : Requêtes HTTP

## 🎯 Principes Appliqués

### Clean Architecture
- **Séparation des responsabilités** : Chaque couche a un rôle spécifique
- **Inversion de dépendance** : Les couches externes dépendent des couches internes
- **Indépendance du framework** : La logique métier ne dépend pas de Flutter

### SOLID Principles
- **S**ingle Responsibility : Une classe, une responsabilité
- **O**pen/Closed : Ouvert à l'extension, fermé à la modification
- **L**iskov Substitution : Les sous-types doivent être substituables
- **I**nterface Segregation : Interfaces spécifiques plutôt que générales
- **D**ependency Inversion : Dépendre d'abstractions, pas de concrétions

### Patterns Utilisés
- **Repository Pattern** : Abstraction de l'accès aux données
- **BLoC Pattern** : Gestion d'état réactive
- **Dependency Injection** : Découplage des composants
- **Factory Pattern** : Création d'objets via GetIt

## 🚨 Gestion des Erreurs

L'application gère plusieurs types d'erreurs :

- **Erreurs réseau** : Connexion internet, timeout
- **Erreurs serveur** : 500, 502, 503
- **Erreurs client** : 400, 401, 403, 404
- **Erreurs de validation** : Données invalides
- **Erreurs inconnues** : Cas non prévus

## 🔄 État de l'Application

L'application utilise différents états BLoC :

- `TodoInitial` : État initial
- `TodoLoading` : Chargement en cours
- `TodosLoaded` : Liste des tâches chargée
- `TodoLoaded` : Tâche individuelle chargée
- `TodoOperationSuccess` : Opération réussie
- `TodoError` : Erreur survenue

## 📱 Interface Utilisateur

### Fonctionnalités UI
- **Liste des tâches** avec pull-to-refresh
- **Ajout de tâches** via dialog
- **Modification en place** des tâches
- **Suppression avec confirmation**
- **Basculement du statut** par checkbox
- **Messages de feedback** (SnackBar)
- **États de chargement** et d'erreur

### Design
- **Material Design 3** avec thème moderne
- **Interface responsive** pour différentes tailles d'écran
- **Animations fluides** et transitions naturelles
- **Accessibilité** prise en compte

## 🔍 Debugging

### Logs utiles
```dart
// Activer les logs HTTP (en développement)
import 'package:http/http.dart' as http;

// Dans TodoRemoteDataSourceImpl
print('Request: ${response.request}');
print('Response: ${response.statusCode} - ${response.body}');
```

### Outils de développement
- **Flutter Inspector** : Analyse de l'arbre des widgets
- **BLoC Observer** : Suivi des changements d'état
- **Network Inspector** : Analyse des requêtes HTTP

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 👨‍💻 Auteur

**Manus AI** - Implémentation de la Clean Architecture avec Flutter

## 🙏 Remerciements

- Robert C. Martin pour les principes de Clean Architecture
- L'équipe Flutter pour le framework
- La communauté open source pour les packages utilisés

---

Pour plus de détails sur l'implémentation, consultez le fichier `flutter_clean_architecture_guide.md` qui contient une explication complète de l'architecture et du code.



## 💡 Gestion des Thèmes (Clair et Sombre)

L'application supporte un mode clair et un mode sombre, permettant aux utilisateurs de choisir leur préférence visuelle. Le basculement se fait via un bouton dans l'AppBar de la liste des tâches.

### Comment ça marche ?

- **`ThemeProvider`** (`lib/core/theme/theme_provider.dart`) : Un `ChangeNotifier` qui gère l'état actuel du thème (`ThemeMode.light`, `ThemeMode.dark`, `ThemeMode.system`).
- **`AppThemes`** (`lib/core/theme/app_themes.dart`) : Définit les objets `ThemeData` pour les thèmes clair et sombre, incluant les couleurs, typographies et styles de composants.
- **Intégration dans `main.dart`** : Le `ThemeProvider` est injecté au niveau racine de l'application via `ChangeNotifierProvider` pour que l'ensemble de l'application puisse réagir aux changements de thème.
- **Basculement dans l'UI** : Un `IconButton` dans l'AppBar de `TodoListPage` permet de changer le thème. L'icône s'adapte automatiquement au thème actuel.

Cette implémentation assure une gestion centralisée et réactive des thèmes, en accord avec les principes de la Clean Architecture.


