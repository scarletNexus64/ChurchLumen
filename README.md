# Photizon Mobile 📱

[![Flutter](https://img.shields.io/badge/Flutter-3.38.5-blue.svg)](https://flutter.dev/)
[![GetX](https://img.shields.io/badge/GetX-4.6.6-purple.svg)](https://pub.dev/packages/get)
[![License](https://img.shields.io/badge/License-Private-red.svg)](LICENSE)

**Photizon Mobile** est l'application mobile Flutter pour la plateforme de gestion d'églises Photizon. Elle permet aux églises de gérer leur contenu, membres, dons, événements, chat en temps réel, témoignages, programmes et bien plus encore.

---

## 📋 Table des matières

- [À propos](#à-propos)
- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [Installation](#installation)
- [Configuration](#configuration)
- [Structure du projet](#structure-du-projet)
- [API Backend](#api-backend)
- [Développement](#développement)
- [GetX CLI](#getx-cli)
- [Déploiement](#déploiement)

---

## 🎯 À propos

Photizon Mobile est une application Flutter qui se connecte au backend Django REST (Photizon API) pour fournir une expérience mobile complète de gestion d'église.

### Technologies utilisées

- **Framework**: Flutter 3.38.5 (Dart 3.10.4)
- **State Management**: GetX 4.6.6
- **HTTP Client**: Dio 5.4.0
- **Stockage sécurisé**: flutter_secure_storage 9.0.0
- **Cache d'images**: cached_network_image 3.3.1
- **WebSocket**: web_socket_channel 2.4.0
- **Media**: video_player 2.8.2, just_audio 0.9.36
- **QR Code**: qr_flutter 4.1.0, mobile_scanner 3.5.5
- **UI**: google_fonts 6.1.0, shimmer 3.0.0

---

## ✨ Fonctionnalités

### MVP (Version 1.0)

#### 🔐 Authentification
- ✅ Connexion par OTP WhatsApp (sans mot de passe)
- ✅ Vérification OTP (6 chiffres)
- ✅ Gestion des tokens JWT (access + refresh)
- ✅ Refresh token automatique
- ✅ Stockage sécurisé des credentials

#### ⛪ Gestion d'Église
- [ ] Rejoindre une église par code numérique
- [ ] Créer une nouvelle église
- [ ] Voir les détails de l'église (infos, logo, description)
- [ ] Liste des membres de l'église
- [ ] Gestion des administrateurs (roles: OWNER, ADMIN, MODERATOR, PASTOR)
- [ ] Sous-églises (hiérarchie parent/enfant)
- [ ] Statistiques de l'église

#### 📚 Gestion de Contenu
- [ ] **Vidéos** - Streaming avec player intégré
- [ ] **Audio** - Streaming avec lecture en arrière-plan
- [ ] **Articles** - Lecture formatée avec images
- [ ] **Événements** - Avec billetterie intégrée
- [ ] **Livres** - Format numérique et physique
- [ ] **Posts** - Publications courtes
- [ ] Likes et commentaires
- [ ] Vues comptabilisées
- [ ] Contenu "Coming Soon" avec notifications
- [ ] Playlists de contenu

#### 🎫 Événements & Billetterie
- [ ] Liste des événements à venir
- [ ] Détails d'événement (date, lieu, capacité)
- [ ] Achat de billets par type (Classic, VIP, Premium)
- [ ] Panier d'achat
- [ ] Mes billets avec QR code
- [ ] Scan de billets (pour organisateurs)
- [ ] Système de réservation temporaire

#### 💰 Dons & Paiements
- [ ] Faire un don à l'église
- [ ] Sélection de catégorie (dîmes, offrandes, projets)
- [ ] Historique des dons personnels
- [ ] Intégration Mobile Money (MTN MOMO, Orange Money)
- [ ] Paiement par carte bancaire
- [ ] Reçus de dons
- [ ] Statistiques de dons (pour admins)

#### 💬 Chat en temps réel
- [ ] WebSocket pour communication instantanée
- [ ] Salles de discussion (CHURCH, OWNER, PASTOR, COMMISSION, PROGRAMME)
- [ ] Messages texte, images, audio
- [ ] Contrôle d'accès par rôle
- [ ] Historique des messages
- [ ] Notifications de nouveaux messages

#### 📢 Témoignages
- [ ] Soumettre un témoignage (TEXT ou AUDIO)
- [ ] Système de modération (PENDING → APPROVED/REJECTED)
- [ ] Voir les témoignages approuvés
- [ ] Likes sur témoignages
- [ ] Compteur de vues
- [ ] Mes témoignages

#### 📅 Programmes
- [ ] Liste des programmes de l'église
- [ ] Détails du programme (dates, description)
- [ ] Rejoindre/Quitter un programme
- [ ] Contenu du programme (vidéos, documents)
- [ ] Contenu d'introduction (avant démarrage)
- [ ] Notifications de nouveau contenu
- [ ] Chat de programme
- [ ] Statut du programme (DRAFT, PUBLISHED, ARCHIVED, CANCELLED)

#### 🏛️ Commissions (Ministères)
- [ ] Liste des commissions de l'église
- [ ] Rejoindre une commission
- [ ] Membres et rôles (MEMBER, LEADER, ASSISTANT)
- [ ] Activités de la commission
- [ ] Chat de commission

#### 👤 Profil & Paramètres
- [ ] Modifier le profil (nom, photo)
- [ ] Photo de profil (upload)
- [ ] Mes dons (historique complet)
- [ ] Mes billets achetés
- [ ] Mes témoignages soumis
- [ ] Mes commandes de livres
- [ ] Paramètres de l'application
- [ ] Thème (clair/sombre)
- [ ] Langue (FR/EN)
- [ ] Notifications (activer/désactiver)
- [ ] Déconnexion

#### 🔍 Découverte
- [ ] Feed personnalisé de contenu
- [ ] Tendances (Trending)
- [ ] Recommandations
- [ ] Recherche globale (contenu, églises)
- [ ] Filtres avancés

---

## 🏗️ Architecture

### Pattern GetX

Le projet suit l'architecture **GetX Pattern** (Clean Architecture simplifiée) :

```
lib/
├── app/
│   ├── data/                    # Couche de données
│   │   ├── models/              # Modèles de données (User, Church, Content, etc.)
│   │   ├── providers/           # Fournisseurs d'API (appels backend)
│   │   └── services/            # Services globaux
│   │       ├── api_service.dart       # HTTP Client (Dio + interceptors)
│   │       └── storage_service.dart   # Stockage sécurisé + Préférences
│   ├── modules/                 # Modules de fonctionnalités
│   │   ├── auth/                # Authentification (OTP)
│   │   │   ├── bindings/        # Dependency Injection
│   │   │   ├── controllers/     # Logique métier (AuthController)
│   │   │   └── views/           # UI (LoginView, VerifyOtpView)
│   │   ├── home/                # Écran principal avec bottom nav
│   │   ├── church/              # Gestion d'église
│   │   ├── content/             # Gestion de contenu
│   │   ├── profile/             # Profil utilisateur
│   │   ├── donations/           # Dons
│   │   ├── chat/                # Chat temps réel
│   │   ├── testimonies/         # Témoignages
│   │   ├── programmes/          # Programmes
│   │   ├── events/              # Événements & Billetterie
│   │   ├── videos/              # Lecteur vidéo
│   │   ├── audio/               # Lecteur audio
│   │   ├── articles/            # Lecteur d'articles
│   │   └── books/               # Commande de livres
│   ├── routes/                  # Configuration des routes
│   │   ├── app_pages.dart       # Définition des pages GetX
│   │   └── app_routes.dart      # Noms des routes (constantes)
│   └── core/                    # Cœur de l'application
│       ├── theme/               # Thème de l'app
│       │   └── app_theme.dart   # Light & Dark themes
│       ├── values/              # Constantes
│       │   ├── app_values.dart  # Valeurs (padding, radius, etc.)
│       │   ├── app_colors.dart  # Palette de couleurs
│       │   └── app_strings.dart # Strings (i18n future)
│       ├── utils/               # Utilitaires
│       │   └── app_config.dart  # Configuration (.env)
│       └── widgets/             # Widgets réutilisables
└── main.dart                    # Point d'entrée + Services init
```

### Principes architecturaux

1. **Séparation des préoccupations** : Chaque module est isolé
2. **State Management avec GetX** : Réactivité simple (.obs)
3. **Dependency Injection** : Services injectés via Get.put/Get.lazyPut
4. **Navigation déclarative** : Routes nommées dans app_pages.dart
5. **Lazy Loading** : Controllers créés à la demande via Bindings
6. **Services globaux** : API + Storage accessibles partout

---

## 🚀 Installation

### Prérequis

- **Flutter SDK** >= 3.38.5
- **Dart SDK** >= 3.10.4
- Android Studio / Xcode (pour émulateurs)
- VS Code ou Android Studio (IDE recommandé)
- Git

### Étapes d'installation

**1. Cloner le repository**
```bash
cd ~/Desktop/Developments/Personnals/
# Le projet est déjà dans photizon-mobile/
cd photizon-mobile
```

**2. Installer les dépendances**
```bash
flutter pub get
```

**3. Vérifier l'installation**
```bash
flutter doctor
```

**4. Configurer l'environnement**

Le fichier `.env` est déjà créé à la racine :

```env
# API Configuration
API_BASE_URL=http://localhost:8000
API_TIMEOUT=30000

# WebSocket Configuration
WS_BASE_URL=ws://localhost:8000

# App Configuration
APP_NAME=Photizon
APP_VERSION=1.0.0

# Debug Mode
DEBUG_MODE=true
```

Pour la **production**, modifiez :
```env
API_BASE_URL=https://api.photizon.com
WS_BASE_URL=wss://api.photizon.com
DEBUG_MODE=false
```

**5. Lancer l'application**

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web (pour tests)
flutter run -d chrome
```

---

## ⚙️ Configuration

### Configuration du Backend

Dans `.env`, l'URL du backend Django :

**Développement local :**
```env
API_BASE_URL=http://localhost:8000
WS_BASE_URL=ws://localhost:8000
```

**Backend déployé (Heroku/DigitalOcean) :**
```env
API_BASE_URL=https://photizon-api.herokuapp.com
WS_BASE_URL=wss://photizon-api.herokuapp.com
```

### Configuration Android

Dans `android/app/build.gradle` :

```gradle
android {
    defaultConfig {
        minSdkVersion 21          # Minimum Android 5.0
        targetSdkVersion 34        # Android 14
        versionCode 1
        versionName "1.0.0"
    }
}
```

### Configuration iOS

Dans `ios/Podfile` :

```ruby
platform :ios, '12.0'
```

### Permissions

**Android** (`android/app/src/main/AndroidManifest.xml`) :
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

**iOS** (`ios/Runner/Info.plist`) :
```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access for profile pictures</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access</string>
```

---

## 📁 Structure du projet

### Modules créés (MVP)

#### ✅ Module Auth (Authentification)
```
lib/app/modules/auth/
├── bindings/auth_binding.dart           # Injection AuthController
├── controllers/auth_controller.dart     # Logique OTP + Login
└── views/
    ├── login_view.dart                  # Écran de saisie téléphone
    └── verify_otp_view.dart             # Écran de vérification OTP
```

**Fonctionnalités :**
- Envoi OTP via API `/api/auth/send-otp/`
- Vérification OTP via `/api/auth/verify-otp/`
- Sauvegarde tokens JWT (access + refresh)
- Navigation automatique vers Home après login

#### ✅ Module Home (Navigation principale)
```
lib/app/modules/home/
├── bindings/home_binding.dart
├── controllers/home_controller.dart     # Gestion bottom nav (index)
└── views/home_view.dart                 # BottomNavigationBar (4 tabs)
```

**Tabs :**
1. Home - Feed de l'église
2. Content - Contenu (vidéos, audio, etc.)
3. Church - Informations de l'église
4. Profile - Profil utilisateur

#### ⏳ Modules à implémenter

Les stubs sont créés, à compléter :
- **Church** - Gestion d'église
- **Content** - Affichage du contenu
- **Profile** - Profil utilisateur
- **Donations** - Système de dons
- **Chat** - Chat temps réel (WebSocket)
- **Testimonies** - Témoignages
- **Programmes** - Programmes de l'église
- **Events** - Événements et billetterie
- **Videos/Audio** - Lecteurs média
- **Articles** - Lecteur d'articles
- **Books** - Commande de livres

---

## 🔌 API Backend

### Base URL

```
http://localhost:8000/api
```

### Authentification

Tous les endpoints protégés nécessitent un header :
```
Authorization: Bearer <access_token>
```

### Endpoints principaux

#### **Authentification**
```
POST /auth/send-otp/
  Body: { "phone_number": "+237XXXXXXXXX" }
  Response: { "message": "OTP sent" }

POST /auth/verify-otp/
  Body: { "phone_number": "+237XXXXXXXXX", "otp": "123456" }
  Response: {
    "access": "eyJ...",
    "refresh": "eyJ...",
    "user": { "id": "uuid", "name": "John", ... }
  }

POST /auth/refresh/
  Body: { "refresh": "eyJ..." }
  Response: { "access": "eyJ..." }
```

#### **Églises**
```
GET  /church/my/                            # Mes églises
POST /church/create/                        # Créer une église
POST /church/{church_code}/join/            # Rejoindre par code
GET  /church/{church_id}/                   # Détails église
GET  /church/{church_id}/members/           # Liste membres
POST /church/{church_id}/admins/add/        # Ajouter admin
```

#### **Contenu**
```
GET  /contents/?church_id={id}&type={TYPE}  # Liste contenu
POST /contents/{church_id}/add/             # Créer contenu
GET  /contents/{content_id}/                # Détails contenu
PATCH /contents/{content_id}/update/        # Modifier contenu
DELETE /contents/{content_id}/delete/       # Supprimer contenu
POST /contents/{content_id}/toggle_like/    # Like/Unlike
POST /contents/{content_id}/view/           # Incrémenter vues
GET  /contents/{content_id}/comments/       # Liste commentaires
POST /contents/{content_id}/comments/add/   # Ajouter commentaire
```

#### **Dons**
```
POST /church/{church_id}/donate/            # Faire un don
GET  /my-donations/                         # Mes dons
GET  /church/{church_id}/donations/         # Dons de l'église (admin)
GET  /church/{church_id}/donation-stats/    # Statistiques dons
```

#### **Chat**
```
GET  /chat/church/{church_id}/rooms/        # Liste salles
POST /chat/church/{church_id}/rooms/create/ # Créer salle
GET  /chat/room/{room_id}/                  # Détails salle
GET  /chat/room/{room_id}/messages/         # Liste messages
POST /chat/room/{room_id}/messages/create/  # Envoyer message
WS   /ws/chat/{room_id}/                    # WebSocket temps réel
```

#### **Témoignages**
```
GET  /church/{church_id}/testimonies/       # Liste témoignages
POST /church/{church_id}/testimonies/create/ # Créer témoignage
GET  /church/{church_id}/testimonies/pending/ # En attente (admin)
POST /church/{church_id}/testimonies/{id}/approve/ # Approuver
POST /church/{church_id}/testimonies/{id}/reject/  # Rejeter
POST /church/{church_id}/testimonies/{id}/toggle-like/ # Like
```

#### **Programmes**
```
GET  /church/{church_id}/programmes/        # Liste programmes
POST /church/{church_id}/programmes/create/ # Créer programme
GET  /church/{church_id}/programmes/{id}/   # Détails programme
POST /church/{church_id}/programmes/{id}/join/ # Rejoindre
POST /church/{church_id}/programmes/{id}/leave/ # Quitter
GET  /church/{church_id}/programmes/{id}/content/ # Contenu programme
```

#### **Événements & Billetterie**
```
GET  /contents/{content_id}/ticket-types/   # Types de billets
POST /books/{book_id}/order/                # Commander billet/livre
GET  /books/orders/                         # Mes commandes
POST /books/orders/{order_id}/complete/     # Compléter commande (issuer billets)
```

Consultez le fichier d'analyse du backend pour la liste complète des 80+ endpoints.

---

## 🛠️ Développement

### Services globaux

#### **ApiService** (`lib/app/data/services/api_service.dart`)

Service HTTP avec Dio :

```dart
final api = Get.find<ApiService>();

// GET request
final response = await api.get('/contents/', queryParameters: {
  'church_id': churchId,
  'type': 'VIDEO',
});

// POST request
final response = await api.post('/church/$churchId/donate/', data: {
  'amount': 10000,
  'category_id': categoryId,
  'gateway': 'MOMO',
});

// Upload fichier
await api.upload('/contents/$churchId/add/', [filePath],
  data: {'title': 'Mon titre'},
  fileKey: 'file',
);

// Download
await api.download('/contents/$contentId/download/', savePath);
```

**Fonctionnalités :**
- Auto-inject du token JWT dans les headers
- Refresh automatique du token si 401
- Gestion des erreurs (timeout, network, etc.)
- Logs en mode DEBUG
- Intercepteurs Dio

#### **StorageService** (`lib/app/data/services/storage_service.dart`)

Stockage sécurisé + préférences :

```dart
final storage = Get.find<StorageService>();

// Tokens (sécurisé via flutter_secure_storage)
await storage.saveToken(accessToken);
String? token = await storage.getToken();
await storage.saveRefreshToken(refreshToken);

// User ID
await storage.saveUserId(userId);
String? userId = storage.getUserId();

// Current Church
await storage.saveCurrentChurchId(churchId);
String? churchId = storage.getCurrentChurchId();

// Préférences
await storage.saveLanguage('fr');
String lang = storage.getLanguage(); // default: 'fr'

await storage.saveThemeMode('dark');
String theme = storage.getThemeMode(); // default: 'light'

// Check auth
bool isAuth = await storage.isAuthenticated();

// Logout
await storage.clearAll();
```

#### **AppConfig** (`lib/app/core/utils/app_config.dart`)

Configuration depuis `.env` :

```dart
final config = AppConfig();

String apiUrl = config.apiBaseUrl;       // http://localhost:8000
String wsUrl = config.wsBaseUrl;         // ws://localhost:8000
int timeout = config.apiTimeout;          // 30000
bool debug = config.isDebugMode;          // true

// Helper methods
String url = config.getApiUrl('/contents/');  // http://localhost:8000/api/contents/
String ws = config.getWsUrl('/chat/room-1/'); // ws://localhost:8000/ws/chat/room-1/
```

### Créer un nouveau module

**Étape 1 : Créer les dossiers**
```bash
mkdir -p lib/app/modules/ma_feature/{bindings,controllers,views}
```

**Étape 2 : Créer le Controller**

`lib/app/modules/ma_feature/controllers/ma_feature_controller.dart` :

```dart
import 'package:get/get.dart';
import '../../../data/services/api_service.dart';

class MaFeatureController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  // Observables (réactifs)
  final isLoading = false.obs;
  final items = <Item>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;

      final response = await _api.get('/mon-endpoint/');

      if (response.statusCode == 200) {
        final data = response.data['results'] as List;
        items.value = data.map((e) => Item.fromJson(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Erreur', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
```

**Étape 3 : Créer le Binding**

`lib/app/modules/ma_feature/bindings/ma_feature_binding.dart` :

```dart
import 'package:get/get.dart';
import '../controllers/ma_feature_controller.dart';

class MaFeatureBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MaFeatureController>(() => MaFeatureController());
  }
}
```

**Étape 4 : Créer la Vue**

`lib/app/modules/ma_feature/views/ma_feature_view.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/ma_feature_controller.dart';

class MaFeatureView extends GetView<MaFeatureController> {
  const MaFeatureView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ma Feature')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: controller.items.length,
          itemBuilder: (context, index) {
            final item = controller.items[index];
            return ListTile(
              title: Text(item.title),
              subtitle: Text(item.description),
            );
          },
        );
      }),
    );
  }
}
```

**Étape 5 : Ajouter la route**

Dans `lib/app/routes/app_routes.dart` :
```dart
static const String maFeature = '/ma-feature';
```

Dans `lib/app/routes/app_pages.dart` :
```dart
import '../modules/ma_feature/views/ma_feature_view.dart';
import '../modules/ma_feature/bindings/ma_feature_binding.dart';

GetPage(
  name: AppRoutes.maFeature,
  page: () => const MaFeatureView(),
  binding: MaFeatureBinding(),
),
```

**Étape 6 : Naviguer vers la page**
```dart
Get.toNamed(AppRoutes.maFeature);
```

### Créer un modèle de données

`lib/app/data/models/church_model.dart` :

```dart
class ChurchModel {
  final String id;
  final String name;
  final String? description;
  final String? logoUrl;
  final int membersCount;
  final DateTime createdAt;

  ChurchModel({
    required this.id,
    required this.name,
    this.description,
    this.logoUrl,
    required this.membersCount,
    required this.createdAt,
  });

  factory ChurchModel.fromJson(Map<String, dynamic> json) {
    return ChurchModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      logoUrl: json['logo_url'],
      membersCount: json['members_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'logo_url': logoUrl,
      'members_count': membersCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
```

### WebSocket (Chat temps réel)

```dart
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class ChatController extends GetxController {
  late WebSocketChannel _channel;
  final messages = <ChatMessage>[].obs;

  @override
  void onInit() {
    super.onInit();
    _connectWebSocket();
  }

  void _connectWebSocket() {
    final wsUrl = AppConfig().getWsUrl('/chat/$roomId/');
    final token = Get.find<StorageService>().getToken();

    _channel = WebSocketChannel.connect(
      Uri.parse('$wsUrl?token=$token'),
    );

    // Écouter les messages
    _channel.stream.listen(
      (data) {
        final message = ChatMessage.fromJson(jsonDecode(data));
        messages.add(message);
      },
      onError: (error) {
        print('WebSocket Error: $error');
      },
    );
  }

  void sendMessage(String text) {
    _channel.sink.add(jsonEncode({
      'message': text,
      'type': 'chat_message',
    }));
  }

  @override
  void onClose() {
    _channel.sink.close();
    super.onClose();
  }
}
```

---

## 🧰 GetX CLI

Pour générer rapidement des modules avec GetX CLI :

### Installation
```bash
flutter pub global activate get_cli
```

### Commandes principales

```bash
# Créer un module complet (binding + controller + view)
get create page:donations

# Créer seulement un controller
get create controller:donation on donations

# Créer seulement une view
get create view:donation_history on donations

# Créer un provider (API calls)
get create provider:donation on donations

# Créer un modèle avec JSON
get generate model on donations with assets/models/donation.json
```

### Exemple pratique

```bash
# Créer le module donations
get create page:donations

# Résultat :
# lib/app/modules/donations/
#   ├── bindings/donations_binding.dart
#   ├── controllers/donations_controller.dart
#   └── views/donations_view.dart
```

---

## 📦 Déploiement

### Android (APK / AAB)

**1. Configurer la clé de signature**

Générer la clé :
```bash
keytool -genkey -v -keystore ~/photizon-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias photizon
```

Créer `android/key.properties` :
```properties
storePassword=VotreMotDePasse
keyPassword=VotreMotDePasse
keyAlias=photizon
storeFile=/Users/you/photizon-release-key.jks
```

**2. Configurer `android/app/build.gradle`**

Ajouter avant `android {}` :
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```

Dans `android {}` :
```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
        storePassword keystoreProperties['storePassword']
    }
}
buildTypes {
    release {
        signingConfig signingConfigs.release
        minifyEnabled true
        shrinkResources true
    }
}
```

**3. Build**

APK (pour tests) :
```bash
flutter build apk --release
# Fichier : build/app/outputs/flutter-apk/app-release.apk
```

App Bundle (pour Play Store) :
```bash
flutter build appbundle --release
# Fichier : build/app/outputs/bundle/release/app-release.aab
```

**4. Upload sur Google Play Store**

Via [Play Console](https://play.google.com/console/)

### iOS (IPA)

**1. Configurer Xcode**
- Ouvrir `ios/Runner.xcworkspace` dans Xcode
- Signer avec votre compte Apple Developer
- Configurer l'App ID et les certificats

**2. Build**
```bash
flutter build ipa --release
# Fichier : build/ios/ipa/photizon_mobile.ipa
```

**3. Upload sur App Store Connect**
- Via Xcode Organizer ou Transporter

### Web

```bash
flutter build web --release
# Fichier : build/web/
```

Déployer sur :
- **Firebase Hosting** : `firebase deploy`
- **Netlify** : Glisser-déposer `build/web/`
- **GitHub Pages** : Commit dans `gh-pages` branch

---

## 📚 Ressources utiles

### Documentation officielle
- [Flutter Docs](https://docs.flutter.dev/)
- [GetX Documentation](https://pub.dev/packages/get)
- [Dio Package](https://pub.dev/packages/dio)
- [Photizon Backend API Documentation](../photizon-backend/README.md)

### Tutoriels vidéo
- [GetX State Management](https://www.youtube.com/results?search_query=getx+flutter+tutorial)
- [Flutter & Django REST API](https://www.youtube.com/results?search_query=flutter+django+rest)
- [WebSocket in Flutter](https://www.youtube.com/results?search_query=websocket+flutter)

### Packages recommandés (déjà installés)
- `get` - State management, routing, dependencies
- `dio` - HTTP client with interceptors
- `flutter_secure_storage` - Secure token storage
- `cached_network_image` - Image caching
- `video_player` - Video playback
- `just_audio` - Audio playback with background support
- `qr_flutter` - Generate QR codes
- `mobile_scanner` - Scan QR codes
- `google_fonts` - Custom fonts
- `shimmer` - Loading skeleton effect

---

## 🤝 Contributing

### Code Style
- Suivre les [Dart Style Guidelines](https://dart.dev/guides/language/effective-dart/style)
- Utiliser `flutter format .` avant chaque commit
- Ajouter des commentaires pour les logiques complexes
- Nommer les variables de manière explicite

### Git Flow
1. Créer une branche : `git checkout -b feature/ma-fonctionnalite`
2. Commit : `git commit -m "feat: ajouter système de dons"`
3. Push : `git push origin feature/ma-fonctionnalite`
4. Créer une Pull Request

### Tests (à implémenter)
```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter drive --target=test_driver/app.dart

# Coverage
flutter test --coverage
```

---

## 📞 Support

Pour toute question :
- **Email** : support@photizon.com
- **Documentation** : [docs.photizon.com](https://docs.photizon.com)
- **Issues** : GitHub Issues

---

## 📄 License

© 2026 Photizon. Tous droits réservés. Projet privé.

---

**Made with ❤️ by the Photizon Team**
