# SmartRestoU

SmartRestoU est une application Flutter de restauration universitaire. Elle
permettra aux étudiants de consulter les menus, réserver un repas et suivre
leurs réservations. Un espace d'administration est prévu pour la gestion des
menus et des statistiques.

## Fonctionnalités

### Étudiant
- Créer un compte et se connecter.
- Consulter les menus et les filtrer par type ou régime alimentaire.
- Effectuer et consulter des réservations.
- Consulter les menus et réservations précédemment chargés lorsque l’application est hors connexion.

### Administrateur
- Ajouter et supprimer des menus.
- Consulter les statistiques des comptes, des menus et des réservations.
- Voir le nombre de réservations confirmées, terminées et annulées.

Les statistiques sont chargées depuis l’API. La consultation hors connexion utilise les données déjà enregistrées localement ; créer une réservation nécessite une connexion.



##Jalon 1



# Les Captures d'ecrans 

<img width="702" height="1600" alt="WhatsApp Image 2026-11-16 at 9 18 24 PM (1)" src="https://github.com/user-attachments/assets/c9ab0d3f-6b87-49af-a958-37fb5842bbc4" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-16 at 9 18 24 PM (2)" src="https://github.com/user-attachments/assets/79be7207-aba3-4cec-b300-4cc3a47800e5" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-16 at 9 18 24 PM (3)" src="https://github.com/user-attachments/assets/cb339759-2792-4cc8-bd96-0064a5628101" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-16 at 9 18 23 PM (4)" src="https://github.com/user-attachments/assets/ec6b98d4-fa3a-4898-86e3-7203720eeba0" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-16 at 9 18 23 PM (5)" src="https://github.com/user-attachments/assets/0a96ddf4-ed5f-464f-acd4-0e321d02fd9e" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-16 at 9 18 23 PM (6)" src="https://github.com/user-attachments/assets/608e76bd-14f9-43a1-ac86-48275903251e" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-16 at 9 18 24 PM" src="https://github.com/user-attachments/assets/b1c64e81-ee7e-4791-987a-59c8faf10072" />

# Le schéma de navigation 
  Menus → Filtrer par régime ou type → Liste des menus
  Menus → Détails d’un menu → Réserver une table
  Menus → Réserver → Formulaire de réservation
  Formulaire de réservation → Annuler → Menus
  Formulaire de réservation → Choisir date, heure et convives → Récapitulatif → Confirmer → Tableau de bord
  Tableau de bord → Réserver une table → Formulaire de réservation
  Tableau de bord → Voir tout → Historique
  Historique → Retour au tableau de bord → Tableau de bord

# Repartion du travail 

Mohamed Rayen cherni : Preparer Structure du projet ; filtres et détails des menus ; ajout de six menus de démonstration.

Dhaker ben Lamine : Écran de réservation ; tableau de bord ; écran d’historique et synchronisation avec les autres écrans.


# Journal IA

Dhaker ben lamine : https://claude.ai/share/98009013-8343-4ed5-b38c-d5bfd608265a

Mohamed Rayen Cherni : https://chatgpt.com/share/6afb81aa-3bac-83ea-a320-e1af30979d49




## Jalon 2 :


# Capture 


<img width="490" height="857" alt="Capture d&#39;écran 2026-11-23 212025" src="https://github.com/user-attachments/assets/e99a7278-9354-464e-b23f-6326456f92b2" />


<img width="540" height="852" alt="Capture d&#39;écran 2026-11-23 212054" src="https://github.com/user-attachments/assets/f138c540-178d-423b-8c1f-ab935bb7a555" />


# Le schéma de navigation 
Connexion → S'inscrire → Formulaire d'inscription → API /auth/signup → Compte étudiant créé → Connexion

Connexion → Saisir email et mot de passe → API /auth/login → Vérification des identifiants

API /auth/login → Identifiants incorrects → Message d'erreur → Connexion

API /auth/login → Connexion réussie → Enregistrer l'identifiant et le jeton si « Se souvenir de moi » est activé

