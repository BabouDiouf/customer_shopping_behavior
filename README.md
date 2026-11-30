# Customer Shopping Behavior Analysis

## 1. Présentation du projet

📊 Présentation PowerPoint : [Consulter la présentation complète du projet (PDF)](./_Présentation_du_Projet.pdf)

### Contexte métier

Ce projet porte sur l'analyse des comportements d'achat des clients d'une enseigne de distribution à partir d'un jeu de données de 3 900 observations.

L'objectif est d'exploiter les données avec Python, SQL Server et Power BI afin d'identifier les habitudes d'achat, d'étudier les performances commerciales et de dégager des enseignements utiles à la prise de décision.

Le projet couvre plusieurs étapes du processus d'analyse de données : préparation, nettoyage, exploration, analyse SQL et visualisation interactive.

### Aperçu du projet

Découvrez une démonstration du tableau de bord interactif réalisé avec Power BI.

![Démo du projet Customer Shopping Behavior](./_demo.gif)

**Capture du tableau de bord Power BI**

![Dashboard Customer Shopping Behavior](./Capture_Ecran.PNG)

## 2. Objectifs du projet

- Analyser les habitudes et les comportements d'achat des clients.
- Étudier la répartition du chiffre d'affaires selon les caractéristiques des clients.
- Comparer les comportements des clients abonnés et non abonnés.
- Évaluer la place des réductions dans les achats.
- Étudier la fidélité des clients à partir de leur historique d'achats.
- Concevoir un tableau de bord interactif permettant d'explorer les indicateurs commerciaux.

## 3. Source et description des données

