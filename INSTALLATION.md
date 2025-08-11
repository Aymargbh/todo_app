# Guide d'Installation - Todo App Flutter Clean Architecture

Ce guide vous accompagne dans l'installation et la configuration de l'application Todo développée avec Flutter et la Clean Architecture.

## 📋 Prérequis

### Environnement de Développement

1. **Flutter SDK** (version 3.0 ou supérieure)
   - Téléchargez depuis [flutter.dev](https://flutter.dev/docs/get-started/install)
   - Ajoutez Flutter au PATH de votre système

2. **Dart SDK** (inclus avec Flutter)

3. **IDE recommandé**
   - Visual Studio Code avec l'extension Flutter
   - Android Studio avec le plugin Flutter
   - IntelliJ IDEA avec le plugin Flutter

4. **Outils de développement mobile**
   - **Android** : Android Studio + Android SDK
   - **iOS** : Xcode (macOS uniquement)

### Backend Django REST Framework

Votre backend Django doit être configuré et fonctionnel avec les endpoints suivants :

- `GET /api/todos/` - Liste des tâches
- `POST /api/todos/` - Créer une tâche
- `GET /api/todos/{id}/` - Détail d'une tâche
- `PUT /api/todos/{id}/` - Modifier une tâche
- `DELETE /api/todos/{id}/` - Supprimer une tâche

## 🚀 Installation

### Étape 1 : Vérification de l'environnement Flutter

```bash
flutter doctor
```

Assurez-vous que toutes les vérifications sont validées (✓).

### Étape 2 : Récupération du projet

Si vous avez reçu le projet sous forme d'archive, extrayez-le dans le répertoire de votre choix.

```bash
# Naviguez vers le dossier du projet
cd todo_app
```

### Étape 3 : Installation des dépendances

```bash
flutter pub get
```

Cette commande télécharge toutes les dépendances nécessaires définies dans `pubspec.yaml`.

### Étape 4 : Configuration du backend

1. **Ouvrez le fichier** `lib/features/todo/data/datasources/todo_remote_data_source.dart`

2. **Modifiez l'URL de base** selon votre configuration :

```dart
final String baseUrl = 'http://votre-serveur-django.com/api';
```

**Configurations courantes :**

- **Serveur local (développement)** : `http://localhost:8000/api`
- **Émulateur Android** : `http://10.0.2.2:8000/api`
- **Simulateur iOS** : `http://localhost:8000/api`
- **Appareil physique** : `http://[IP_DE_VOTRE_MACHINE]:8000/api`
- **Serveur distant** : `https://votre-domaine.com/api`

### Étape 5 : Configuration CORS (Backend Django)

Si vous testez avec un émulateur/appareil, configurez CORS dans votre backend Django :

1. **Installez django-cors-headers** :
```bash
pip install django-cors-headers
```

2. **Ajoutez dans settings.py** :
```python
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

# Pour la production, spécifiez les origines autorisées
# CORS_ALLOWED_ORIGINS = [
#     "http://localhost:3000",
#     "https://votre-domaine.com",
# ]
```

## 🔧 Lancement de l'Application

### Vérification de la compilation

```bash
flutter analyze
```

Cette commande vérifie la syntaxe et les erreurs potentielles.

### Lancement sur émulateur/simulateur

1. **Démarrez un émulateur Android ou un simulateur iOS**

2. **Vérifiez les appareils disponibles** :
```bash
flutter devices
```

3. **Lancez l'application** :
```bash
flutter run
```

### Lancement sur appareil physique

1. **Activez le mode développeur** sur votre appareil
2. **Activez le débogage USB** (Android) ou **faites confiance à votre ordinateur** (iOS)
3. **Connectez l'appareil** via USB
4. **Lancez l'application** :
```bash
flutter run
```

## 🧪 Tests

### Exécution des tests unitaires

```bash
flutter test
```

### Génération des mocks (si nécessaire)

Si vous modifiez les interfaces et devez régénérer les mocks pour les tests :

```bash
flutter packages pub run build_runner build
```

## 🔍 Dépannage

### Problèmes courants

#### 1. Erreur de connexion au backend

**Symptôme** : L'application affiche "Erreur de réseau"

**Solutions** :
- Vérifiez que votre backend Django est démarré
- Vérifiez l'URL dans `todo_remote_data_source.dart`
- Testez l'URL dans un navigateur : `http://votre-url/api/todos/`
- Vérifiez la configuration CORS

#### 2. Erreur de compilation Flutter

**Symptôme** : `flutter run` échoue

**Solutions** :
```bash
# Nettoyage du cache
flutter clean
flutter pub get

# Vérification de l'environnement
flutter doctor
```

#### 3. Problème de certificat HTTPS

**Symptôme** : Erreur de certificat SSL

**Solutions** :
- Utilisez HTTP en développement
- Configurez un certificat SSL valide pour la production
- Pour les tests, vous pouvez temporairement ignorer les certificats (non recommandé en production)

#### 4. Problème d'émulateur

**Symptôme** : L'émulateur ne démarre pas

**Solutions** :
```bash
# Listez les émulateurs disponibles
flutter emulators

# Lancez un émulateur spécifique
flutter emulators --launch <emulator_id>
```

### Logs de débogage

Pour obtenir plus d'informations sur les erreurs :

```bash
# Lancement avec logs détaillés
flutter run --verbose

# Logs en temps réel
flutter logs
```

## 📱 Configuration par Plateforme

### Android

1. **Permissions réseau** (déjà configurées dans le projet) :
   - `android/app/src/main/AndroidManifest.xml` contient `INTERNET` permission

2. **Configuration réseau** pour HTTP en développement :
   - Ajoutez `android:usesCleartextTraffic="true"` dans `AndroidManifest.xml` si nécessaire

### iOS

1. **Configuration réseau** pour HTTP en développement :
   - Modifiez `ios/Runner/Info.plist` pour autoriser les connexions HTTP

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 🚀 Déploiement

### Build de production

#### Android (APK)
```bash
flutter build apk --release
```

#### Android (App Bundle)
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

### Configuration de production

1. **Changez l'URL du backend** vers votre serveur de production
2. **Configurez CORS** pour votre domaine de production
3. **Utilisez HTTPS** en production
4. **Testez sur des appareils réels**

## 📞 Support

Si vous rencontrez des problèmes :

1. **Vérifiez la documentation Flutter** : [flutter.dev/docs](https://flutter.dev/docs)
2. **Consultez les logs** avec `flutter logs`
3. **Vérifiez les issues GitHub** du projet
4. **Testez avec un backend de test** pour isoler les problèmes

## 🔄 Mise à jour

Pour mettre à jour Flutter et les dépendances :

```bash
# Mise à jour de Flutter
flutter upgrade

# Mise à jour des dépendances
flutter pub upgrade
```

---

**Note** : Ce guide suppose que vous avez un backend Django REST Framework fonctionnel. Si ce n'est pas le cas, consultez la documentation Django REST Framework pour créer les endpoints nécessaires.

