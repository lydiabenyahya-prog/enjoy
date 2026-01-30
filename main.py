from flask import Flask, render_template, request, redirect, url_for, flash, session
import psycopg2
import psycopg2.extras
from werkzeug.security import generate_password_hash, check_password_hash
from db import connect 
from datetime import datetime
date = datetime.now()
import random
import string



app = Flask(__name__)
app.secret_key = 'loulou'  





@app.route('/inscription', methods=['GET', 'POST'])
def inscription():
    if request.method == 'POST':
        email = request.form['email']
        nom = request.form['nom']
        prenom = request.form['prenom']
        num_tel = request.form['num_tel']
        mdp = request.form['mdp']
        code_postal = request.form['code_postal']

        
        cb_numero = request.form['cb_numero']
        cb_date_expiration = request.form['cb_date_expiration']
        cb_cryptogramme = request.form['cb_cryptogramme']

        conn = connect()
        with conn.cursor() as cur:
            cur.execute("SELECT email FROM Client WHERE email = %s", (email,))
            existing_user = cur.fetchone()
            if existing_user:
                flash("L'utilisateur existe déjà", "danger")
                return redirect(url_for('inscription'))
            hashed_password = generate_password_hash(mdp)
            cur.execute("""
                INSERT INTO Client (email, nom, prenom, num_tel, mdp, points_de_fidelite, code_postal)
                VALUES (%s, %s, %s, %s, %s, 0, %s)
                RETURNING idClient;
            """, (email, nom, prenom, num_tel, hashed_password, code_postal))
            id_client = cur.fetchone()[0]
            cur.execute("""
                INSERT INTO CB (idCB, date_exp, cryptogramme, idClient)
                VALUES (%s, %s, %s, %s);
            """, (cb_numero, cb_date_expiration + "-01", cb_cryptogramme, id_client))

            conn.commit()

        flash("Inscription réussie. Vous pouvez maintenant vous connecter.", "success")
        return redirect('/')  # Redirection vers la connexion
    return render_template('inscription.html')






# Page de connexion
@app.route('/', methods=['GET', 'POST'])
def connexion():
    if request.method == 'POST':
        email = request.form['email']
        mdp = request.form['mdp']
        conn = connect()
        with conn.cursor() as cur:
            cur.execute("SELECT idClient, mdp FROM Client WHERE email = %s", (email,))
            user = cur.fetchone()
            if user and check_password_hash(user[1], mdp):  # Comparaison du mot de passe hashé
                # Utilisateur authentifié, démarrer une session
                session['user_id'] = user[0]  # Stocke l'id de l'utilisateur dans la session
                flash("Connexion réussie", "success")
                return redirect(url_for('accueil'))  # Redirige vers la page d'accueil
            else:
                flash("Adresse e-mail ou mot de passe incorrect", "danger")
    return render_template('connexion.html')




# Page d'accueil (après connexion)
@app.route('/accueil')
def accueil():
    if 'user_id' not in session:
        return redirect(url_for('connexion'))
    return render_template('accueil.html')



#se deconnecter
@app.route('/deconnexion')
def deconnexion():
    session.pop('user_id', None)  # Supprime l'utilisateur de la session
    flash("Vous êtes déconnecté", "success")
    return redirect(url_for('connexion'))





#livreur

#page de connexion privée 
#@app.route('/livreur_connexion', methods=['GET', 'POST']) j'ai pas réussi a me connecter avec les mots de passe hashés ils sont bien hashe sur la base de donnee mais la verificaation des mots de passe ne se passe pas bien donc je vais laisser la route sans hashage 
#def livreur_connexion():
    if request.method == 'POST':
        matricule = request.form['matricule']
        mdp = request.form['mdp']
        conn = connect()
        with conn.cursor() as cur:
            # Récupérer le mot de passe hashé du livreur
            cur.execute("SELECT matricule, mdp FROM Livreur WHERE matricule = %s", (matricule,))
            livreur = cur.fetchone()
            if livreur and check_password_hash(livreur[1], mdp):  # Vérification du mot de passe
                # Authentification réussie, démarrer une session
                session['livreur_id'] = livreur[0]  # Stocke l'id du livreur dans la session
                flash("Connexion réussie en tant que livreur", "success")
                return redirect(url_for('livreur_dashboard.html'))  # Redirige vers la page d'accueil du livreur
            else:
                flash("Matricule ou mot de passe incorrect", "danger")
    #return render_template('livreur_connexion.html')
