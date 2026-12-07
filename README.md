# Analyse de la ponctualité et de la rentabilité d'un réseau ferroviaire

Analyse complète de **31 653 billets de train** vendus sur le réseau ferroviaire britannique entre **janvier et avril 2024**. Ce projet mobilise la chaîne complète d'analyse de données (**Python → SQLite → Power BI**) afin de mesurer la performance opérationnelle du réseau, d'identifier les facteurs responsables des retards et annulations, et d'évaluer l'impact financier des demandes de remboursement.

* **Outils utilisés :** Python (`pandas`), SQLite, Power BI (Power Query, DAX)
* **Source des données :** *UK Train Rides* — Maven Rail Challenge (Kaggle)
* **Périmètre analysé :** 31 653 transactions (18 variables), période du 1er janvier au 30 avril 2024. *(Hors périmètre : profil démographique des voyageurs, coûts d'exploitation des rames et relevés météorologiques externes).*

---

## Synthèse exécutive

**Réponse à la problématique :** Sur les quatre premiers mois de 2024, le réseau affiche une ponctualité globale de **86,82 %**, mais les incidents — dominés par les conditions météorologiques et les pannes de signalisation — entraînent des retards moyens de **42,21 minutes** et exposent **£38 700** de chiffre d'affaires aux demandes de remboursement.

### Chiffres clés (Janvier – Avril 2024)

| Indicateur | Valeur | Détail / Périmètre de calcul |
| :--- | :--- | :--- |
| **Volume total de billets** | **31 653** | 1 ligne = 1 billet acheté (`32K` affiché) |
| **Revenu total généré** | **£741 920** | Somme des prix payés (`£741,92K`) |
| **Taux de ponctualité** | **86,82 %** | 27 480 billets *On Time* / total des billets |
| **Taux de retard** | **7,24 %** | 2 290 billets *Delayed* / total des billets |
| **Taux d'annulation** | **5,94 %** | 1 880 billets *Cancelled* / total des billets |
| **Retard moyen** | **42,21 min** | Écart entre arrivée réelle et prévue (trajets *Delayed* uniquement) |
| **Taux de demande de remboursement** | **26,80 %** | Billets avec `Refund Request = Yes` / billets retardés ou annulés |
| **Montant exposé aux remboursements** | **£38 700** | Somme des prix des billets avec `Refund Request = Yes` (`£38,70K`) |

> **Précision méthodologique :** Le montant exposé (£38 700) constitue une estimation haute basée sur le prix d'achat facial des billets ayant fait l'objet d'une demande de remboursement, le montant effectivement remboursé par l'opérateur n'étant pas renseigné dans le jeu de données.

### Recommandations opérationnelles

1. **Prioriser la fiabilisation des axes à fort volume et fort taux de retard :** L'axe *Liverpool Lime Street – London Euston* concentre **1 097 billets** avec un taux de retard de **71,10 %** (36,58 min en moyenne), suivi de *Manchester Piccadilly – London Euston* (345 billets, **69,57 %** de retard). Cibler la maintenance de l'infrastructure et la régulation du trafic sur ces deux corridors permettrait de réduire immédiatement le volume de réclamations.
2. **Déployer un protocole d'adaptation climatique :** La météo (*Weather*) est la première cause de retard et d'annulation devant les pannes de signalisation (*Signal Failure*) et les problèmes de personnel (*Staffing*). L'activation de plans de transport allégés en amont des alertes météorologiques limiterait les annulations en cascade.
3. **Maintenir une gouvernance stricte sur le calcul des taux :** Différencier systématiquement dans le reporting exécutif les ratios calculés sur l'ensemble du trafic (ex. 7,24 % de retard global) et ceux calculés sur les trajets perturbés (26,80 % de demande de remboursement), afin d'éviter toute sous-estimation de l'insatisfaction client.

---

## Détail des résultats par axe d'analyse

### 1. Performance opérationnelle par trajet (Top 8 des axes les plus touchés)

| Trajet (Départ – Arrivée) | Volume de billets | Taux de retard (%) | Retard moyen (min) |
| :--- | :---: | :---: | :---: |
| **Liverpool Lime Street – London Euston** | 1 097 | **71,10 %** | 36,58 min |
| **Manchester Piccadilly – London Euston** | 345 | **69,57 %** | 24,12 min |
| **Manchester Piccadilly – Leeds** | 142 | **45,07 %** | **143,73 min** |
| **Birmingham New Street – Manchester Piccadilly** | 224 | **42,86 %** | 26,13 min |
| **Birmingham New Street – London Euston** | 125 | **35,20 %** | 31,16 min |
| **York – Doncaster** | 211 | **12,80 %** | 68,93 min |
| **Oxford – Bristol Temple Meads** | 144 | **10,42 %** | 19,27 min |
| **Manchester Piccadilly – Nottingham** | 158 | **8,86 %** | 53,79 min |

### 2. Causes des perturbations et temporalité
* **Hiérarchie des causes :** 1. *Weather* (Météo) — 2. *Signal Failure* (Panne de signalisation) — 3. *Staffing* (Manque de personnel) — 4. *Technical Issue* (Problème technique) — 5. *Traffic* (Trafic).
* **Concentration horaire :** L'analyse croisée par jour de la semaine et heure de départ met en évidence des pics de vulnérabilité sur les tranches de pointe matinales et en début d'après-midi, où la saturation du réseau amplifie les retards en chaîne.

### 3. Rentabilité vs Exposition au risque
* Les axes les plus rentables du réseau (générant jusqu'à **£185K** sur la période) conservent globalement un faible taux de retard (< 10 %), à l'exception notable d'un axe majeur générant plus de **£110K** tout en subissant environ **70 % de retard**, représentant le principal point de fragilité financière de l'opérateur.

---

## Démarche technique et contrôle qualité

Le projet a suivi un pipeline rigoureux en trois étapes, avec validation croisée systématique entre les résultats SQL et les mesures DAX.

### Étape 1 : Audit et nettoyage des données (Python / `pandas`)
* **Correction critique de 8 569 dates inversées :** Lors de l'inspection initiale, le calendrier couvrait artificiellement 12 mois (jusqu'en décembre 2024). L'audit a révélé que 8 569 dates (`Date of Journey` / `Date of Purchase`) avaient été parsées au format américain (`MM/DD/YYYY`) au lieu du format britannique (`DD/MM/YYYY`), transformant par exemple le 5 janvier en 1er mai. Le forcage explicite du format `dayfirst=True` a rétabli la période réelle (janvier – avril 2024).
* **Standardisation des causes de retard :** Fusion des doublons sémantiques dans `Reason for Delay` (regroupement de *Weather / Weather Conditions* et *Staffing / Staff Shortage*) pour obtenir 5 catégories propres.
* **Validation des valeurs nulles :** Vérification de l'intégrité structurelle : `Actual Arrival Time` est vide uniquement lorsque `Journey Status = Cancelled`, et `Reason for Delay` est vide uniquement lorsque `Journey Status = On Time`.
* **Enrichissement :** Création des variables `Trajet` (`Departure Station` - `Arrival Destination`), `Retard_Minutes` (différence entre arrivée réelle et prévue), `Mois`, `Jour_Semaine` et `Heure_Depart`.
* **Gestion des paramètres régionaux :** Normalisation des séparateurs décimaux (`5.0`) pour prévenir les erreurs de typage lors de l'import dans Power BI.

### Étape 2 : Calcul des indicateurs de référence (SQLite)
Importation de `railway_clean.csv` dans une base SQLite et écriture des requêtes dédiées pour chaque KPI métier :
* Calcul des taux globaux (`On Time`, `Delayed`, `Cancelled`) sur le total des 31 653 billets.
* Calcul des taux de cause et de demande de remboursement sur le sous-ensemble des billets perturbés (`Journey Status IN ('Delayed', 'Cancelled')`).
* Agrégation des revenus et des durées de retard par couple gare de départ – gare d'arrivée.

### Étape 3 : Visualisation interactive (Power BI)
Développement d'un tableau de bord de 3 pages avec filtres transversaux (**Mois**, **Type de billet**, **Classe**, **Canal d'achat**) :
1. **Page 1 — Vue d'ensemble :** *Le réseau tient-il ses horaires ?* (KPI globaux, histogramme empilé mensuel par statut, anneau de répartition).
2. **Page 2 — Retards & Annulations :** *Où et quand les retards se concentrent-ils ?* (Barres des causes, matrice thermique jour × heure de départ, tableau détaillé des trajets).
3. **Page 3 — Revenus & Remboursements :** *Combien coûtent les retards ?* (Revenu total, montant exposé, graphique en cascade *Delayed / Cancelled / Total*, nuage de points *Revenu vs Taux de retard*).