Connexion réussie → Rôle étudiant → Menus → Réserver → Mon espace → Historique

# Répartition du Travail 

Dhaker Ben Lamine : intégration des menus Flutter avec l’API , écran de connexion et navigation selon le rôle.

Mohamed Rayen Cherni : préparation du serveur et schéma de base de données , routes d’authentification et de menus .


# Journal IA
Dhaker ben lamine : https://claude.ai/share/c1209763-694f-4c43-aac3-a94fd22ed23f







Application Finale :



## Architecture et API

- Application mobile : Flutter et Dart.
- Serveur : Node.js et Express.
- Base de données : PostgreSQL hébergée sur Neon.
- L’API échange des données au format JSON et utilise des jetons pour l’authentification.

Principales routes :
- `POST /auth/signup` et `POST /auth/login` : inscription et connexion.
- `GET /menus` : consultation des menus.
- `POST /menus` et `DELETE /menus/:id` : gestion des menus par l’administrateur.
- `GET /reservations` et `POST /reservations` : consultation et création des réservations.
- `GET /admin/statistics` : statistiques réservées à l’administrateur.


## Installation et lancement

### Serveur

Node.js 20 ou plus récent est nécessaire. Créer `server/.env` à partir de `server/.env.example`, puis renseigner `DATABASE_URL` et `JWT_SECRET`. Ne jamais publier ce fichier ni ses valeurs.

Depuis le dossier `server` :

```bash
npm install
npm run db:migrate
npm run dev


## Répartition du travail 

Mohamed Rayen Cherni : structure du projet, filtres et détails des menus, menus de démonstration, préparation du serveur et routes d’authentification et des menus.
Dhaker Ben Lamine : écran de réservation, tableau de bord, historique, intégration de l’API dans Flutter et navigation selon le rôle.


# Capture


<img width="702" height="1600" alt="WhatsApp Image 2026-11-30 at 10 47 45 PM (1)" src="https://github.com/user-attachments/assets/06b1b554-039a-4b85-8516-05004d7835ef" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-30 at 10 47 45 PM (2)" src="https://github.com/user-attachments/assets/4c00fd0c-448e-4982-b83c-c6e15dd34156" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-30 at 10 47 45 PM" src="https://github.com/user-attachments/assets/6f55b2a8-beda-4c99-81f5-647c9c6a956b" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-30 at 10 47 46 PM" src="https://github.com/user-attachments/assets/9b7110d7-f48b-4b23-9aa5-3b6e31ce4ad1" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-30 at 10 47 46 PM (1)" src="https://github.com/user-attachments/assets/3bd42e75-18b6-421e-8339-3482346eded8" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-30 at 10 47 46 PM (2)" src="https://github.com/user-attachments/assets/65b866cb-455e-41b1-8b4d-0c70a495246a" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-30 at 10 47 46 PM (3)" src="https://github.com/user-attachments/assets/2485ed00-b4de-4dea-b31a-c03ae793eef8" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-30 at 10 47 46 PM (4)" src="https://github.com/user-attachments/assets/2ed97e93-9d2b-4c04-913f-5422ff79a498" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-30 at 10 47 46 PM (5)" src="https://github.com/user-attachments/assets/8077f2c4-b064-406f-9884-1df85f62ef41" />


<img width="720" height="1640" alt="WhatsApp Image 2026-11-30 at 10 47 47 PM" src="https://github.com/user-attachments/assets/3359811a-ad0a-4136-97a1-ea63fb4cb4ba" />


<img width="702" height="1600" alt="WhatsApp Image 2026-11-30 at 10 47 45 PM (3)" src="https://github.com/user-attachments/assets/d5778367-e856-44e5-9aaa-676036b53045" />




# Journal AI
Dhaker ben lamine : https://claude.ai/share/2c9346f8-a190-4fdc-a224-d569a97a4eab
Mohamed Rayen cherni : https://claude.ai/share/afdc3975-ff35-48b2-98be-39764e4efb21