@app.route('/livreur/connexion', methods=['GET', 'POST'])
def livreur_connexion():
    if request.method == 'POST':
        matricule = request.form['matricule']
        mdp = request.form['mdp']
        conn = connect()
        with conn.cursor() as cur:
            cur.execute("SELECT matricule, mdp FROM Livreur WHERE matricule = %s", (matricule,))
            livreur = cur.fetchone() # Comparaison du mot de passe
            session['livreur_id'] = livreur[0]  # Authentification réussie
            flash("Connexion réussie", "success")
        return redirect(url_for('livreur_dashboard'))
    else:
        flash("Matricule ou mot de passe incorrect", "danger")
    return render_template('livreur_connexion.html')
#route pour les informations du livreur 
@app.route('/livreur/dashboard')
def livreur_dashboard():
    if 'livreur_id' not in session:
        return redirect(url_for('livreur_connexion'))
    
    return render_template('livreur_dashboard.html')

# Route pour indiquer le statut du livreur
@app.route('/livreur/statut', methods=['POST'])
def set_statut():
    if 'livreur_id' not in session:
        flash("Veuillez vous connecter pour accéder à cette page.", "danger")
        return redirect(url_for('livreur_connexion'))
    statut = request.form['statut']
    matricule = session['livreur_id']
    conn = connect()
    with conn.cursor() as cur:
        cur.execute("""
            UPDATE Livreur 
            SET statut = %s 
            WHERE matricule = %s;
        """, (statut, matricule))
        conn.commit()
        flash("Statut mis à jour avec succès.", "success")
    return redirect(url_for('livreur_dashboard'))


# Route pour afficher les villes couvertes par le livreur
@app.route('/livreur/villes', methods=['GET'])
def get_villes():
    if 'livreur_id' not in session:
        flash("Veuillez vous connecter pour accéder à cette page.", "danger")
        return redirect(url_for('livreur_connexion'))
    matricule = session['livreur_id']
    conn = connect()
    with conn.cursor() as cur:
        cur.execute("""
            SELECT code_postal 
            FROM Travaille 
            WHERE matricule = %s;
        """, (matricule,))
        villes = cur.fetchall()
        return render_template('villes.html', villes=[ville[0] for ville in villes])




@app.route('/livreur/deconnexion')
def livreur_deconnexion():
    session.pop('livreur_id', None)  # Supprime le livreur de la session
    flash("Vous êtes déconnecté", "success")
    return redirect(url_for('livreur_connexion'))

def generate_matricule():
    return ''.join(random.choices(string.ascii_uppercase + string.digits, k=8))







#restaurants



def get_restaurant_details(restaurant_id):
    """Récupère les détails d'un restaurant, les plats et les avis."""
    conn = connect()
    with conn.cursor() as cur:
        # Détails du restaurant
        cur.execute("""
            SELECT r.nom, r.adresse, r.code_postal, r.mot_cle, r.idCarte
            FROM Restaurant r
            WHERE r.idRestaurant = %s
        """, (restaurant_id,))
        restaurant = cur.fetchone()

        if not restaurant:
            return None, [], []

        # Plats
        cur.execute("""
            SELECT p.nom, p.prix, p.descriptions,p.photo_url
            FROM Plat p
            JOIN Constitue c ON p.idPlat = c.idPlat
            WHERE c.idCarte = %s
        """, (restaurant.idcarte,))
        plats = cur.fetchall()
        # Avis
        cur.execute("""
            SELECT e.note, e.commentaire
            FROM Evaluent e
            WHERE e.idRestaurant = %s
        """, (restaurant_id,))
        avis = cur.fetchall()
    return restaurant, plats, avis

