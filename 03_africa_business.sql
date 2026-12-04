CREATE DATABASE IF NOT EXISTS africa_business
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE africa_business;

CREATE TABLE service (
  service_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE employe (
  employe_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  identifiant VARCHAR(40) NOT NULL UNIQUE,
  nom VARCHAR(80) NOT NULL,
  prenoms VARCHAR(120) NOT NULL,
  adresse VARCHAR(255),
  telephone VARCHAR(30),
  fonction VARCHAR(100) NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_employe_service FOREIGN KEY (service_id) REFERENCES service(service_id)
) ENGINE=InnoDB;

CREATE TABLE client (
  client_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code_client VARCHAR(30) NOT NULL UNIQUE,
  nom VARCHAR(120) NOT NULL,
  telephone VARCHAR(30),
  courriel VARCHAR(190),
  adresse VARCHAR(255),
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  cree_le DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE fournisseur (
  fournisseur_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(150) NOT NULL,
  telephone VARCHAR(30),
  courriel VARCHAR(190),
  adresse VARCHAR(255),
  actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE categorie (
  categorie_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE produit (
  produit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  reference VARCHAR(50) NOT NULL UNIQUE,
  nom VARCHAR(150) NOT NULL,
  categorie_id BIGINT UNSIGNED NOT NULL,
  prix_achat DECIMAL(13,2) NOT NULL DEFAULT 0,
  prix_vente DECIMAL(13,2) NOT NULL,
  seuil_reapprovisionnement INT UNSIGNED NOT NULL DEFAULT 0,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_produit_prix CHECK (prix_achat >= 0 AND prix_vente >= 0),
  CONSTRAINT fk_produit_categorie FOREIGN KEY (categorie_id) REFERENCES categorie(categorie_id),
  INDEX ix_produit_nom (nom)
) ENGINE=InnoDB;

CREATE TABLE commande_fournisseur (
  commande_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fournisseur_id BIGINT UNSIGNED NOT NULL,
  employe_id BIGINT UNSIGNED NOT NULL,
  date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('BROUILLON','VALIDEE','PARTIELLE','RECUE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
  CONSTRAINT fk_commande_fournisseur FOREIGN KEY (fournisseur_id) REFERENCES fournisseur(fournisseur_id),
  CONSTRAINT fk_commande_employe FOREIGN KEY (employe_id) REFERENCES employe(employe_id),
  INDEX ix_commande_date (date_commande)
) ENGINE=InnoDB;

CREATE TABLE ligne_commande_fournisseur (
  commande_id BIGINT UNSIGNED NOT NULL,
  produit_id BIGINT UNSIGNED NOT NULL,
  quantite_commandee INT UNSIGNED NOT NULL,
  quantite_recue INT UNSIGNED NOT NULL DEFAULT 0,
  prix_unitaire DECIMAL(13,2) NOT NULL,
  PRIMARY KEY (commande_id, produit_id),
  CONSTRAINT chk_lcf_quantite CHECK (quantite_commandee > 0 AND quantite_recue <= quantite_commandee),
  CONSTRAINT chk_lcf_prix CHECK (prix_unitaire >= 0),
  CONSTRAINT fk_lcf_commande FOREIGN KEY (commande_id) REFERENCES commande_fournisseur(commande_id),
  CONSTRAINT fk_lcf_produit FOREIGN KEY (produit_id) REFERENCES produit(produit_id)
) ENGINE=InnoDB;

CREATE TABLE vente (
  vente_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero_vente VARCHAR(40) NOT NULL UNIQUE,
  client_id BIGINT UNSIGNED NOT NULL,
  commercial_id BIGINT UNSIGNED NOT NULL,
  date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('BROUILLON','VALIDEE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
  CONSTRAINT fk_vente_client FOREIGN KEY (client_id) REFERENCES client(client_id),
  CONSTRAINT fk_vente_commercial FOREIGN KEY (commercial_id) REFERENCES employe(employe_id),
  INDEX ix_vente_date_statut (date_vente, statut),
  INDEX ix_vente_commercial (commercial_id, statut)
) ENGINE=InnoDB;

CREATE TABLE ligne_vente (
  vente_id BIGINT UNSIGNED NOT NULL,
  produit_id BIGINT UNSIGNED NOT NULL,
  libelle_vendu VARCHAR(150) NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  prix_unitaire DECIMAL(13,2) NOT NULL,
  PRIMARY KEY (vente_id, produit_id),
  CONSTRAINT chk_ligne_vente_qte CHECK (quantite > 0),
  CONSTRAINT chk_ligne_vente_prix CHECK (prix_unitaire >= 0),
  CONSTRAINT fk_lv_vente FOREIGN KEY (vente_id) REFERENCES vente(vente_id),
  CONSTRAINT fk_lv_produit FOREIGN KEY (produit_id) REFERENCES produit(produit_id)
) ENGINE=InnoDB;

CREATE TABLE facture (
  facture_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero_facture VARCHAR(40) NOT NULL UNIQUE,
  vente_id BIGINT UNSIGNED NOT NULL UNIQUE,
  date_facture DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_facture_vente FOREIGN KEY (vente_id) REFERENCES vente(vente_id)
) ENGINE=InnoDB;

CREATE TABLE paiement (
  paiement_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  facture_id BIGINT UNSIGNED NOT NULL,
  date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant DECIMAL(13,2) NOT NULL,
  moyen ENUM('ESPECES','CARTE','VIREMENT','CHEQUE','AUTRE') NOT NULL DEFAULT 'AUTRE',
  reference_paiement VARCHAR(100),
  CONSTRAINT chk_paiement_montant CHECK (montant > 0),
  CONSTRAINT fk_paiement_facture FOREIGN KEY (facture_id) REFERENCES facture(facture_id),
  INDEX ix_paiement_date (date_paiement)
) ENGINE=InnoDB;

CREATE TABLE mouvement_stock (
  mouvement_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  produit_id BIGINT UNSIGNED NOT NULL,
  employe_id BIGINT UNSIGNED NOT NULL,
  commande_id BIGINT UNSIGNED,
  vente_id BIGINT UNSIGNED,
  date_mouvement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  type_mouvement ENUM('ENTREE','SORTIE','AJUSTEMENT_POSITIF','AJUSTEMENT_NEGATIF') NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  motif VARCHAR(160) NOT NULL,
  CONSTRAINT chk_mouvement_quantite CHECK (quantite > 0),
  CONSTRAINT fk_ms_produit FOREIGN KEY (produit_id) REFERENCES produit(produit_id),
  CONSTRAINT fk_ms_employe FOREIGN KEY (employe_id) REFERENCES employe(employe_id),
  CONSTRAINT fk_ms_commande FOREIGN KEY (commande_id) REFERENCES commande_fournisseur(commande_id),
  CONSTRAINT fk_ms_vente FOREIGN KEY (vente_id) REFERENCES vente(vente_id),
  INDEX ix_mouvement_produit_date (produit_id, date_mouvement)
) ENGINE=InnoDB;

CREATE OR REPLACE VIEW v_stock_disponible AS
SELECT p.produit_id, p.reference, p.nom,
       COALESCE(SUM(CASE
         WHEN m.type_mouvement IN ('ENTREE','AJUSTEMENT_POSITIF') THEN m.quantite
         WHEN m.type_mouvement IN ('SORTIE','AJUSTEMENT_NEGATIF') THEN -m.quantite
         ELSE 0 END), 0) AS quantite_disponible
FROM produit p
LEFT JOIN mouvement_stock m ON m.produit_id = p.produit_id
GROUP BY p.produit_id, p.reference, p.nom;

CREATE OR REPLACE VIEW v_situation_facture AS
SELECT f.facture_id, f.numero_facture, f.date_facture, f.vente_id,
       COALESCE(t.total_facture, 0) AS total_facture,
       COALESCE(p.total_paye, 0) AS total_paye,
       COALESCE(t.total_facture, 0) - COALESCE(p.total_paye, 0) AS solde,
       CASE
         WHEN COALESCE(p.total_paye, 0) = 0 THEN 'IMPAYEE'
         WHEN COALESCE(p.total_paye, 0) < COALESCE(t.total_facture, 0) THEN 'PARTIELLEMENT_PAYEE'
         ELSE 'SOLDEE'
       END AS statut_paiement
FROM facture f
JOIN vente v ON v.vente_id = f.vente_id AND v.statut = 'VALIDEE'
LEFT JOIN (
  SELECT vente_id, SUM(quantite * prix_unitaire) AS total_facture
  FROM ligne_vente GROUP BY vente_id
) t ON t.vente_id = f.vente_id
LEFT JOIN (
  SELECT facture_id, SUM(montant) AS total_paye
  FROM paiement GROUP BY facture_id
) p ON p.facture_id = f.facture_id;

CREATE ROLE IF NOT EXISTS 'role_direction', 'role_commercial', 'role_achats',
  'role_magasin', 'role_comptabilite', 'role_rh';

GRANT SELECT ON africa_business.* TO 'role_direction';
GRANT SELECT ON africa_business.client TO 'role_commercial';
GRANT INSERT, UPDATE ON africa_business.client TO 'role_commercial';
GRANT SELECT, INSERT, UPDATE ON africa_business.vente TO 'role_commercial';
GRANT SELECT, INSERT ON africa_business.ligne_vente TO 'role_commercial';
GRANT SELECT, INSERT ON africa_business.facture TO 'role_commercial';
GRANT SELECT ON africa_business.produit TO 'role_commercial';
GRANT SELECT ON africa_business.v_stock_disponible TO 'role_commercial';
GRANT SELECT ON africa_business.fournisseur TO 'role_achats';
GRANT SELECT, INSERT, UPDATE ON africa_business.commande_fournisseur TO 'role_achats';
GRANT SELECT, INSERT, UPDATE ON africa_business.ligne_commande_fournisseur TO 'role_achats';
GRANT SELECT ON africa_business.produit TO 'role_achats';
GRANT SELECT, INSERT ON africa_business.mouvement_stock TO 'role_achats';
GRANT SELECT, INSERT, UPDATE ON africa_business.produit TO 'role_magasin';
GRANT SELECT, INSERT ON africa_business.mouvement_stock TO 'role_magasin';
GRANT SELECT ON africa_business.v_stock_disponible TO 'role_magasin';
GRANT SELECT ON africa_business.vente TO 'role_magasin';
GRANT SELECT ON africa_business.ligne_vente TO 'role_magasin';
GRANT SELECT ON africa_business.facture TO 'role_comptabilite';
GRANT SELECT, INSERT ON africa_business.paiement TO 'role_comptabilite';
GRANT SELECT ON africa_business.v_situation_facture TO 'role_comptabilite';
GRANT SELECT ON africa_business.employe TO 'role_rh';
GRANT INSERT, UPDATE ON africa_business.employe TO 'role_rh';
GRANT SELECT, INSERT, UPDATE ON africa_business.service TO 'role_rh';

SELECT p.produit_id, p.reference, p.nom, SUM(l.quantite) AS unites_vendues
FROM produit p JOIN ligne_vente l ON l.produit_id = p.produit_id
JOIN vente v ON v.vente_id = l.vente_id AND v.statut = 'VALIDEE'
GROUP BY p.produit_id, p.reference, p.nom
ORDER BY unites_vendues DESC, p.nom
LIMIT 5;

SELECT c.client_id, c.code_client, c.nom, COUNT(v.vente_id) AS nombre_achats
FROM client c LEFT JOIN vente v ON v.client_id = c.client_id AND v.statut = 'VALIDEE'
GROUP BY c.client_id, c.code_client, c.nom
HAVING COUNT(v.vente_id) < 3
ORDER BY nombre_achats, c.nom;

SELECT e.employe_id, e.identifiant, e.nom, e.prenoms,
       COALESCE(SUM(l.quantite * l.prix_unitaire), 0) AS montant_total_ventes
FROM employe e LEFT JOIN vente v ON v.commercial_id = e.employe_id AND v.statut = 'VALIDEE'
LEFT JOIN ligne_vente l ON l.vente_id = v.vente_id
GROUP BY e.employe_id, e.identifiant, e.nom, e.prenoms
ORDER BY montant_total_ventes DESC;

SELECT fournisseur_id, nom, telephone, courriel, adresse
FROM fournisseur WHERE actif = TRUE ORDER BY nom;

SELECT p.produit_id, p.reference, p.nom
FROM produit p
WHERE NOT EXISTS (
  SELECT 1 FROM ligne_vente l JOIN vente v ON v.vente_id = l.vente_id
  WHERE l.produit_id = p.produit_id AND v.statut = 'VALIDEE'
)
ORDER BY p.nom;

SELECT facture_id, numero_facture, date_facture, vente_id,
       total_facture, total_paye, solde, statut_paiement
FROM v_situation_facture
WHERE solde > 0
ORDER BY date_facture;

SELECT COALESCE(SUM(montant), 0) AS montant_total_paiements_recus
FROM paiement;

SELECT v.vente_id, v.numero_vente, v.date_vente, c.nom AS client,
       SUM(l.quantite * l.prix_unitaire) AS montant_vente
FROM vente v JOIN client c ON c.client_id = v.client_id
JOIN ligne_vente l ON l.vente_id = v.vente_id
WHERE v.statut = 'VALIDEE'
  AND v.date_vente >= '2026-01-01 00:00:00'
  AND v.date_vente <  '2027-01-01 00:00:00'
GROUP BY v.vente_id, v.numero_vente, v.date_vente, c.nom
ORDER BY v.date_vente;

WITH totaux_clients AS (
  SELECT c.client_id, c.code_client, c.nom,
         SUM(l.quantite * l.prix_unitaire) AS montant_total_achats
  FROM client c JOIN vente v ON v.client_id = c.client_id AND v.statut = 'VALIDEE'
  JOIN ligne_vente l ON l.vente_id = v.vente_id
  GROUP BY c.client_id, c.code_client, c.nom
)
SELECT client_id, code_client, nom, montant_total_achats
FROM totaux_clients
WHERE montant_total_achats = (SELECT MAX(montant_total_achats) FROM totaux_clients);

SELECT e.employe_id, e.identifiant, e.nom, e.prenoms,
       COALESCE(SUM(l.quantite * l.prix_unitaire), 0) AS chiffre_affaires
FROM employe e LEFT JOIN vente v ON v.commercial_id = e.employe_id AND v.statut = 'VALIDEE'
LEFT JOIN ligne_vente l ON l.vente_id = v.vente_id
GROUP BY e.employe_id, e.identifiant, e.nom, e.prenoms
ORDER BY chiffre_affaires DESC;
