#!/usr/bin/env python
# coding: utf-8

# # Préparation et nettoyage des données

# In[74]:


# Importer la bibliothèque Pandas
import pandas as pd

# Lire le fichier CSV et stocker son contenu dans un DataFrame nommé df
df = pd.read_csv('customer_shopping_behavior.csv')


# In[75]:


# Afficher les cinq premières lignes du DataFrame
df.head()


# In[76]:


# Afficher les informations générales du DataFrame :
df.info()


# In[77]:


# Calculer des statistiques descriptives sur les colonnes du dataset
# include='all' demande à Pandas d'inclure aussi les colonnes non numériques
df.describe(include='all')


# In[78]:


# Compter le nombre de valeurs manquantes dans chaque colonne
df.isnull().sum()


# In[79]:


# Pour chaque catégorie de produits, calculer la médiane des notes des clients
# Remplacer ensuite les notes manquantes par la médiane de leur catégorie
df['Review Rating'] = (
    df.groupby('Category')['Review Rating']
      .transform(lambda x: x.fillna(x.median()))
)


# In[80]:


# Vérifier le nombre de valeurs manquantes après le remplacement
df.isnull().sum()


# In[81]:


# Convertir tous les noms de colonnes en minuscules
df.columns = df.columns.str.lower()

# Remplacer les espaces par des underscores (_)
# Cela rend les noms plus pratiques à utiliser dans le code Python
df.columns = df.columns.str.replace(' ', '_')

# Afficher les noms de colonnes après transformation
df.columns


# In[82]:


# Renommer la colonne pour obtenir un nom plus court et plus lisible
df = df.rename(columns={
    'purchase_amount_(usd)': 'purchase_amount'
})

# Afficher les noms de colonnes pour vérifier le résultat
df.columns


# In[83]:


# Définir les étiquettes des quatre groupes d'âge
labels = ['Young Adult', 'Adult', 'Middle-aged', 'Senior']

# Répartir les âges en quatre groupes contenant approximativement le même nombre d'observations
# Chaque groupe reçoit l'étiquette correspondante dans labels
df['age_group'] = pd.qcut(
    df['age'],
    q=4,
    labels=labels
)

# Afficher l'âge et le groupe attribué pour les dix premières lignes
df[['age', 'age_group']].head(10)


# In[84]:


# Associer chaque fréquence d'achat à un nombre approximatif de jours
# Ce dictionnaire permettra de convertir les catégories textuelles en valeurs numériques utilisables pour l'analyse
frequency_mapping = {
    'Fortnightly': 14,
    'Weekly': 7,
    'Monthly': 30,
    'Quarterly': 90,
    'Bi-Weekly': 14,
    'Annually': 365,
    'Every 3 Months': 90
}


# In[85]:


# Créer une nouvelle colonne en remplaçant chaque fréquence textuelle par le nombre de jours correspondant
df['purchase_frequency_days'] = (
    df['frequency_of_purchases'].map(frequency_mapping)
)

# Comparer les valeurs numériques obtenues aux fréquences d'origine
df[['purchase_frequency_days', 'frequency_of_purchases']].head(10)


# In[86]:


# Vérifier les fréquences d'achat qui n'ont pas été converties
frequences_non_converties = df.loc[
    df['purchase_frequency_days'].isna(),
    'frequency_of_purchases'
].unique()

print("Fréquences non converties :", frequences_non_converties)


# In[87]:


# Afficher les valeurs des colonnes indiquant l'utilisation d'une réduction et d'un code promotionnel
df[['discount_applied', 'promo_code_used']].head(10)


# In[88]:


# Comparer les deux colonnes ligne par ligne
# La comparaison renvoie True lorsque les deux valeurs sont identiques
# .all() renvoie True uniquement si toutes les comparaisons sont vraies
(df['discount_applied'] == df['promo_code_used']).all()


# In[89]:


# Supprimer la colonne promo_code_used, considérée comme redondante après avoir vérifié qu'elle contient les mêmes valeurs que discount_applied
df = df.drop('promo_code_used', axis=1)

# Afficher les colonnes restantes pour vérifier la suppression
df.columns


# # Connexion facultative à Microsoft SQL Server

# In[91]:


from sqlalchemy import create_engine
from urllib.parse import quote_plus

# Paramètres de connexion
host = "localhost"
database = "customer_behavior"
driver = "ODBC Driver 17 for SQL Server"

# Construire la chaîne de connexion avec l'authentification Windows
connection_string = (
    f"DRIVER={{{driver}}};"
    f"SERVER={host};"
    f"DATABASE={database};"
    "Trusted_Connection=yes;"
)

# Encoder la chaîne pour SQLAlchemy
connection_url = (
    "mssql+pyodbc:///?odbc_connect="
    + quote_plus(connection_string)
)

# Créer le moteur de connexion
engine = create_engine(connection_url)


# In[92]:


# Vérifier que la connexion à SQL Server fonctionne.
with engine.connect() as connection:
    resultat = connection.exec_driver_sql(
        "SELECT @@SERVERNAME AS server_name, DB_NAME() AS database_name"
    )
    print(resultat.fetchone())


# In[93]:


with engine.connect() as connection:
    resultat = connection.exec_driver_sql(
        "SELECT CAST(@@VERSION AS NVARCHAR(4000)) AS version_complete;"
    )
    print(resultat.fetchone())


# In[94]:


# Transférer le DataFrame df vers SQL Server.
# Si la table customer existe déjà, l'importation sera interrompue.
df.to_sql(
    name="customer",
    con=engine,
    if_exists="fail",
    index=False
)

print("Importation terminée.")


# In[97]:


# Compter les lignes de la table SQL Server.
with engine.connect() as connection:
    resultat = connection.exec_driver_sql(
        "SELECT COUNT(*) FROM dbo.customer;"
    )
    nombre_lignes = resultat.scalar_one()

print("Lignes dans le DataFrame :", len(df))
print("Lignes dans SQL Server :", nombre_lignes)


# In[99]:


engine.dispose()

