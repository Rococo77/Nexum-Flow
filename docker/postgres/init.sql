-- NEXUM FLOW - Initialisation de la base de données

-- Extension UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table des leads
CREATE TABLE IF NOT EXISTS leads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source VARCHAR(50) NOT NULL,
    nom VARCHAR(255),
    prenom VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    entreprise VARCHAR(255),
    message TEXT,
    type_client VARCHAR(50),
    budget_estime VARCHAR(50),
    priorite VARCHAR(20) DEFAULT 'normale',
    probabilite_signature INTEGER DEFAULT 0,
    score INTEGER DEFAULT 0,
    statut VARCHAR(50) DEFAULT 'nouveau',
    commercial_assigne VARCHAR(255),
    action_recommandee TEXT,
    crm_id VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des clients
CREATE TABLE IF NOT EXISTS clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lead_id UUID REFERENCES leads(id),
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    entreprise VARCHAR(255),
    secteur_activite VARCHAR(255),
    siret VARCHAR(20),
    adresse TEXT,
    dossier_path VARCHAR(500),
    crm_id VARCHAR(255),
    statut VARCHAR(50) DEFAULT 'actif',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des devis
CREATE TABLE IF NOT EXISTS devis (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id),
    numero VARCHAR(50) UNIQUE,
    montant_ht DECIMAL(10,2),
    montant_ttc DECIMAL(10,2),
    statut VARCHAR(50) DEFAULT 'brouillon',
    date_envoi TIMESTAMPTZ,
    date_validite TIMESTAMPTZ,
    nb_relances INTEGER DEFAULT 0,
    derniere_relance TIMESTAMPTZ,
    pdf_path VARCHAR(500),
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des factures
CREATE TABLE IF NOT EXISTS factures (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id),
    devis_id UUID REFERENCES devis(id),
    numero VARCHAR(50) UNIQUE,
    montant_ht DECIMAL(10,2),
    montant_tva DECIMAL(10,2),
    montant_ttc DECIMAL(10,2),
    statut VARCHAR(50) DEFAULT 'en_attente',
    date_echeance DATE,
    date_paiement TIMESTAMPTZ,
    nb_relances INTEGER DEFAULT 0,
    derniere_relance TIMESTAMPTZ,
    pdf_path VARCHAR(500),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des rendez-vous
CREATE TABLE IF NOT EXISTS rendez_vous (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id),
    titre VARCHAR(255),
    description TEXT,
    date_debut TIMESTAMPTZ,
    date_fin TIMESTAMPTZ,
    lieu VARCHAR(255),
    type VARCHAR(50),
    statut VARCHAR(50) DEFAULT 'confirme',
    google_event_id VARCHAR(255),
    rappel_sms_envoye BOOLEAN DEFAULT FALSE,
    rappel_email_envoye BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des emails traités
CREATE TABLE IF NOT EXISTS emails_traites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id VARCHAR(255) UNIQUE,
    expediteur VARCHAR(255),
    sujet VARCHAR(500),
    classification VARCHAR(50),
    priorite VARCHAR(20),
    action_effectuee VARCHAR(100),
    ticket_id VARCHAR(255),
    traite_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des avis clients
CREATE TABLE IF NOT EXISTS avis_clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id),
    source VARCHAR(50),
    note INTEGER,
    commentaire TEXT,
    sentiment VARCHAR(20),
    publie BOOLEAN DEFAULT FALSE,
    date_demande TIMESTAMPTZ,
    date_reception TIMESTAMPTZ DEFAULT NOW()
);

-- Table des articles SEO générés
CREATE TABLE IF NOT EXISTS articles_seo (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id),
    projet_description TEXT,
    titre VARCHAR(500),
    contenu TEXT,
    mots_cles TEXT[],
    statut VARCHAR(50) DEFAULT 'brouillon',
    cms_id VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index sur les colonnes fréquemment utilisées
CREATE INDEX IF NOT EXISTS idx_leads_email ON leads(email);
CREATE INDEX IF NOT EXISTS idx_leads_statut ON leads(statut);
CREATE INDEX IF NOT EXISTS idx_devis_statut ON devis(statut);
CREATE INDEX IF NOT EXISTS idx_factures_statut ON factures(statut);
CREATE INDEX IF NOT EXISTS idx_factures_date_echeance ON factures(date_echeance);

