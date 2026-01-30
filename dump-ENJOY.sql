DROP TABLE IF EXISTS Restaurant CASCADE;
DROP TABLE IF EXISTS Carte_de_restaurant CASCADE;
DROP TABLE IF EXISTS Plat CASCADE;
DROP TABLE IF EXISTS Commande  CASCADE;
DROP TABLE IF EXISTS Client CASCADE;
DROP TABLE IF EXISTS Livreur CASCADE;
DROP TABLE IF EXISTS CB CASCADE;
DROP TABLE IF EXISTS Ville CASCADE;
DROP TABLE IF EXISTS Jours CASCADE;
DROP TABLE IF EXISTS Frais_specifiques CASCADE;
DROP TABLE IF EXISTS Horaires_exceptionnels CASCADE;
DROP TABLE IF EXISTS Evaluent CASCADE;
DROP TABLE IF EXISTS Constitue CASCADE;
DROP TABLE IF EXISTS Contient CASCADE;
DROP TABLE IF EXISTS Travaille  CASCADE;
DROP TABLE IF EXISTS OuvertFerme CASCADE;
DROP TABLE IF EXISTS Posseder CASCADE;
-- Restaurant

-- Carte_de_restaurant (Menu)
CREATE TABLE Carte_de_restaurant (
    idCarte INT PRIMARY KEY
);


-- Table for Ville 
CREATE TABLE Ville (
    code_postal VARCHAR(5) PRIMARY KEY,
    nom VARCHAR(255) NOT NULL
);
-- Restaurant
CREATE TABLE Restaurant (
    idRestaurant INT PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    adresse VARCHAR(255) NOT NULL UNIQUE,
    mot_cle VARCHAR(255),
    idCarte INT NOT NULL,
    code_postal VARCHAR(5) NOT NULL,
    FOREIGN KEY (idCarte) REFERENCES Carte_de_restaurant(idCarte),
    FOREIGN KEY (code_postal) REFERENCES Ville(code_postal)
);



-- Table POUR Plat
CREATE TABLE Plat (
    idPlat INT PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    prix DECIMAL(10, 2) CHECK (prix >= 0) NOT NULL,
    Descriptions TEXT
);

-- Table for Livreur (Delivery Person)
CREATE TABLE Livreur (
    matricule INT PRIMARY KEY UNIQUE,
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255) NOT NULL,
    tel_prof VARCHAR(20) NOT NULL  UNIQUE,
    mdp VARCHAR(255) NOT NULL
);
-- Table pour Client
CREATE TABLE Client (
    idClient SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255) NOT NULL,
    num_tel VARCHAR(15) UNIQUE,
    mdp VARCHAR(255) NOT NULL UNIQUE,
    points_de_fidelite INT DEFAULT 0,
    idParrain INT,
    matricule INT UNIQUE,
    code_postal VARCHAR(5) NOT NULL,
    FOREIGN KEY (idParrain) REFERENCES Client(idClient),
    FOREIGN KEY (code_postal) REFERENCES Ville(code_postal),
    FOREIGN KEY (matricule) REFERENCES Livreur(matricule)
);



-- Table pour Commande
CREATE TABLE Commande (
    idCommande SERIAL PRIMARY KEY,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    statut VARCHAR(50) NOT NULL,
    montant DECIMAL(10, 2) CHECK (montant >= 0) NOT NULL,
    localisation VARCHAR(255) NOT NULL,
    matricule INT NOT NULL,
    idRestaurant INT NOT NULL,
    idClient INT NOT NULL,
    FOREIGN KEY (idRestaurant) REFERENCES Restaurant(idRestaurant),
    FOREIGN KEY (idClient) REFERENCES Client(idClient),
    FOREIGN KEY (matricule) REFERENCES Livreur(matricule)
);


-- Table CB (Carte bancaire du client)
CREATE TABLE CB (
    idCB INT PRIMARY KEY,
    mdp VARCHAR(255) NOT NULL,
    date_exp DATE NOT NULL,
    cryptogramme INT NOT NULL,
    idClient INT NOT NULL,
    FOREIGN KEY (idClient) REFERENCES Client(idClient)
);


