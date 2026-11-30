# SmartRestoU

SmartRestoU est une application Flutter de restauration universitaire. Elle
permettra aux étudiants de consulter les menus, réserver un repas et suivre
leurs réservations. Un espace d'administration est prévu pour la gestion des
menus et des statistiques.

## Persistance des données

Neon/PostgreSQL est la source de données principale :

- `app_users` conserve les comptes créés à l'inscription ;
- `menus` conserve les menus créés ou supprimés par l'administration ;
- `reservations` conserve la date, le nombre de convives et le restaurant,
  associés au compte étudiant authentifié.

L'application garde également une copie locale des menus et des réservations
pour les consulter hors connexion. Les créations et modifications nécessitent
une connexion au serveur et sont écrites dans Neon. Le jeton de session « Se
souvenir de moi » reste local à l'appareil.

L'espace administrateur affiche aussi les statistiques en direct de Neon :
comptes utilisateurs, menus disponibles et réservations par statut.

Après avoir configuré `server/.env` avec l'URL de connexion Neon, appliquer le
schéma et démarrer l'API depuis le dossier `server` :

```powershell
npm install
npm run db:migrate
npm run dev
```

Puis, depuis la racine du projet, lancer l'application Flutter :

```powershell
flutter pub get
flutter run
```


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

