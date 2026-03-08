
  1. Gestion des Églises

  - Création et gestion d'églises (avec système de codes uniques)
  - Églises mères et sous-églises (relations hiérarchiques)
  - Profils d'églises (logo, couleurs, réseaux sociaux, localisation)
  - Statuts d'approbation (PENDING, APPROVED, REJECTED)
  - Gestion des administrateurs (OWNER, ADMIN, MODERATOR, PASTOR)
  - Liste noire de membres (Deny system)
  - Métriques et statistiques

  2. Gestion des Utilisateurs

  - Authentification via OTP WhatsApp (pas de mot de passe)
  - Rôles: SADMIN (super admin) et USER
  - Profils utilisateurs (localisation, photo, contact)
  - Adhésion aux églises
  - Gestion des permissions

  3. Gestion de Contenu

  - Types de contenus:
    - Articles
    - Audio (enseignements, prédications)
    - Vidéos
    - Événements
    - Posts (courts)
    - Livres (physiques/numériques)
  - Fonctionnalités "Coming Soon" avec date de publication planifiée
  - Catégories, tags, playlists
  - Likes, commentaires, vues
  - Flux personnalisés et recommandations
  - Contenu trending (populaire)

  4. Événements & Billetterie

  - Gestion d'événements avec capacité
  - Système de billetterie avancé:
    - Vente de tickets
    - Tarifs par paliers (Classic, VIP, Premium)
    - Gestion du stock en temps réel
    - Réservations temporaires
    - Validation de tickets
    - Types de livraison (numérique/physique)

  5. Programmes

  - Programmes multi-jours pour les églises
  - Association de contenus aux programmes
  - Gestion des membres du programme
  - Vidéos et documents d'introduction
  - Statuts: DRAFT, PUBLISHED, ARCHIVED, CANCELLED
  - Notifications pour les membres
  - Chat dédié par programme

  6. Témoignages

  - Témoignages texte ou audio
  - Workflow d'approbation (PENDING, APPROVED, REJECTED)
  - Système de likes
  - Compteur de vues
  - Modération par les administrateurs

  7. Collaborations Entre Églises

  - Types: Partenariat, Partage de ressources, Ministère paternel
  - Workflow de validation
  - Gestion des dates de collaboration
  - Statistiques de collaboration

  8. Dons

  - Système de dons pour les églises
  - Catégories de dons
  - Moyens de paiement: Mobile Money, Orange Money, Carte bancaire, Cash
  - Tracking des transactions
  - Retrait des fonds (withdrawal system)
  - Statistiques de dons par église

  9. Commandes de Livres

  - Commande de livres physiques ou numériques
  - Gestion des adresses de livraison
  - Suivi des expéditions
  - Statistiques de ventes

  10. Commissions

  - Départements/commissions au sein des églises
  - Rôles: MEMBER, LEADER, ASSISTANT
  - Gestion des membres par commission
  - Association église-commission-utilisateur

  11. Chat en Temps Réel

  - Types de salons:
    - Tous les membres de l'église
    - Propriétaires uniquement
    - Pasteurs
    - Commission spécifique
    - Programme spécifique
    - Salon personnalisé
  - Messages texte, audio, images
  - WebSocket support via Django Channels

  12. Système d'Abonnement SaaS

  - Plans: FREE, STARTER, PRO, PREMIUM
  - Gestion des expirations
  - Activation/désactivation
  - Changement de plan
  - Renouvellement

  13. Notifications

  - Canaux: In-app, WhatsApp, Email
  - Types: OTP, Documents, Approbations, Infos, Erreurs, Succès
  - Notifications pour contenus "Coming Soon"
  - Notifications pour nouveaux contenus dans les programmes
  - Historique de notification

  14. Reçus (Receipts)

  - Génération de reçus pour les transactions
  - Lien avec les événements/contenus
  - Tracking par église

  15. Système de Paiement

  - Enregistrement unifié des paiements
  - Support multiple moyens: MOMO, OM, Carte, Cash
  - Statuts: PENDING, SUCCESS, FAILED, REFUNDED
  - Réconciliation administrative
  - Statistiques financières complètes

  ---
  📊 Statistiques & Métriques

  - Métriques globales des églises
  - Statistiques de contenu par église
  - Statistiques de dons et paiements
  - Statistiques de commandes de livres
  - Statistiques de témoignages
  - Statistiques de collaborations
  - Statistiques de programmes

  ---
  🔒 Sécurité & Authentification

  - JWT tokens (durée: 7 jours access, 30 jours refresh)
  - Authentification via WhatsApp OTP uniquement
  - Système de permissions granulaires
  - Protection contre la survente de tickets (transactions atomiques)
  - Validation des données

  ---
  📱 Intégrations Externes

  - WhatsApp API - OTP et notifications
  - AWS - Stockage de médias (URLs pour images, audios, vidéos)

  ---
  🏗️ Architecture

  - RESTful API avec pagination
  - WebSocket pour le temps réel
  - UUID comme clés primaires pour la sécurité
  - Indexes sur les requêtes fréquentes
  - Transactions atomiques pour les opérations critiques
  - Soft deletes avec SET_NULL
  - Metadata JSON pour la flexibilité

  ---
  📝 Points Techniques Notables

  - Support multi-langue (fr/en)
  - Système de slugs automatiques
  - Validation de capacité en temps réel
  - Gestion des conflits de code église
  - Feed algorithmique personnalisé
  - Système de "Coming Soon" avec planification