-- Table for Jours de semaine pour bien mentionnée l'état d'ouverture des restos
CREATE TABLE Jours (
    idS INT PRIMARY KEY,
    lundi BOOLEAN NOT NULL DEFAULT FALSE,
    mardi BOOLEAN NOT NULL DEFAULT FALSE,
    mercredi BOOLEAN NOT NULL DEFAULT FALSE,
    jeudi BOOLEAN NOT NULL DEFAULT FALSE,
    vendredi BOOLEAN NOT NULL DEFAULT FALSE,
    samedi BOOLEAN NOT NULL DEFAULT FALSE,
    dimanche BOOLEAN NOT NULL DEFAULT FALSE
);

-- Table de Frais_specifiques 
CREATE TABLE Frais_specifiques (
    idFrais INT PRIMARY KEY,
    motif VARCHAR(255) NOT NULL,
    frais DECIMAL(10, 2) CHECK (frais >= 0) NOT NULL
);

-- Table pour Horaires_exceptionnels (Exceptional Hours)
CREATE TABLE Horaires_exceptionnels (
    idHoraire INT PRIMARY KEY,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    motif VARCHAR(255),
    idRestaurant INT NOT NULL,
    FOREIGN KEY (idRestaurant) REFERENCES Restaurant(idRestaurant)
);

-- Table pour Evaluent (évaluation du client pour les restaurants)
CREATE TABLE Evaluent (
    idRestaurant INT NOT NULL,
    idClient INT NOT NULL,
    note INT CHECK (note >= 1 AND note <= 5) NOT NULL,
    commentaire TEXT,
    PRIMARY KEY (idRestaurant, idClient),
    FOREIGN KEY (idRestaurant) REFERENCES Restaurant(idRestaurant),
    FOREIGN KEY (idClient) REFERENCES Client(idClient)
);

-- Table pour Constitue (une carte est constituée des plats, relation entre Carte et Plat)
CREATE TABLE Constitue (
    idCarte INT NOT NULL,
    idPlat INT NOT NULL,
    PRIMARY KEY (idCarte, idPlat),
    FOREIGN KEY (idCarte) REFERENCES Carte_de_restaurant(idCarte),
    FOREIGN KEY (idPlat) REFERENCES Plat(idPlat)
);
-- Table pour Contient (une commande contient un ou plusieurs plats, relation entre Commande et Plat)
CREATE TABLE Contient (
    idPlat INT NOT NULL,
    idCommande INT NOT NULL,
    quantite INT CHECK (quantite > 0) NOT NULL,
    PRIMARY KEY (idPlat, idCommande),
    FOREIGN KEY (idPlat) REFERENCES Plat(idPlat),
    FOREIGN KEY (idCommande) REFERENCES Commande(idCommande)
);

-- Table pour Travaille (un livreur travaille dans plusieurs villes, relation entre Livreur et Ville)
CREATE TABLE Travaille (
    matricule INT NOT NULL,
    code_postal VARCHAR(5) NOT NULL,
    PRIMARY KEY (matricule, code_postal),
    FOREIGN KEY (matricule) REFERENCES Livreur(matricule),
    FOREIGN KEY (code_postal) REFERENCES Ville(code_postal)
);

-- Table pour Ouvert/Fermé (les horaires quotidiens du Restaurant)
CREATE TABLE OuvertFerme (
    idRestaurant INT NOT NULL,
    idS INT NOT NULL,
    heure_ouverture TIME NOT NULL,
    heure_fermeture TIME NOT NULL,
    PRIMARY KEY (idRestaurant, idS),
    FOREIGN KEY (idRestaurant) REFERENCES Restaurant(idRestaurant),
    FOREIGN KEY (idS) REFERENCES Jours(idS)
);

-- Table pour Posséder (relation entre Restaurant et Frais)
CREATE TABLE Posseder (
    idRestaurant INT NOT NULL,
    idFrais INT NOT NULL,
    PRIMARY KEY (idRestaurant, idFrais),
    FOREIGN KEY (idRestaurant) REFERENCES Restaurant(idRestaurant),
    FOREIGN KEY (idFrais) REFERENCES Frais_specifiques(idFrais)
);