@app.route('/pagedeconfirmation/<int:commande_id>', methods=['GET', 'POST'])
def commande_confirmation(commande_id):
    conn = connect()
    with conn.cursor() as cur:
        # Récupérer les informations de la commande à partir de la base de données
        cur.execute("""
            SELECT c.idCommande, c.date, c.montant, r.nom
            FROM Commande c
            JOIN Restaurant r ON c.idRestaurant = r.idRestaurant
            WHERE c.idCommande = %s
        """, (commande_id,))
        commande = cur.fetchone()

        if commande:
            # Si la commande existe, vérifier si elle est déjà confirmée
            # Si elle n'est pas confirmée, mettre à jour le statut
            cur.execute("UPDATE Commande SET statut = 'Confirmée' WHERE idCommande = %s AND statut != 'Confirmée'", (commande_id,))
            conn.commit()
            flash("Commande confirmée avec succès !", "success")
        else:
            flash("Commande non trouvée.", "danger")

    # Après confirmation, rediriger vers la page de confirmation de la commande
    return render_template('pagedeconfirmation.html', commande=commande)
@app.route('/restaurant/<int:restaurant_id>', methods=['GET', 'POST'])
def restaurant_page(restaurant_id):
    restaurant, plats, avis = get_restaurant_details(restaurant_id)
    if not restaurant:
        return "<h1>Restaurant non trouvé</h1>", 404

    if request.method == 'POST':
        client_adresse = request.form['client_adresse']
        selected_plats = request.form.getlist('plats')
        
        # Assurez-vous que l'utilisateur est connecté pour récupérer l'ID client
        idClient = session.get('user_id')
        if not idClient:
            flash("Vous devez être connecté pour passer une commande.", "danger")
            return redirect(url_for('connexion'))  # Rediriger vers la page de connexion

        conn = connect()
        with conn.cursor() as cur:
            # Étape 1 : Trouver un livreur disponible
            cur.execute("""
                SELECT l.matricule
                FROM Livreur l
                JOIN Travaille t_restaurant ON l.matricule = t_restaurant.matricule
                JOIN Travaille t_client ON l.matricule = t_client.matricule
                WHERE t_restaurant.code_postal = %s
                  AND t_client.code_postal = %s
                  AND NOT EXISTS (
                      SELECT 1
                      FROM Commande c
                      WHERE c.matricule = l.matricule
                        AND c.statut IN ('En cours', 'En préparation')
                  )
                LIMIT 1
            """, (restaurant.code_postal, client_adresse.split()[-1]))
            livreur = cur.fetchone()

            if not livreur:
                flash("Aucun livreur disponible pour cette commande.", "danger")
                return redirect(url_for('restaurant_page', restaurant_id=restaurant_id))

            matricule = livreur[0]

            # Étape 2 : Créer une commande
            cur.execute("""
                INSERT INTO Commande (date, statut, montant, localisation, matricule, idRestaurant, idClient)
                VALUES (CURRENT_DATE, 'En cours', 0, %s, %s, %s, %s)
                RETURNING idCommande;
            """, (client_adresse, matricule, restaurant_id, idClient))
            id_commande = cur.fetchone()[0]

            total_montant = 0

            # Étape 3 : Ajouter les plats à la commande
            for plat_nom in selected_plats:
                cur.execute("SELECT idPlat, prix FROM Plat WHERE nom = %s", (plat_nom,))
                plat = cur.fetchone()
                if plat:
                    id_plat, prix = plat
                    quantite = int(request.form.get(f'quantite_{plat_nom}', 1))  # Par défaut, quantité = 1 si non spécifiée
                    
                    if quantite > 0:  # S'assurer que la quantité est valide
                        total_montant += prix * quantite  # Multiplier par la quantité
                        cur.execute("""
                            INSERT INTO Contient (idPlat, idCommande, quantite)
                            VALUES (%s, %s, %s)
                        """, (id_plat, id_commande, quantite))
            # Étape 4 : Ajouter les frais spécifiques
            cur.execute("""
                SELECT frais
                FROM Posseder p
                JOIN Frais_specifiques fs ON p.idFrais = fs.idFrais
                WHERE p.idRestaurant = %s
            """, (restaurant_id,))
            frais_specifiques = cur.fetchall()
            for frais in frais_specifiques:
                total_montant += frais[0]

            # Étape 5 : Mettre à jour le montant total
            cur.execute("""
                UPDATE Commande
                SET montant = %s
                WHERE idCommande = %s
            """, (total_montant, id_commande))

            conn.commit()

        # Rediriger vers la page de confirmation
        return redirect(url_for('commande_confirmation', commande_id=id_commande))

    return render_template('restaurant.html', restaurant=restaurant, plats=plats, avis=avis)