*Toutes les mesures DAX du rapport ont été contrôlées par rapport aux sorties SQLite afin de garantir une exactitude à 100 %.*

---

## Aperçu du tableau de bord

### 1. Vue d'ensemble
![Vue d'ensemble](captures/01_vue_ensemble.png)

### 2. Retards & Annulations
![Retards et annulations](captures/02_retards_annulations.png)

### 3. Revenus & Remboursements
![Revenus et remboursements](captures/03_revenus_remboursements.png)

---

## Dictionnaire complet des données (18 colonnes)

| # | Colonne | Signification | Type | Valeurs / Exemple |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `Transaction ID` | Identifiant unique du billet acheté | Texte | Code alphanumérique unique |
| 2 | `Date of Purchase` | Date d'achat du billet | Date | `2023-12-08` |
| 3 | `Time of Purchase` | Heure d'achat du billet | Heure | `12:41:11` |
| 4 | `Purchase Type` | Canal d'achat | Catégorie | `Online`, `Station` |
| 5 | `Payment Method` | Moyen de paiement | Catégorie | `Contactless`, `Credit Card`, `Debit Card` |
| 6 | `Railcard` | Carte de réduction utilisée | Catégorie | `Adult`, `Senior`, `Disabled`, `None` |
| 7 | `Ticket Class` | Classe de voyage | Catégorie | `Standard`, `First Class` |
| 8 | `Ticket Type` | Catégorie tarifaire du billet | Catégorie | `Advance`, `Off-Peak`, `Anytime` |
| 9 | `Price` | Prix payé en livres sterling (£) | Décimal | `45.50` |
| 10 | `Departure Station` | Gare de départ | Texte | `London Paddington`, `Liverpool Lime Street` |
| 11 | `Arrival Destination` | Gare d'arrivée | Texte | `London Euston`, `Manchester Piccadilly` |
| 12 | `Date of Journey` | Date prévue du voyage | Date | `2024-01-01` à `2024-04-30` |
| 13 | `Departure Time` | Heure de départ prévue | Heure | `11:00:00` |
| 14 | `Arrival Time` | Heure d'arrivée prévue | Heure | `13:30:00` |
| 15 | `Actual Arrival Time` | Heure d'arrivée réelle *(vide si annulé)* | Heure | `13:48:00` ou `NULL` |
| 16 | `Journey Status` | Statut final du trajet | Catégorie | `On Time`, `Delayed`, `Cancelled` |
| 17 | `Reason for Delay` | Cause normalisée *(vide si à l'heure)* | Catégorie | `Weather`, `Signal Failure`, `Staffing`, `Technical Issue`, `Traffic` |
| 18 | `Refund Request` | Demande de remboursement par le client | Catégorie | `Yes`, `No` |

---

## Architecture du dépôt GitHub

```text
analyse-ponctualite-ferroviaire/
├── README.md                          # Documentation complète et synthèse exécutive
├── data/
│   ├── railway.csv                    # Jeu de données brut (source Kaggle)
│   └── railway_clean.csv              # Jeu de données nettoyé, typé et enrichi
├── notebooks/
│   └── 01_exploration_nettoyage.ipynb # Script Python (audit qualité, correction des 8 569 dates, export)
├── sql/
│   └── indicateurs.sql                # Requêtes SQLite de calcul et vérification des KPI
├── dashboard/
│   └── ponctualite_ferroviaire.pbix   # Rapport Power BI interactif (3 pages)
└── captures/                          # Exports visuels du tableau de bord
    ├── 01_vue_ensemble.png
    ├── 02_retards_annulations.png
    └── 03_revenus_remboursements.png
```