INSERT INTO Ville (code_postal, nom) VALUES
('75001', 'Paris'),
('69002', 'Lyon'),
('13001', 'Marseille'),
('33000', 'Bordeaux'),
('59000', 'Lille'),
('75006', 'Paris'),
('75002', 'Paris'),
('75003', 'Paris'),
('75004', 'Paris'),
('75005', 'Paris'),
('75007', 'Paris'),
('75008', 'Paris'),
('75009', 'Paris'),
('75010', 'Paris'),
('75011', 'Paris'),
('75012', 'Paris'),
('75013', 'Paris'),
('75014', 'Paris'),
('75015', 'Paris'),
('75016', 'Paris'),
('75017', 'Paris'),
('75018', 'Paris'),
('75019', 'Paris'),
('75020', 'Paris'),
('77000', 'Melun'),
('77100', 'Meaux'),
('77200', 'Torcy'),
('77300', 'Fontainebleau'),
('77400', 'Lagny-sur-Marne'),
('77120', 'Coulommiers'),
('77130', 'Montereau-Fault-Yonne'),
('77140', 'Nemours'),
('77150', 'Lesigny'),
('77160', 'Provins'),
('77170', 'Brie-Comte-Robert'),
('77210', 'Avon'),
('77230', 'Dammartin-en-Goële'),
('77240', 'Cesson'),
('77250', 'Moret-Loing-et-Orvanne'),
('77310', 'Saint-Fargeau-Ponthierry'),
('77320', 'La Ferté-Gaucher'),
('77330', 'Ozoir-la-Ferrière'),
('77340', 'Pontault-Combault'),
('77350', 'Le Mée-sur-Seine'),
('77380', 'Combs-la-Ville'),
('77410', 'Claye-Souilly'),
('77420', 'Champs-sur-Marne'),
('77430', 'Champagne-sur-Seine'),
('77500', 'Chelles'),
('77540', 'Rozay-en-Brie'),
('77580', 'Crécy-la-Chapelle'),
('77600', 'Bussy-Saint-Georges'),
('77610', 'Fontenay-Trésigny'),
('77680', 'Roissy-en-Brie'),
('77700', 'Serris'),
('77860', 'Quincy-Voisins'),
('77950', 'Rubelles'),
('78000', 'Versailles'),
('78100', 'Saint-Germain-en-Laye'),
('78200', 'Mantes-la-Jolie'),
('78300', 'Poissy'),
('78400', 'Chatou'),
('91000', 'Évry-Courcouronnes'),
('91100', 'Corbeil-Essonnes'),
('91200', 'Athis-Mons'),
('91300', 'Massy'),
('91400', 'Orsay'),
('92000', 'Nanterre'),
('92100', 'Boulogne-Billancourt'),
('92200', 'Neuilly-sur-Seine'),
('92300', 'Levallois-Perret'),
('92400', 'Courbevoie'),
('93000', 'Bobigny'),
('93100', 'Montreuil'),
('93200', 'Saint-Denis'),
('93300', 'Aubervilliers'),
('93400', 'Saint-Ouen-sur-Seine'),
('94000', 'Créteil'),
('94100', 'Saint-Maur-des-Fossés'),
('94200', 'Ivry-sur-Seine'),
('94300', 'Vincennes'),
('94400', 'Vitry-sur-Seine'),
('95000', 'Cergy'),
('95100', 'Argenteuil'),
('95200', 'Sarcelles'),
('95300', 'Pontoise'),
('95400', 'Villiers-le-Bel')
;

INSERT INTO Carte_de_restaurant (idCarte) VALUES
(1),
(2),
(3),
(4),
(5),
(6),
(7);


INSERT INTO Restaurant (idRestaurant, nom, adresse, mot_cle, idCarte, code_postal) VALUES
(1, 'NUMEDIA', '12 Rue de la Paix, 75002 Paris', 'algerian food', 1, '75001'),
(2, 'Pizzeria Napoli', '45 Avenue de la République, 69002 Lyon', 'pizza', 2, '69002'),
(3, 'Sushi Shop', '78 Boulevard de la Liberté, 13001 Marseille', 'sushi', 3, '13001'),
(4, 'Burger Factory', '23 Rue de Bordeaux, 33000 Bordeaux', 'burger', 4, '33000'),
(5, 'Vegan Corner', '56 Rue des Fleurs, 59000 Lille', 'vegancorner', 5, '59000'),
(6, 'Café de Flore', '172 Boulevard Saint-Germain, 75006 Paris', 'cafe', 6, '75006'),  
(7, 'Le Relais de l’Entrecôte', '15 Rue Marbeuf, 75008 Paris', 'viande', 7, '75006');