**Source :** [Customer Shopping Trends Dataset – Kaggle](https://www.kaggle.com/datasets/iamsouravbanerjee/customer-shopping-trends-dataset)

**Auteur :** Sourav Banerjee

Le dataset contient 3 900 observations relatives aux comportements d'achat des clients.

Les données couvrent notamment :
- Les caractéristiques démographiques des clients.
- Les catégories et produits achetés.
- Les montants des achats.
- Les réductions et codes promotionnels.
- Les méthodes de paiement et de livraison.
- Les habitudes et fréquences d'achat.
- L'historique des achats et les notes attribuées aux produits.

*Le fichier CSV source est à télécharger depuis Kaggle. Il n'est pas distribué dans ce dépôt tant que les conditions de redistribution de sa licence ne sont pas confirmées.*

## 4. Outils et technologies

| Technologie | Utilisation |
|---|---|
| Python | Préparation et nettoyage des données |
| Pandas | Manipulation et transformation des données |
| Jupyter Notebook | Documentation des étapes d'analyse |
| SQL Server | Stockage et analyse des données |
| SQL | Requêtes d'analyse et agrégations |
| Power BI | Création du tableau de bord interactif |
| DAX | Calcul des indicateurs et mesures analytiques |
| Power Query | Vérification et préparation des données dans Power BI |

## 5. Préparation et nettoyage des données avec Python

Le travail de préparation a été réalisé avec Pandas.

Les principales opérations effectuées sont :

- Exploration initiale du dataset.
- Analyse des valeurs manquantes.
- Remplacement des notes manquantes par la médiane de leur catégorie de produits.
- Normalisation des noms de colonnes.
- Renommage de certaines variables pour faciliter leur exploitation.
- Création de groupes d'âge à l'aide de `pd.qcut()`.
- Conversion des fréquences d'achat en nombres approximatifs de jours.
- Vérification de la cohérence entre les colonnes `discount_applied` et `promo_code_used`.
- Suppression de la colonne redondante après validation.

## 6. Analyse avec SQL Server

Les données préparées ont été transférées dans une base SQL Server nommée `customer_behavior`.

La table principale est `dbo.customer`.

Les analyses SQL portent notamment sur :

- Le chiffre d'affaires selon le genre et les groupes d'âge.
- Les performances des catégories et produits.
- Les comportements des clients abonnés et non abonnés.
- Les achats avec et sans réduction.
- Les habitudes d'achat et la fidélité des clients.
- Les préférences en matière de livraison.
- Les notes attribuées aux produits.

Une vue SQL, `dbo.vw_customer_overview`, permet également de centraliser les informations utiles à l'analyse.

## 7. Visualisation et analyse avec Power BI

Le rapport Power BI est construit sur une page interactive.

Il intègre notamment :

- Des indicateurs clés de performance (KPI).
- Des mesures DAX pour analyser le chiffre d'affaires, les achats, les clients, les abonnements et les réductions.
- Des paramètres de champs permettant de modifier dynamiquement les indicateurs et les dimensions analysés.
- Des info-bulles personnalisées apportant des informations complémentaires lors de l'interaction avec les visuels.
- Des segments interactifs permettant de filtrer les analyses selon plusieurs caractéristiques des clients et des achats.

Cette conception permet d'explorer différentes perspectives commerciales sans multiplier les pages du rapport.

### Livrables complémentaires

Le dépôt contient également :

- Une démonstration animée du tableau de bord (`_demo.gif`).
- Une capture d'écran du rapport Power BI (`Capture_Ecran.PNG`).
- Une présentation PDF détaillant le contexte, la méthodologie, les analyses et les principaux résultats du projet (`_Présentation_du_Projet.pdf`).

## 8. Principaux résultats de l'analyse

Quelques résultats issus de l'analyse :

| Indicateur | Résultat |
|---|---:|
| Nombre de clients | 3 900 |
| Chiffre d'affaires total | 233 081 $ |
| Panier moyen | 59,76 $ |
| Clients abonnés | 1 053 |
| Taux de clients abonnés | 26,99 % |
| Achats avec réduction | 1 677 |
| Taux d'achats avec réduction | 43 % |
| Clients fidèles (plus de 5 achats précédents) | 3 476 |
| Taux de clients fidèles | 89,13 % |

### Quelques enseignements métier

- Les clients non abonnés génèrent davantage de chiffre d'affaires en valeur absolue, principalement parce qu'ils sont plus nombreux.
- Le panier moyen des clients abonnés (59,49 $) est très proche de celui des non-abonnés (59,87 $).
- Les achats avec réduction présentent un panier moyen de 59,28 $, contre 60,13 $ pour les achats sans réduction.
- Les clients ayant effectué plus de cinq achats précédents représentent 89,13 % de la clientèle.

Ces résultats sont descriptifs et ne permettent pas, à eux seuls, d'établir des relations de causalité.

## 9. Structure du projet

```text
customer_shopping_behavior/

    customer_shopping_behavior.ipynb
    customer_shopping_behavior.py
    Customer_Shopping_Behavior.sql
    Customer_Shopping_Behavior_Analysis.pbix
    
    requirements.txt
    requirements-sql.txt
    .gitignore
    README.md
```

Le fichier CSV source est téléchargé séparément depuis Kaggle.

## 10. Installation et reproduction du projet

### Prérequis

- Python 3.14 ou version compatible avec les dépendances.
- Jupyter Notebook.
- SQL Server.
- Power BI Desktop (pour consulter ou modifier le rapport).

### Installation des dépendances Python

Cloner le dépôt :

```bash
git clone https://github.com/BabouDiouf/customer-shopping-behavior.git
cd customer-shopping-behavior
```

Créer un environnement virtuel :

```bash
python -m venv .venv
```

Activer l'environnement sous Windows :

```powershell
.venv\Scripts\activate
```

Installer les dépendances :

```bash
pip install -r requirements.txt
```

Pour utiliser également la connexion à SQL Server :

```bash
pip install -r requirements-sql.txt
```

Un pilote ODBC SQL Server compatible doit être installé sur le système.

### Préparation des données

Télécharger le fichier `customer_shopping_behavior.csv` depuis la page Kaggle et le placer à la racine du projet.

Ouvrir ensuite le notebook :

```bash
jupyter notebook customer_shopping_behavior.ipynb
```

### Analyse SQL Server

Créer la base de données `customer_behavior`, puis exécuter le script `Customer_Shopping_Behavior.sql` dans SQL Server Management Studio.

La connexion Python à SQL Server utilise l'authentification Windows dans la configuration actuelle du projet.

### Rapport Power BI

Ouvrir `Customer_Shopping_Behavior_Analysis.pbix` avec Power BI Desktop.

Si nécessaire, adapter la source de données à l'environnement SQL Server local.

## 11. Auteur

**Babou Diouf**

Data Analyst | Business Intelligence

Compétences : Python, SQL Server, Power BI, DAX, Pandas.

[LinkedIn](https://linkedin.com/in/baboudiouf)

[GitHub](https://github.com/BabouDiouf)

