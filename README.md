# Analyse de la ponctualité et de la rentabilité d'un réseau ferroviaire

Analyse complète de **31 653 billets de train** vendus sur le réseau ferroviaire britannique entre janvier et avril 2024. L'objectif est d'identifier les facteurs responsables des retards et annulations, d'isoler les lignes critiques et de mesurer le chiffre d'affaires exposé aux demandes de remboursement.

* **Outils utilisés :** Python (pandas), SQLite, Power BI (Power Query, DAX)
* **Source des données :** *UK Train Rides* (Maven Rail Challenge / Kaggle)

---

## Synthèse exécutive

**Réponse à la problématique :** Sur les quatre premiers mois de 2024, le réseau maintient un taux de ponctualité global de **86,82 %**, mais les perturbations — dominées par les conditions météorologiques et les pannes de signalisation — génèrent des retards sévères (42 minutes en moyenne) qui exposent **£38 700** de revenus aux remboursements.

### Chiffres clés (Janvier – Avril 2024)
* **Volume analysé :** 31 653 billets pour un revenu total de **£741 920**.
* **Performance opérationnelle :** **86,82 %** à l'heure (`27,48K`), **7,24 %** en retard (`2,29K`), **5,94 %** annulés (`1,88K`).
* **Gravité des retards :** **42,21 minutes** de retard moyen sur les trains perturbés.
* **Impact financier :** **26,80 %** des voyageurs touchés par un retard ou une annulation demandent un remboursement, soit **£38 700** de montant exposé *(estimation haute basée sur le prix d'achat des billets concernés, le montant réellement remboursé par l'opérateur n'étant pas présent dans le fichier)*.

### Recommandations opérationnelles
1. **Prioriser la maintenance préventive sur les axes à fort volume et fort taux d'incident :** L'axe *Liverpool Lime Street – London Euston* cumule **1 097 billets** et **71,10 % de retard** (36,58 min en moyenne), ce qui en fait le premier foyer de perte financière et d'insatisfaction.
2. **Mettre en place un plan de contingence météo :** La météo étant la première cause de retard et d'annulation devant les pannes de signalisation (*Signal Failure*), l'ajustement préventif des grilles horaires lors des alertes climatiques permettrait de réduire les annulations en cascade.
3. **Automatiser le suivi des dénominateurs de KPI :** Distinguer systématiquement le taux de remboursement global du taux de remboursement *sur trajets perturbés* (26,80 %) afin de mesurer l'efficacité réelle du service après-vente.

---

## Démarche et rigueur technique

Le projet a été structuré en quatre étapes séquentielles, avec une règle de validation croisée systématique entre SQL et Power BI.

### 1. Exploration et nettoyage des données (Python / pandas)
* **Correction d'inversion de dates :** Détection et correction de **8 569 dates** (`Date of Journey` / `Date of Purchase`) dont le format jour/mois avait été inversé lors du parsing initial (créant artificiellement des trajets jusqu'en décembre au lieu de la période réelle janvier–avril 2024).
* **Standardisation des libellés :** Regroupement des variantes textuelles dans `Reason for Delay` (ex. *Weather* / *Weather Conditions*, *Staffing* / *Staff Shortage*) pour éviter la fragmentation des catégories.
* **Contrôle des valeurs nulles légitimes :** Vérification que l'absence d'heure d'arrivée réelle (`Actual Arrival Time`) correspond uniquement aux trains annulés (`Cancelled`) et que l'absence de cause de retard correspond aux trains à l'heure (`On Time`).
* **Ingénierie de variables :** Création de la colonne `Trajet` (`Departure Station` - `Arrival Destination`), calcul de la durée exacte du retard en minutes, et extraction du jour et de l'heure de départ.

