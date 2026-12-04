# AFRICA BUSINESS SARL - dossier de génie logiciel

**Étudiant :** ANAHAHOUNDE Amoussou Frédy  
**Établissement :** ENSGMM  
**Enseignant :** Dr CAPO-CHICHI Gilbert  
**Version :** 1.0, 4 décembre 2026

## Contenu

- `01_analyse_fonctionnelle.pdf` : analyse fonctionnelle, acteurs, règles, besoins, rapports, hypothèses et traçabilité par rapport à l’énoncé.
- `02_index_diagrammes_lucid.pdf` : index PDF des cartes Lucid, leurs descriptions et leurs liens directs.
- `03_africa_business.sql` : schéma MySQL, vues de stock et de solde facture, rôles et dix requêtes demandées.
- `04_prompt_maitre.txt` : prompt réutilisable intégrant les exigences de qualité et de livraison.
- `generer_documents.py` : source de génération des PDF.

## Diagrammes Lucid

Les diagrammes sont créés dans Lucidchart sous forme de documents éditables. Ils sont numérotés et regroupés par thème. Les liens ci-dessous ouvrent les documents Lucid éditables. Les diagrammes sont numérotés et décrits dans cet index ainsi que dans le PDF associé.

| No | Diagramme | Carte Lucid |
|---:|---|---|
| 1 | Cas d’utilisation | [Ouvrir et modifier](https://lucid.app/lucidchart/dfde883b-3c40-443b-89a4-4b0853e8a1e0/edit?invitationId=inv_f443cd45-3594-489e-8984-049e58cbcb2a&referringApp=chatgpt) |
| 2 | Classes | [Ouvrir et modifier](https://lucid.app/lucidchart/bd15849e-1ca8-46dd-bde8-36cb567ab38e/edit?invitationId=inv_152524a7-aabc-47c5-bd0e-0e08f79c12b0&referringApp=chatgpt) |
| 3 | Séquence de vente | [Ouvrir et modifier](https://lucid.app/lucidchart/e0cc2dda-2d4c-4369-afa9-31ca15807f16/edit?invitationId=inv_ac4d6106-38bf-4f49-b73a-46649382e066&referringApp=chatgpt) |
| 4 | Activité d’approvisionnement | [Ouvrir et modifier](https://lucid.app/lucidchart/06f07824-dbe1-4bbd-9beb-6841271d483c/edit?invitationId=inv_e8368652-005e-414f-93ef-4214719f9639&referringApp=chatgpt) |
| 5 | Activité d’enregistrement d’un paiement | [Ouvrir et modifier](https://lucid.app/lucidchart/73ee5dfe-9140-45fc-8e28-21bd17baf0ff/edit?invitationId=inv_79d11e5b-1e17-4dfb-b480-02e3de3ca464&referringApp=chatgpt) |
| 6 | Activité de commande fournisseur | [Ouvrir et modifier](https://lucid.app/lucidchart/86b2711c-0525-4625-a5ee-885a7e428af6/edit?invitationId=inv_25e1fca1-69d3-479e-b9dc-d98cdaa9031f&referringApp=chatgpt) |
| 7 | Composants | [Ouvrir et modifier](https://lucid.app/lucidchart/9d44137f-54b2-4d98-9bf1-ce3d512d0ed3/edit?invitationId=inv_7a5bc799-2f6b-480a-9cff-a72b297b8710&referringApp=chatgpt) |
| 8 | Déploiement | [Ouvrir et modifier](https://lucid.app/lucidchart/391ad959-2589-4549-a7cf-bd7edfea54ed/edit?invitationId=inv_07dd0b48-2d26-4ae5-bead-ec6b98a5a93f&referringApp=chatgpt) |
| 9 | MCD | [Ouvrir et modifier](https://lucid.app/lucidchart/10e7b804-6212-4961-ac16-af1c3ae76a6e/edit?invitationId=inv_5db1fe6f-9719-42e1-95d5-e73c66459bcd&referringApp=chatgpt) |
| 10 | MLD | [Ouvrir et modifier](https://lucid.app/lucidchart/3b7a5214-2ef9-47af-af1f-a2d6f76c0017/edit?invitationId=inv_f06bdc95-8576-465f-b169-6a65c0775d1f&referringApp=chatgpt) |
| 11 | MPD | [Ouvrir et modifier](https://lucid.app/lucidchart/58f0933b-e85d-4589-b121-3d30ed8ef0f3/edit?invitationId=inv_64c72647-0540-46c9-80ae-bf437f659c74&referringApp=chatgpt) |

Les liens de partage accordent la modification à toute personne qui les possède, conformément à la demande. Cette configuration permet aussi à un destinataire de changer le contenu. Transmettre les liens uniquement aux personnes auxquelles cet accès est souhaité.

## Déploiement SQL

Le script cible MySQL 8.0.16 ou ultérieur (contraintes `CHECK`, rôles et collations utf8mb4). Exécuter `03_africa_business.sql` avec un compte administrateur dans une base de test dédiée. Vérifier que les tables, vues et rôles sont créés avant toute utilisation.

Le script crée les rôles et leurs privilèges. Les comptes individuels ne sont volontairement pas créés avec des mots de passe de démonstration. Pour chaque personne, un administrateur doit créer un compte nominatif avec un secret fort transmis par un canal sûr, lui attribuer un seul rôle métier adapté, activer les rôles par défaut et imposer la rotation en cas de compromission. Exemple de procédure à adapter par l’administrateur :

```sql
CREATE USER 'nom_utilisateur'@'localhost' IDENTIFIED BY 'secret_fort_fourni_hors_du_script';
GRANT 'role_commercial' TO 'nom_utilisateur'@'localhost';
SET DEFAULT ROLE 'role_commercial' TO 'nom_utilisateur'@'localhost';
```

Ne pas conserver le secret d’exemple ci-dessus. Remplacer l’identifiant, choisir le rôle d’après le poste et fournir le secret par un gestionnaire de secrets. Pour la direction, `role_direction` donne une lecture générale; les autres rôles suivent le moindre privilège par fonction. Les accès des administrateurs de base doivent être gérés séparément.

## Sauvegarde et restauration d’essai

Exemple avec MySQL Shell ou `mysqldump`, à exécuter dans un environnement protégé. Saisir le mot de passe à l’invite; ne pas le placer dans la ligne de commande ni dans Git. La procédure sans option `--databases` permet de restaurer dans une base distincte tout en gardant la source intacte :

```bash
mysqldump --single-transaction --routines --triggers --events africa_business > sauvegarde_africa_business.sql
mysql -e "CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
mysql africa_business_test < sauvegarde_africa_business.sql
```

Le compte de restauration doit avoir les privilèges requis. Après restauration, vérifier le nombre de tables, les vues, les contraintes, un échantillon de lignes, les soldes de factures et l’exécution des dix requêtes. Archiver la sauvegarde chiffrée sur un support séparé avec une rétention décidée par la direction. La réussite de cette procédure doit être constatée sur un serveur de test; elle n’est pas présentée comme déjà exécutée.

## Définitions de gestion et limites

- « moins de 3 achats » est traduit par moins de trois ventes distinctes validées.
- « cinq produits les plus vendus » est classé par unités vendues.
- Le chiffre d’affaires correspond aux ventes validées; les paiements reçus sont un indicateur séparé.
- Toute vente validée donne une facture. Le stock est fondé sur les mouvements auditables.
- Les quantités reçues d’une commande ne sont pas en stock avant qu’une réception crée des mouvements d’entrée.
- Taxes, devise, retours, remises, RPO/RTO et règles de conservation ne sont pas définis par le sujet et restent à valider avant production.

## Vérifications effectuées

Le script a été importé avec succès dans Laragon/phpMyAdmin sur MySQL 8.4.3. La base principale contient 13 tables et 2 vues. Une sauvegarde SQL a ensuite été importée dans `africa_business_test`; la restauration a réussi et les mêmes 13 tables et 2 vues y ont été comptées.

Cette vérification confirme la création du schéma et la restauration. Les requêtes de rapport n’ont pas été évaluées sur des données métier, car aucune donnée de démonstration n’a été ajoutée. Les rôles SQL sont créés; les comptes nominatifs restent à créer selon la procédure ci-dessus.

Le script est conçu pour MySQL 8.0.16+. Les opérations transactionnelles de validation d’une vente (verrouillage du stock, ajout des lignes, facture, mouvements) sont une responsabilité de l’application et doivent être implémentées dans une transaction. Le script fournit le modèle de données et les états SQL; il ne constitue pas à lui seul l’application complète.