-- Fonction de mise à jour automatique de updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_leads_updated_at ON leads;
CREATE TRIGGER trigger_leads_updated_at BEFORE UPDATE ON leads FOR EACH ROW EXECUTE FUNCTION update_updated_at();
DROP TRIGGER IF EXISTS trigger_clients_updated_at ON clients;
CREATE TRIGGER trigger_clients_updated_at BEFORE UPDATE ON clients FOR EACH ROW EXECUTE FUNCTION update_updated_at();
DROP TRIGGER IF EXISTS trigger_devis_updated_at ON devis;
CREATE TRIGGER trigger_devis_updated_at BEFORE UPDATE ON devis FOR EACH ROW EXECUTE FUNCTION update_updated_at();
DROP TRIGGER IF EXISTS trigger_factures_updated_at ON factures;
CREATE TRIGGER trigger_factures_updated_at BEFORE UPDATE ON factures FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================================
-- 09 – Module Écoles post-bac (enseignement supérieur)
-- ============================================================

-- Table des candidatures
CREATE TABLE IF NOT EXISTS candidatures (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255),
    prenom VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    formation_visee VARCHAR(255),
    bac_serie VARCHAR(50),
    bac_mention VARCHAR(50),
    moyenne_generale DECIMAL(4,2),
    lettre_motivation TEXT,
    source VARCHAR(50) DEFAULT 'site',
    score INTEGER DEFAULT 0,
    recommandation VARCHAR(50),
    statut VARCHAR(50) DEFAULT 'recu',
    commentaire_ia TEXT,
    pieces_manquantes TEXT,
    nb_relances INTEGER DEFAULT 0,
    derniere_relance TIMESTAMPTZ,
    decision_notifiee_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des étudiants
CREATE TABLE IF NOT EXISTS etudiants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    candidature_id UUID REFERENCES candidatures(id),
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255),
    email VARCHAR(255),
    formation VARCHAR(255),
    promotion VARCHAR(50),
    competences TEXT,
    recherche_stage BOOLEAN DEFAULT FALSE,
    responsable_pedago_email VARCHAR(255),
    statut VARCHAR(50) DEFAULT 'actif',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des absences
CREATE TABLE IF NOT EXISTS absences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    etudiant_id UUID REFERENCES etudiants(id),
    date DATE NOT NULL,
    cours VARCHAR(255),
    duree_heures DECIMAL(4,1) DEFAULT 0,
    justifiee BOOLEAN DEFAULT FALSE,
    motif VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des questions au service scolarité