### 2. Calcul et audit des indicateurs (SQLite)
Chargement du jeu nettoyé (`railway_clean.csv`) dans une base SQLite pour écrire les requêtes de référence de chaque KPI avant toute visualisation :
* Taux de ponctualité, de retard et d'annulation rapportés au total des billets.
* Répartition des causes et taux de demande de remboursement rapportés **uniquement aux billets retardés ou annulés** (évitant le biais de dilution sur les trains à l'heure).
* Classement des trajets par revenu généré et par taux de retard.

### 3. Modélisation et visualisation (Power BI)
Conception d'un rapport interactif en trois pages, filtrable par **Mois**, **Type de billet** (*Advance, Off-Peak, Anytime*), **Classe** (*Standard, First Class*) et **Canal d'achat** (*Online, Station*) :
* **Page 1 — Vue d'ensemble :** KPI globaux, volume mensuel empilé par statut et répartition globale.
* **Page 2 — Retards & Annulations :** Hiérarchie des causes, matrice thermique par jour/heure de départ et classement des trajets les plus touchés (ex. *Manchester Piccadilly – Leeds* avec 143,73 min de retard moyen).
* **Page 3 — Revenus & Remboursements :** Revenu total vs montant exposé (£38,70K), graphique en cascade (Waterfall) par statut et matrice de corrélation *Revenu vs Taux de retard* par trajet.

*Chaque mesure DAX a été comparée aux sorties des requêtes SQLite pour garantir une concordance à 100 %.*

---

## Aperçu du tableau de bord

*(Remplacer les chemins ci-dessous par tes images dans le dossier `captures/`)*

### 1. Vue d'ensemble
![Vue d'ensemble](captures/01_vue_ensemble.png)

### 2. Analyse des retards et annulations
![Retards et annulations](captures/02_retards_annulations.png)

### 3. Revenus et impact des remboursements
![Revenus et remboursements](captures/03_revenus_remboursements.png)

---

## Dictionnaire des données

Chaque ligne correspond à **un billet acheté** (et non à un train ou un voyageur unique).

| Colonne | Description | Exemple |
| :--- | :--- | :--- |
| `Transaction ID` | Identifiant unique de la transaction | `TXN-00124` |
| `Date of Purchase` / `Time` | Date et heure d'achat du billet | `2023-12-08`, `12:41:11` |
| `Purchase Type` | Canal de vente | `Online`, `Station` |
| `Payment Method` | Mode de règlement | `Contactless`, `Credit Card`, `Debit Card` |
| `Railcard` | Carte de réduction appliquée | `Adult`, `Senior`, `Disabled`, `None` |
| `Ticket Class` | Classe du billet | `Standard`, `First Class` |
| `Ticket Type` | Gamme tarifaire | `Advance`, `Off-Peak`, `Anytime` |
| `Price` | Prix payé en livres sterling (£) | `45.50` |
| `Departure Station` | Gare de départ | `London Paddington` |
| `Arrival Destination` | Gare d'arrivée | `Liverpool Lime Street` |
| `Date of Journey` | Date prévue du voyage | `2024-01-15` |
| `Departure Time` | Heure de départ prévue | `11:00:00` |
| `Arrival Time` | Heure d'arrivée prévue | `13:30:00` |
| `Actual Arrival Time` | Heure d'arrivée réelle *(vide si annulé)* | `13:48:00` |
| `Journey Status` | Statut final du trajet | `On Time`, `Delayed`, `Cancelled` |
| `Reason for Delay` | Cause normalisée de perturbation *(vide si à l'heure)* | `Weather`, `Signal Failure`, `Staffing`, `Technical Issue`, `Traffic` |
| `Refund Request` | Demande de remboursement effectuée | `Yes`, `No` |

---

## Structure du dépôt

```text
analyse-ponctualite-ferroviaire/
├── README.md
├── data/
│   ├── railway.csv                    # Données brutes (Kaggle)
│   └── railway_clean.csv              # Données nettoyées et enrichies
├── notebooks/
│   └── 01_exploration_nettoyage.ipynb # Audit qualité, parsing dates et export
├── sql/
│   └── indicateurs.sql                # Requêtes SQLite de calcul et vérification des KPI
├── dashboard/
│   └── ponctualite_ferroviaire.pbix   # Fichier source Power BI
└── captures/                          # Visuels du rapport Power BI