ALTER TABLE Plat ADD COLUMN photo_url VARCHAR(255);
INSERT INTO Plat (idPlat, nom, prix, descriptions) VALUES
(1, 'Couscous au viande', 15.50, 'Plat traditionnel algerien avec de la viande et légume.'),
(2, 'Pizza Margherita', 9.00, 'Pizza classique avec tomate, mozzarella et basilic.'),
(3, 'Sushi California Roll', 11.00, 'Rouleau de sushi avec avocat et crabe.'),
(4, 'Burger Classique', 12.555, 'Burger avec viande de boeuf, fromage et légumes frais.'),
(5, 'Tiramisu', 6.00, 'Dessert italien à base de café et mascarpone.'),
(6, 'Salade Niçoise', 10.00, 'Salade avec thon, olives et légumes frais.'),
(7, 'Pâtes Primavera', 13.00, 'Pâtes avec légumes de saison sautés.'),
(8, 'Wrap Végétalien', 8.00, 'Wrap aux légumes grillés et sauce tahini.'), 
(9, 'frites omlette', 4.00, 'Frites croustillantes faites maison.'),
(10, 'Crème Brûlée', 5.50, 'Dessert classique français avec une croûte caramélisée.'),
(11, 'Ramen au Poulet', 12.00, 'Soupe de nouilles avec poulet et légumes.'),
(12, 'Pavé de Saumon', 16.00, 'Saumon grillé servi avec légumes de saison.'),
(13, 'Chili Végétalien', 10.50, 'Chili épicé à base de haricots et légumes.'),
(14, 'Gâteau au Chocolat', 6.50, 'Gâteau riche au chocolat noir.'),
(15, 'tadjine zitoune', 9.50, 'plat traditionnel algerien aux olives verts.'),
(16, 'Soupe à l’Oignon', 7.00, 'Soupe classique avec fromage gratiné.'),
(17, 'Tacos au Poulet', 9.00, 'Tacos avec poulet mariné et salsa.'),
(18, 'Smoothie aux Fruits', 5.00,'lait froid mixer avec des fruits naturelles '),
(19, 'chamia', 5.00,' Aliments sucrés algérien oriental (kalb el louz) traduit en anglais coeur d’amande  ')
;
UPDATE Plat SET photo_url = 'static/plats/couscous_au_viande.jpg' WHERE idPlat = 1;
UPDATE Plat SET photo_url = 'static/plats/tiramisu.jpg' WHERE idPlat = 5;
UPDATE Plat SET photo_url = 'static/plats/tadjine_zitoune.jpg' WHERE idPlat = 15;
UPDATE Plat SET photo_url = 'static/plats/frites_omlette.webp' WHERE idPlat = 9;
UPDATE Plat SET photo_url = 'static/plats/sushi.webp' WHERE idPlat = 3;
UPDATE Plat SET photo_url = 'static/plats/chamia.webp' WHERE idPlat = 19;
UPDATE Plat SET photo_url = 'static/plats/pizza.webp' WHERE idPlat = 2;
UPDATE Plat SET photo_url = 'static/plats/burgger.webp' WHERE idPlat = 4;
UPDATE Plat SET photo_url = 'static/plats/crème.webp' WHERE idPlat = 10;
UPDATE Plat SET photo_url = 'static/plats/gateau.webp' WHERE idPlat = 14;
UPDATE Plat SET photo_url = 'static/plats/tacos.webp' WHERE idPlat = 17;



INSERT INTO Livreur (matricule, nom, prenom, tel_prof, mdp) VALUES
(1, 'Lefevre', 'Anna', '0667890123', 'mdpLivreurAnna'),
(2, 'Brun', 'Marc', '0678901234', 'mdpLivreurMarc'),
(3, 'Martin', 'Jean', '0689012345', 'mdpLivreurJean'),
(4, 'Dupont', 'Marie', '0612345678', 'mdpLivreurMarie'),  
(5, 'lyly', 'Sophie', '0601451046', 'mdpLivreurSophie'),
(6, 'mazozi', 'Sophie', '0601036746', 'mdpLivreurayahie'),
(7, 'bellil', 'Sophie', '0646578201', 'mdpLivreurkjjhie'),
(8, 'benyahya', 'Sophie', '0745618401', 'mdpLivreurlyluie');