CREATE TABLE IF NOT EXISTS questions_scolarite (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    etudiant_email VARCHAR(255),
    question TEXT,
    reponse_ia TEXT,
    confiance DECIMAL(3,2),
    categorie VARCHAR(50),
    escalade BOOLEAN DEFAULT FALSE,
    traite_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table des offres de stage / alternance
CREATE TABLE IF NOT EXISTS offres_stage (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entreprise VARCHAR(255),
    contact_email VARCHAR(255),
    intitule VARCHAR(255),
    formation_cible VARCHAR(255),
    competences TEXT,
    type_contrat VARCHAR(50) DEFAULT 'stage',
    duree VARCHAR(100),
    description TEXT,
    statut VARCHAR(50) DEFAULT 'ouverte',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_candidatures_statut ON candidatures(statut);
CREATE INDEX IF NOT EXISTS idx_candidatures_email ON candidatures(email);
CREATE INDEX IF NOT EXISTS idx_etudiants_formation ON etudiants(formation);
CREATE INDEX IF NOT EXISTS idx_etudiants_statut ON etudiants(statut);
CREATE INDEX IF NOT EXISTS idx_absences_etudiant ON absences(etudiant_id);
CREATE INDEX IF NOT EXISTS idx_absences_date ON absences(date);

DROP TRIGGER IF EXISTS trigger_candidatures_updated_at ON candidatures;
CREATE TRIGGER trigger_candidatures_updated_at BEFORE UPDATE ON candidatures FOR EACH ROW EXECUTE FUNCTION update_updated_at();
DROP TRIGGER IF EXISTS trigger_etudiants_updated_at ON etudiants;
CREATE TRIGGER trigger_etudiants_updated_at BEFORE UPDATE ON etudiants FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================================
-- 10 – Vie quotidienne
-- ============================================================

-- Budget personnel
CREATE TABLE IF NOT EXISTS depenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    montant DECIMAL(10,2) NOT NULL,
    categorie VARCHAR(100) DEFAULT 'autre',
    description VARCHAR(500),
    date DATE DEFAULT CURRENT_DATE,
    source VARCHAR(50) DEFAULT 'manuel',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Produits à surveiller (alertes prix)
CREATE TABLE IF NOT EXISTS produits_surveilles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255) NOT NULL,
    url VARCHAR(1000) NOT NULL,
    prix_initial DECIMAL(10,2),
    prix_actuel DECIMAL(10,2),
    seuil_alerte DECIMAL(5,2) DEFAULT 10,
    derniere_verif TIMESTAMPTZ,
    actif BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Bibliothèque personnelle d'articles
CREATE TABLE IF NOT EXISTS articles_personnels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    url VARCHAR(1000),
    titre VARCHAR(500),
    resume TEXT,
    points_cles TEXT[],
    tags TEXT[],
    contexte VARCHAR(500),
    lu BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Liste de courses
CREATE TABLE IF NOT EXISTS liste_courses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    article VARCHAR(255) NOT NULL,
    categorie VARCHAR(100),
    quantite VARCHAR(100),
    achete BOOLEAN DEFAULT FALSE,
    semaine DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_depenses_date ON depenses(date);
CREATE INDEX IF NOT EXISTS idx_depenses_categorie ON depenses(categorie);
CREATE INDEX IF NOT EXISTS idx_produits_actif ON produits_surveilles(actif);
CREATE INDEX IF NOT EXISTS idx_articles_lu ON articles_personnels(lu);
CREATE INDEX IF NOT EXISTS idx_courses_semaine ON liste_courses(semaine);

-- Journal & suivi d'humeur (10.8)
CREATE TABLE IF NOT EXISTS journal_perso (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    date DATE DEFAULT CURRENT_DATE,
    humeur INTEGER CHECK (humeur BETWEEN 1 AND 5),
    note TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Activités sportives (10.9)
CREATE TABLE IF NOT EXISTS activites_sport (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type VARCHAR(50) DEFAULT 'autre',
    duree_min INTEGER NOT NULL,
    distance_km DECIMAL(6,2),
    ressenti VARCHAR(100),
    date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Échéances administratives détectées (10.7)
CREATE TABLE IF NOT EXISTS echeances_admin (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id VARCHAR(255) UNIQUE,
    type VARCHAR(50),
    libelle VARCHAR(255),
    montant DECIMAL(10,2),
    date_echeance DATE,
    action VARCHAR(300),
    expediteur VARCHAR(255),
    statut VARCHAR(50) DEFAULT 'a_traiter',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Documents capturés par OCR (10.12)
CREATE TABLE IF NOT EXISTS documents_perso (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type VARCHAR(50),
    titre VARCHAR(255),
    emetteur VARCHAR(255),
    date_doc DATE,
    montant DECIMAL(10,2),
    infos_cles TEXT[],
    contenu_ocr TEXT,
    image_url VARCHAR(1000),
    a_conserver BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_journal_date ON journal_perso(date);
CREATE INDEX IF NOT EXISTS idx_sport_date ON activites_sport(date);
CREATE INDEX IF NOT EXISTS idx_echeances_date ON echeances_admin(date_echeance);
CREATE INDEX IF NOT EXISTS idx_documents_type ON documents_perso(type);

-- ============================================================
-- 11 – Pilotage (projets, churn, veille marchés)
-- ============================================================

-- Projets
CREATE TABLE IF NOT EXISTS projets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255) NOT NULL,
    client VARCHAR(255),
    client_id UUID REFERENCES clients(id),
    deadline DATE,
    statut VARCHAR(50) DEFAULT 'en_cours',
    avancement INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tâches (11.1, alimentées aussi par 11.3)
CREATE TABLE IF NOT EXISTS taches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    projet_id UUID REFERENCES projets(id),
    titre VARCHAR(500) NOT NULL,
    assigne_email VARCHAR(255),
    deadline DATE,
    statut VARCHAR(50) DEFAULT 'a_faire',
    priorite VARCHAR(20),
    source VARCHAR(50) DEFAULT 'manuel',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Historique des scores de churn (11.2)
CREATE TABLE IF NOT EXISTS churn_scores (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id),
    score_risque INTEGER,
    niveau VARCHAR(20),
    facteurs TEXT,
    diagnostic TEXT,
    actions TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Veille appels d'offres (11.4)
CREATE TABLE IF NOT EXISTS veille_marches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ref VARCHAR(255) UNIQUE,
    objet TEXT,
    organisme VARCHAR(300),
    date_parution DATE,
    date_limite DATE,
    url VARCHAR(1000),
    type_marche VARCHAR(255),
    pertinence VARCHAR(20),
    raison TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_taches_statut ON taches(statut);
CREATE INDEX IF NOT EXISTS idx_taches_projet ON taches(projet_id);
CREATE INDEX IF NOT EXISTS idx_taches_deadline ON taches(deadline);
CREATE INDEX IF NOT EXISTS idx_projets_statut ON projets(statut);
CREATE INDEX IF NOT EXISTS idx_churn_client ON churn_scores(client_id);
CREATE INDEX IF NOT EXISTS idx_veille_pertinence ON veille_marches(pertinence);

DROP TRIGGER IF EXISTS trigger_projets_updated_at ON projets;
CREATE TRIGGER trigger_projets_updated_at BEFORE UPDATE ON projets FOR EACH ROW EXECUTE FUNCTION update_updated_at();
DROP TRIGGER IF EXISTS trigger_taches_updated_at ON taches;
CREATE TRIGGER trigger_taches_updated_at BEFORE UPDATE ON taches FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Module 12 – Opérations : journal des erreurs de workflows (12.1)
CREATE TABLE IF NOT EXISTS workflow_errors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    workflow_id VARCHAR(100),
    workflow_name VARCHAR(255),
    execution_id VARCHAR(100),
    execution_url VARCHAR(1000),
    noeud VARCHAR(255),
    message TEXT,
    mode VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Factures fournisseurs entrantes (4.4)
CREATE TABLE IF NOT EXISTS factures_fournisseurs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    fournisseur VARCHAR(255),
    numero_facture VARCHAR(100),
    date_facture DATE,
    date_echeance DATE,
    montant_ht DECIMAL(10,2),
    montant_tva DECIMAL(10,2),
    montant_ttc DECIMAL(10,2),
    devise VARCHAR(10) DEFAULT 'EUR',
    categorie VARCHAR(50),
    statut VARCHAR(50) DEFAULT 'a_payer',
    image_url VARCHAR(1000),
    texte_ocr TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_workflow_errors_workflow ON workflow_errors(workflow_name);
CREATE INDEX IF NOT EXISTS idx_factures_fournisseurs_echeance ON factures_fournisseurs(date_echeance);

-- ============================================================
-- 10 (extensions) – Vie quotidienne
-- ============================================================

-- Dates importantes & rappels (10.15)
CREATE TABLE IF NOT EXISTS dates_importantes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    libelle VARCHAR(255) NOT NULL,
    date_cible DATE NOT NULL,
    type VARCHAR(50) DEFAULT 'autre',
    recurrence VARCHAR(20) DEFAULT 'annuelle',
    actif BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Garde-manger anti-gaspillage (10.16)
CREATE TABLE IF NOT EXISTS garde_manger (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    produit VARCHAR(255) NOT NULL,
    date_peremption DATE NOT NULL,
    quantite VARCHAR(100) DEFAULT '1',
    consomme BOOLEAN DEFAULT FALSE,
    alerte_envoyee BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Bibliothèque lecture & watchlist (10.17)
CREATE TABLE IF NOT EXISTS watchlist_perso (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    titre VARCHAR(255) NOT NULL,
    type VARCHAR(20) DEFAULT 'autre',
    statut VARCHAR(20) DEFAULT 'a_decouvrir',
    note DECIMAL(3,1),
    commentaire TEXT,
    auteur VARCHAR(255),
    annee INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Relevés du foyer (10.18)
CREATE TABLE IF NOT EXISTS releves_foyer (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type VARCHAR(30) NOT NULL,
    valeur DECIMAL(12,2) NOT NULL,
    unite VARCHAR(20),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 13 – Freelance / agence solo
-- ============================================================

-- Briefings de RDV déjà envoyés (13.1)
CREATE TABLE IF NOT EXISTS briefings_envoyes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id VARCHAR(255) UNIQUE NOT NULL,
    titre VARCHAR(500),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Activités par projet – time-tracking passif (13.2)
CREATE TABLE IF NOT EXISTS activites_projets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    projet VARCHAR(255) NOT NULL,
    source VARCHAR(100) DEFAULT 'manuel',
    description VARCHAR(500),
    duree_minutes INTEGER DEFAULT 30,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Mentions de la marque – e-réputation (13.5)
CREATE TABLE IF NOT EXISTS mentions_marque (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source VARCHAR(50) NOT NULL,
    external_id VARCHAR(255) NOT NULL,
    titre VARCHAR(500),
    url VARCHAR(1000),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (source, external_id)
);

-- ============================================================
-- 14 – Packs verticaux
-- ============================================================

-- Avis Google & réponses suggérées (14.3)
CREATE TABLE IF NOT EXISTS avis_google_reponses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    external_id VARCHAR(255) UNIQUE NOT NULL,
    auteur VARCHAR(255),
    note INTEGER,
    texte TEXT,
    reponse_ia TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Réservations restaurant (14.2)
CREATE TABLE IF NOT EXISTS reservations_resto (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    telephone VARCHAR(50),
    date DATE NOT NULL,
    heure VARCHAR(5) NOT NULL,
    couverts INTEGER DEFAULT 2,
    commentaire VARCHAR(500),
    statut VARCHAR(50) DEFAULT 'confirmee',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Visites immobilières (14.4)
CREATE TABLE IF NOT EXISTS visites_immo (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    bien VARCHAR(500) NOT NULL,
    nom VARCHAR(255),
    email VARCHAR(255),
    telephone VARCHAR(50),
    date_visite DATE NOT NULL,
    agent_email VARCHAR(255),
    statut VARCHAR(50) DEFAULT 'planifiee',
    relance_envoyee BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Dons et cotisations reçus (14.5)
CREATE TABLE IF NOT EXISTS dons_recus (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255),
    email VARCHAR(255),
    montant DECIMAL(10,2) NOT NULL,
    type VARCHAR(20) DEFAULT 'don',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Membres de l'association (14.5)
CREATE TABLE IF NOT EXISTS membres_asso (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255),
    email VARCHAR(255) UNIQUE NOT NULL,
    date_fin_adhesion DATE,
    derniere_relance DATE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_garde_manger_peremption ON garde_manger(date_peremption);
CREATE INDEX IF NOT EXISTS idx_activites_projets_semaine ON activites_projets(created_at);
CREATE INDEX IF NOT EXISTS idx_reservations_date ON reservations_resto(date);
CREATE INDEX IF NOT EXISTS idx_visites_immo_relance ON visites_immo(statut, relance_envoyee);
CREATE INDEX IF NOT EXISTS idx_membres_fin_adhesion ON membres_asso(date_fin_adhesion);

DROP TRIGGER IF EXISTS trigger_watchlist_updated_at ON watchlist_perso;
CREATE TRIGGER trigger_watchlist_updated_at BEFORE UPDATE ON watchlist_perso FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================================
-- 15 – Alternance & vie étudiante
-- ============================================================

-- Périodes entreprise / école / vacances (15.1, 15.12)
CREATE TABLE IF NOT EXISTS periodes_alternance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type VARCHAR(20) NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    libelle VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Journal de bord des missions en entreprise (15.1, 15.2, 15.3)
CREATE TABLE IF NOT EXISTS missions_alternance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    date DATE DEFAULT CURRENT_DATE,
    mission VARCHAR(255) NOT NULL,
    description TEXT,
    heures DECIMAL(4,1) DEFAULT 0,
    competences TEXT,
    type VARCHAR(30),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Rendus, examens, oraux (15.4, 15.12)
CREATE TABLE IF NOT EXISTS echeances_etudes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    matiere VARCHAR(255),
    titre VARCHAR(255) NOT NULL,
    type VARCHAR(30) DEFAULT 'rendu',
    date_echeance DATE NOT NULL,
    coefficient DECIMAL(4,1) DEFAULT 1,
    fait BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Plans de révision générés (15.5)
CREATE TABLE IF NOT EXISTS plans_revision (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    matiere VARCHAR(255),
    date_examen DATE,
    plan TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Fiches de révision et flashcards (15.6, 15.7, 15.14)
CREATE TABLE IF NOT EXISTS fiches_revision (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    matiere VARCHAR(255),
    titre VARCHAR(255),
    fiche TEXT,
    source VARCHAR(30) DEFAULT 'texte',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS flashcards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    fiche_id UUID REFERENCES fiches_revision(id) ON DELETE CASCADE,
    matiere VARCHAR(255),
    question TEXT NOT NULL,
    reponse TEXT NOT NULL,
    boite INTEGER DEFAULT 1,
    prochaine_revision DATE DEFAULT CURRENT_DATE,
    nb_revisions INTEGER DEFAULT 0,
    nb_difficiles INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Notes et moyennes (15.8)
CREATE TABLE IF NOT EXISTS notes_etudes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    matiere VARCHAR(255) NOT NULL,
    intitule VARCHAR(255),
    note DECIMAL(5,2) NOT NULL,
    sur DECIMAL(5,2) DEFAULT 20,
    coefficient DECIMAL(4,1) DEFAULT 1,
    date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Candidatures alternance / stage / emploi (15.9, 15.12)
CREATE TABLE IF NOT EXISTS candidatures_alternance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entreprise VARCHAR(255) NOT NULL,
    poste VARCHAR(255),
    url VARCHAR(1000),
    contact_email VARCHAR(255),
    statut VARCHAR(30) DEFAULT 'envoyee',
    date_candidature DATE DEFAULT CURRENT_DATE,
    nb_relances INTEGER DEFAULT 0,
    derniere_relance DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Offres déjà vues par la veille RSS (15.11)
CREATE TABLE IF NOT EXISTS offres_alternance_vues (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source VARCHAR(100) NOT NULL,
    external_id VARCHAR(500) NOT NULL,
    titre VARCHAR(500),
    url VARCHAR(1000),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (source, external_id)
);

-- Frais partagés : colocation, voyages (15.13)
CREATE TABLE IF NOT EXISTS frais_partages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    groupe VARCHAR(100) NOT NULL DEFAULT 'coloc',
    payeur VARCHAR(100) NOT NULL,
    montant DECIMAL(10,2) NOT NULL,
    description VARCHAR(255),
    participants TEXT NOT NULL,
    date DATE DEFAULT CURRENT_DATE,
    regle BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_missions_alternance_date ON missions_alternance(date);
CREATE INDEX IF NOT EXISTS idx_echeances_etudes_date ON echeances_etudes(date_echeance) WHERE fait = FALSE;
CREATE INDEX IF NOT EXISTS idx_flashcards_revision ON flashcards(prochaine_revision) WHERE boite <= 5;
CREATE INDEX IF NOT EXISTS idx_notes_etudes_matiere ON notes_etudes(matiere);
CREATE INDEX IF NOT EXISTS idx_candidatures_alternance_statut ON candidatures_alternance(statut);
CREATE INDEX IF NOT EXISTS idx_frais_partages_ouverts ON frais_partages(groupe) WHERE regle = FALSE;

-- ============================================================
-- Migrations (bases déjà initialisées) — ce fichier est rejouable :
--   docker exec -i nexum-postgres psql -U $POSTGRES_USER -d $POSTGRES_DB < docker/postgres/init.sql
-- ============================================================
ALTER TABLE leads   ADD COLUMN IF NOT EXISTS action_recommandee TEXT;
ALTER TABLE clients ADD COLUMN IF NOT EXISTS prenom VARCHAR(255);
ALTER TABLE clients ADD COLUMN IF NOT EXISTS secteur_activite VARCHAR(255);