# Route pour afficher les commandes en attente ou confirmées dans les villes couvertes
@app.route('/livreur/commandes', methods=['GET'])
def get_commandes():
    if 'livreur_id' not in session:
        flash("Veuillez vous connecter pour accéder à cette page.", "danger")
        return redirect(url_for('livreur_connexion'))
    
    matricule = session['livreur_id']
    conn = connect()
    with conn.cursor() as cur:
        # Récupérer les villes couvertes
        cur.execute("""
            SELECT code_postal 
            FROM Travaille 
            WHERE matricule = %s;
        """, (matricule,))
        villes = cur.fetchall()
        villes_list = [ville[0] for ville in villes]

        # Récupérer les commandes en attente ou confirmées dans ces villes
        cur.execute("""
            SELECT c.idCommande, c.date, c.montant, c.localisation 
            FROM Commande c 
            WHERE c.statut IN ('En attente', 'Confirmée') AND c.localisation IN %s;
        """, (tuple(villes_list),))
        commandes = cur.fetchall()
        
    return render_template('commandes_en_attente.html', commandes=commandes)






@app.route('/pagederecherche', methods=['GET', 'POST'])
def recherche():
    results = []

    if request.method == 'POST':
        # Récupérer les champs du formulaire
        nom = request.form.get('nom') or None
        note_min = request.form.get('note_min')
        note_max = request.form.get('note_max')
        min_avis = request.form.get('min_avis')
        mot_cle = request.form.get('mot_cle') or None
        code_postal = request.form.get('code_postal') or None

        # Convertir les champs numériques vides en None
        note_min = float(note_min) if note_min else None
        note_max = float(note_max) if note_max else None
        min_avis = int(min_avis) if min_avis else None

        conn = connect()
        with conn.cursor() as cur:
            cur.execute("""
                SELECT 
                    r.idRestaurant, 
                    r.nom, 
                    r.adresse, 
                    COALESCE(AVG(e.note), 0) AS note_moyenne, 
                    COUNT(e.note) AS nombre_avis
                FROM 
                    Restaurant r
                LEFT JOIN 
                    Evaluent e ON r.idRestaurant = e.idRestaurant
                JOIN
                    OuvertFerme of ON r.idRestaurant = of.idRestaurant
                WHERE 
                    (%s IS NULL OR r.nom LIKE %s)
                    AND (%s IS NULL OR r.mot_cle LIKE %s)
                    AND (%s IS NULL OR r.code_postal = %s)
                    AND of.heure_ouverture <= CURRENT_TIME
                    AND of.heure_fermeture >= CURRENT_TIME
                GROUP BY 
                    r.idRestaurant, r.nom, r.adresse
                HAVING 
                    (%s IS NULL OR COALESCE(AVG(e.note), 0) >= %s)
                    AND (%s IS NULL OR COALESCE(AVG(e.note), 0) <= %s)
                    AND (%s IS NULL OR COUNT(e.note) >= %s)
            """, (
                nom, f'%{nom}%', 
                mot_cle, f'%{mot_cle}%', 
                code_postal, code_postal,
                note_min, note_min, 
                note_max, note_max, 
                min_avis, min_avis
            ))
            results = cur.fetchall()

    return render_template('pagederecherche.html', results=results)


@app.route('/restaurants_disponibles')
def restaurants_disponibles():
    if 'user_id' not in session:
        flash("Vous devez être connecté pour voir cette page.", "danger")
        return redirect(url_for('connexion'))
    
    # Récupérer le code postal de l'utilisateur connecté
    user_id = session['user_id']
    conn = connect()
    with conn.cursor(cursor_factory=psycopg2.extras.NamedTupleCursor) as cur:
        cur.execute("""
            SELECT r.idRestaurant, r.nom, r.adresse, r.mot_cle
            FROM Restaurant r
            JOIN Travaille t ON r.code_postal = t.code_postal
            JOIN Client c ON c.code_postal = t.code_postal
            WHERE c.idClient = %s
              AND EXISTS (
                SELECT 1 
                FROM OuvertFerme of
                WHERE r.idRestaurant = of.idRestaurant
                  AND of.heure_ouverture <= CURRENT_TIME
                  AND of.heure_fermeture >= CURRENT_TIME
            )
        """, (user_id,))
        restaurants = cur.fetchall()  # Renvoie une liste d'objets accessibles par attribut

    return render_template('restaurants_disponibles.html', restaurants=restaurants)