INSERT INTO Client ( email, nom, prenom, num_tel, mdp, points_de_fidelite, idParrain, matricule, code_postal) VALUES
( 'marie.dupont@gmail.com', 'Dupont', 'Marie', '0612345678', 'mdpMarie123', NULL, NULL, 1, '75001'),  -- point de fidélite sera egal a zero grace a default 0
( 'jean.martin@yahoo.fr', 'Martin', 'Jean', '0623456789', 'mdpJean456', 25, 1, 2, '69002'),
( 'luc.durand@hotmail.com', 'Durand', 'Luc', '0634567890', 'mdpLuc789', 5, 2, 3, '13001'),
( 'sophie.roux@orange.fr', 'Roux', 'Sophie', '0645678901', 'mdpSophie101', 0, 1, 4, '69002'),  
( 'pierre.moreau@free.fr', 'Moreau', 'Pierre', '0656789012', 'mdpPierre202', 20, 2, 5, '59000'),
( 'anna.lefevre@gmail.com', 'Lefevre', 'Anna', '0667890123', 'mdpAnna303', 0, NULL, 6, '75001'),
( 'marc.brun@wanadoo.fr', 'Brun', 'Marc', '0678901234', 'mdpMarc404', 0, NULL, 7, '69002'),
( 'elisabeth.martinez@gmail.com', 'Martinez', 'Elisabeth', '0689012345', 'mdpElisabeth505', 0, 5, 8, '13001');






INSERT INTO Commande (date, statut, montant, localisation, matricule, idRestaurant, idClient) VALUES
(CURRENT_DATE, 'Livrée', 45.00, '75001', 1, 1, 1),
(CURRENT_DATE, 'En cours', 30.00, '69002', 2, 2, 2),
(CURRENT_DATE, 'Annulée', 25.00, '13001', 8, 3, 3),
(CURRENT_DATE, 'Livrée', 50.00, '33000', 3, 4, 4),
(CURRENT_DATE, 'En préparation', 40.00, '59000', 4, 5, 5),
(CURRENT_DATE, 'Livrée', 60.00, '75001', 5, 6, 6),
(CURRENT_DATE, 'En cours', 20.00, '69002', 4, 7, 7),
(CURRENT_DATE, 'Livrée', 35.00, '13001', 1, 7, 8);



INSERT INTO Contient (idPlat, idCommande, quantite) VALUES
(4, 4, 1),  -- 1 Burger Classique
(7, 5, 3),  
(8, 6, 2),  -- 2 Wrap Végétalien
(9, 7, 1),  -- 1 Frites Maison
(10, 8, 1);  -- 1 Crème Brûlée



INSERT INTO CB (idCB, mdp, date_exp, cryptogramme, idClient) VALUES
(1, 'cbMarie123', '2025-12-31', 123, 1),
(2, 'cbJean456', '2024-05-30', 456, 2),
(3, 'cbLuc789', '2023-11-15', 678, 3),
(4, 'cbSophie101', '2026-01-20', 912, 4),
(5, 'cbPierre202', '2025-08-30', 345, 5),
(6, 'cbAnna303', '2023-07-01', 678, 6),  -- Carte valide
(7, 'cbMarc404', '2025-12-31', 912, 7),  -- Carte expirée
(8, 'cbElisabeth505', '2024-10-30', 345, 8);  -- Carte d'un client parrainé


INSERT INTO Jours (idS, lundi, mardi, mercredi, jeudi, vendredi, samedi, dimanche) VALUES
(1, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE),  -- Restaurant ouvert tous les jours sauf dimanche
(2, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE),  -- Restaurant ouvert du lundi au vendredi
(3, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE),    -- Restaurant fermé le lundi
(4, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE),  -- Restaurant ouvert du lundi au jeudi
(5, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, FALSE),    -- Restaurant ouvert tous les jours sauf mercredi
(6, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE);  -- Restaurant complètement fermé


INSERT INTO Frais_specifiques (idFrais, motif, frais) VALUES
(1, 'Frais de livraison', 3.00),
(2, 'Frais de service', 1.50),
(3, 'Frais de conditionnement', 0.75),
(4, 'Frais de préparation spéciale', 4.00),  -- Frais pour des commandes spéciales
(5, 'Frais de livraison express', 8.00),  -- Frais pour livraison rapide
(6, 'Frais de livraison', 2);  


INSERT INTO Horaires_exceptionnels (idHoraire, date_debut, date_fin, motif, idRestaurant) VALUES
(1, '2023-12-24', '2023-12-25', 'Fermeture pour Noël', 1),
(2, '2023-07-14', '2023-07-14', 'Fermeture pour la fête nationale', 2),
(3, '2023-11-01', '2023-11-01', 'Fermeture pour la Toussaint', 3),
(4, '2023-10-31', '2023-10-31', 'Ouverture exceptionnelle pour Halloween', 4),  -- Ouverture spéciale
(5, '2023-12-31', '2024-01-01', 'Fermeture pour le Nouvel An', 5);  -- Fermeture pour le Nouvel An


INSERT INTO Evaluent (idRestaurant, idClient, note, commentaire) VALUES
(1, 1, 5, 'Excellent repas, très satisfait!'),
(1, 2, 4, 'Bon service, mais le plat était un peu trop salé.'),
(2, 2, 5, 'La meilleure pizza que j’ai jamais mangée!'),
(2, 3, 3, 'Correct, mais le service était lent.'),
(3, 3, 4, 'Sushis frais et délicieux, je reviendrai.'),
(4, 4, 5, 'Le burger était incroyable, je le recommande!'),
(5, 5, 2, 'Le plat était froid à l’arrivée.'),
(6, 6, 4, 'Ambiance agréable et bon café.'),
(7, 7, 5, 'Service rapide et plats savoureux.'),
(7, 8, 3 ,'service trop nulle mais les serveurs sont trop canon ');



INSERT INTO Constitue (idCarte, idPlat) VALUES
(1, 1),  -- Couscous dans la carte 1
(1, 5),  -- Tiramisu dans la carte 2
(2, 2),  -- Pizza Margherita dans la carte 2
(2, 6),  -- Salade Niçoise dans la carte 2
(3, 3),  -- Sushi California Roll dans la carte 3
(4, 4),  -- Burger Classique dans la carte 4
(5, 7),  -- Pâtes Primavera dans la carte 5
(6, 8),  -- Wrap Végétalien dans la carte 6
(1, 9),  -- Frites haumlette dans la carte 1
(2, 10), -- Crème Brûlée dans la carte 2
(3, 11), -- Ramen au Poulet dans la carte 3
(4, 12), -- Pavé de Saumon dans la carte 4
(5, 13), -- Chili Végétalien dans la carte 5
(6, 14), -- Gâteau au Chocolat dans la carte 6
(1, 15), -- tadjine zitoune dans la carte 1
(2, 16), -- Soupe à l’Oignon dans la carte 2
(3, 17), -- Tacos au Poulet dans la carte 3
(4, 18),-- Smoothie aux Fruits dans la carte 4
(1,19)-- kalb el louz dans la carte 1
; 



INSERT INTO Travaille (matricule, code_postal) VALUES
(1, '75001'),  -- Livreur Anna travaille à Paris
(1, '75006'),  -- Livreur Anna travaille aussi à Paris 75006
(2, '69002'),  -- Livreur Marc travaille à Lyon
(3, '13001'),  -- Livreur Jean travaille à Marseille
(4, '33000'),  -- Livreur Marie travaille à Bordeaux
(5, '59000');  -- Livreur Sophie travaille à Lille

INSERT INTO OuvertFerme (idRestaurant, idS, heure_ouverture, heure_fermeture) VALUES
(1, 1, '08:00:00', '22:00:00'),  -- Le Bistrot de Paris
(1, 2, '08:00:00', '22:00:00'),  -- Le Bistrot de Paris
(2, 1, '11:00:00', '23:00:00'),  -- Pizzeria Napoli
(2, 2, '11:00:00', '23:00:00'),  -- Pizzeria Napoli
(3, 3, '12:00:00', '22:00:00'),  -- Sushi Shop
(4, 4, '11:00:00', '23:00:00'),  -- Burger Factory
(5, 5, '10:00:00', '21:00:00'),  -- Vegan Corner
(6, 6, '09:00:00', '20:00:00');  -- Café de Flore


INSERT INTO Posseder (idRestaurant,idFrais ) VALUES
(1, 1),  
(2, 1),  
(3, 2), 
(4, 3), 
(5, 4),  
(6, 5),  
(7, 6),  
(5, 3);  