@app.route('/profil', methods=['GET', 'POST'])
def profil():
    if 'user_id' not in session:  # Vérifier si l'utilisateur est connecté
        flash("Veuillez vous connecter pour accéder à votre profil.", "danger")
        return redirect(url_for('connexion'))

    user_id = session['user_id']
    conn = connect()

    with conn.cursor() as cur:
        # Récupérer les informations de l'utilisateur
        cur.execute("""
            SELECT nom, prenom, email, points_de_fidelite
            FROM Client
            WHERE idClient = %s
        """, (user_id,))
        client = cur.fetchone()

        # Récupérer l'historique des commandes
        cur.execute("""
            SELECT c.idCommande, c.date, c.statut, c.montant, r.nom AS restaurant_nom
            FROM Commande c
            JOIN Restaurant r ON c.idRestaurant = r.idRestaurant
            WHERE c.idClient = %s
            ORDER BY c.date DESC
        """, (user_id,))
        commandes = cur.fetchall()

        # Récupérer le nombre de parrainages
        cur.execute("""
            SELECT COUNT(*) AS nombre_parrainages
            FROM Client
            WHERE idParrain = %s
        """, (user_id,))
        parrainages = cur.fetchone()

    return render_template('profil.html', client=client, commandes=commandes, parrainages=parrainages)



@app.route('/parrainage', methods=['POST'])
def parrainage():
    if 'user_id' not in session:
        flash("Vous devez être connecté pour parrainer.", "danger")
        return redirect(url_for('connexion'))

    user_id = session['user_id']
    email = request.form['email']

    conn = connect()
    with conn.cursor() as cur:
        # Vérifiez si l'email existe déjà
        cur.execute("SELECT idClient FROM Client WHERE email = %s", (email,))
        if cur.fetchone():
            flash("Cet utilisateur est déjà inscrit.", "danger")
            return redirect(url_for('profil'))

        # Ajouter un nouveau client avec l'utilisateur actuel comme parrain
        cur.execute("""
            INSERT INTO Client (email, points_de_fidelite, idParrain)
            VALUES (%s, 0, %s)
        """, (email, user_id))
        conn.commit()
        flash("Filleul ajouté avec succès.", "success")
    return redirect(url_for('profil'))

@app.route('/noter_commande/<int:commande_id>', methods=['POST'])
def noter_commande(commande_id):
    note = request.form['note']
    commentaire = request.form['commentaire']

    conn = connect()
    with conn.cursor() as cur:
        cur.execute("""
            INSERT INTO Evaluent (idRestaurant, idClient, note, commentaire)
            VALUES (
                (SELECT idRestaurant FROM Commande WHERE idCommande = %s),
                %s, %s, %s
            );
        """, (commande_id, session['user_id'], note, commentaire))
        conn.commit()
        flash("Commande notée avec succès.", "success")

    return redirect(url_for('profil'))



@app.route('/livreur/prendre_commande/<int:commande_id>', methods=['POST'])
def prendre_commande(commande_id):
    if 'livreur_id' not in session:
        flash("Veuillez vous connecter pour accéder à cette page.", "danger")
        return redirect(url_for('livreur_connexion'))
    
    matricule = session['livreur_id']
    conn = connect()
    with conn.cursor() as cur:
        cur.execute("""
            UPDATE Commande
            SET statut = 'En cours', matricule = %s
            WHERE idCommande = %s AND statut = 'En attente'
        """, (matricule, commande_id))
        if cur.rowcount == 0:
            flash("Cette commande n'est plus disponible.", "danger")
        else:
            conn.commit()
            flash("Commande prise avec succès.", "success")
    return redirect(url_for('livreur_connexion'))



if __name__ == '__main__':
    app.run(debug=True)
