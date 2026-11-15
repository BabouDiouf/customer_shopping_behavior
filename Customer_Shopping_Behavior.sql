
USE customer_behavior;
GO

SELECT TOP 10 *
FROM customer;


/*---------------------------------------------------------------------------------
   1. Quel chiffre d’affaires total provient des clients hommes et femmes ?
   ------------------------------------------------------------------------------- */

SELECT
    gender,
    SUM(purchase_amount) AS chiffre_affaires
FROM customer
GROUP BY gender;


/*---------------------------------------------------------------------------------
   2. Quels clients ont bénéficié d’une réduction tout en dépensant au moins autant 
        que le montant moyen d’achat de l’ensemble des clients ?
   ------------------------------------------------------------------------------- */

SELECT
    customer_id,
    purchase_amount --montant achat
FROM customer
WHERE discount_applied = 'Yes'
  AND purchase_amount >= (
      SELECT AVG(purchase_amount)
      FROM customer
  );



 /*---------------------------------------------------------------------------------
   3. Quels sont les cinq produits ayant la meilleure note moyenne attribuée par les clients ?
   ------------------------------------------------------------------------------- */

SELECT TOP (5)
    item_purchased, --nom du produit
    ROUND(AVG(CAST(review_rating AS DECIMAL(10, 2))), 2)
        AS note_moyenne_produit
FROM customer
GROUP BY item_purchased
ORDER BY note_moyenne_produit DESC;


 /*---------------------------------------------------------------------------------
   4. Les clients choisissant la livraison Standard dépensent-ils 
        en moyenne autant que ceux choisissant Express ?
   ------------------------------------------------------------------------------- */

SELECT
    shipping_type,
    ROUND(AVG(CAST(purchase_amount AS DECIMAL(10, 2))), 2)
        AS panier_moyen
FROM customer
GROUP BY shipping_type
HAVING shipping_type IN ('Standard', 'Express');


/*---------------------------------------------------------------------------------
   5. Les clients abonnés dépensent-ils davantage que les clients non abonnés, 
        en moyenne et en chiffre d’affaires total ?
   ------------------------------------------------------------------------------- */

SELECT
    subscription_status,
    COUNT(*) AS total_customers,
    ROUND(AVG(CAST(purchase_amount AS DECIMAL(10, 2))), 2)
        AS depense_moyenne,
    SUM(purchase_amount) AS chiffre_affaires
FROM customer
GROUP BY subscription_status
ORDER BY chiffre_affaires DESC, depense_moyenne DESC;


/*---------------------------------------------------------------------------------
   6. Quels sont les cinq produits dont la proportion d'achats avec réduction est la plus élevée ?
   ------------------------------------------------------------------------------- */

SELECT TOP (5)
    item_purchased,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN discount_applied = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS taux_avec_reduction
FROM customer
GROUP BY item_purchased
ORDER BY taux_avec_reduction DESC;


/*---------------------------------------------------------------------------------
   7. Combien de clients appartiennent aux segments « nouveaux », « réguliers » et « fidèles » 
        selon leur nombre d'achats précédents ?
   ------------------------------------------------------------------------------- */

WITH customer_type AS (
    SELECT
        customer_id,
        previous_purchases,
        CASE
            WHEN previous_purchases = 1 THEN 'Nouveau'
            WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Réguliers'
            ELSE 'Fidèle'
        END AS segment_client
    FROM customer
)

SELECT
    segment_client,
    COUNT(*) AS nombre_clients
FROM customer_type
GROUP BY segment_client;

---------- OU 

SELECT
    CASE
        WHEN previous_purchases = 1 THEN 'Nouveau'
        WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Réguliers'
        ELSE 'Fidèle'
    END AS segment_client,
    COUNT(*) AS nombre_clients,
    MIN(previous_purchases) AS achats_minimum,
    MAX(previous_purchases) AS achats_maximum
FROM customer
GROUP BY 
    CASE
        WHEN previous_purchases = 1 THEN 'Nouveau'
        WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Réguliers'
        ELSE 'Fidèle'
    END ; 
  

/*---------------------------------------------------------------------------------
   8. Quels sont les trois produits les plus achetés dans chacune des catégories
   ------------------------------------------------------------------------------- */

WITH item_counts AS (
    SELECT
        category,
        item_purchased,
        COUNT(*) AS total_vente
    FROM customer
    GROUP BY category, item_purchased
),

ranked_items AS (
    SELECT
        category,
        item_purchased,
        total_vente,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY total_vente DESC, item_purchased ASC
        ) AS item_rank
    FROM item_counts
)

SELECT
    item_rank,
    category,
    item_purchased,
    total_vente
FROM ranked_items
WHERE item_rank <= 3
ORDER BY category, item_rank;


/*---------------------------------------------------------------------------------
   9. Parmis les clients ayant effectué plus de cinq achats précédents, 
        combien sont abonnés et combien ne le sont pas ?
   ------------------------------------------------------------------------------- */

SELECT
    subscription_status,
    COUNT(customer_id) AS clients_reguliers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

SELECT
    subscription_status,
    COUNT(*) AS nombre_clients,
    SUM(
        CASE
            WHEN previous_purchases > 5 THEN 1
            ELSE 0
        END
    ) AS clients_reguliers,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN previous_purchases > 5 THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS taux_clients_reguliers
FROM customer
GROUP BY subscription_status;


/*---------------------------------------------------------------------------------
   10. Quelles tranches d'âge contribuent le plus au chiffre d'affaires total ?
   ------------------------------------------------------------------------------- */

SELECT
    age_group,
    SUM(purchase_amount) AS chiffre_affaires
FROM customer
GROUP BY age_group
ORDER BY chiffre_affaires DESC;


/*---------------------------------------------------------------------------------
    Création de vue a importer dans Power BI
   ------------------------------------------------------------------------------- */

GO

CREATE OR ALTER VIEW vw_customer_overview AS
SELECT
    customer_id,
    age,
    age_group,
    gender,
    category,
    purchase_amount,
    season,
    subscription_status,
    discount_applied,
    payment_method,
    frequency_of_purchases,
    size,
    location,
    review_rating,
    previous_purchases
FROM dbo.customer;

GO

SELECT TOP 10 *
FROM dbo.vw_customer_overview;


/*---------------------------------------------------------------------------------

                ANALYSE DES ACHATS

   ------------------------------------------------------------------------------- */

SELECT
    COUNT(*) AS nombre_lignes,
    COUNT(DISTINCT customer_id) AS clients_distincts,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS ages_manquants,
    SUM(CASE WHEN purchase_amount IS NULL THEN 1 ELSE 0 END) AS montants_manquants
FROM customer;

-- Par catégorie
SELECT
    category,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    AVG(purchase_amount) AS panier_moyen
FROM customer
GROUP BY category
ORDER BY chiffre_affaires DESC;


-- Par status de souscription
SELECT
    subscription_status,
    COUNT(*) AS nombre_clients,
    ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS montant_moyen_achat,
    ROUND(AVG(CAST(review_rating AS FLOAT)), 2) AS note_moyenne,
    SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)
        AS achats_avec_remise
FROM customer
GROUP BY subscription_status
ORDER BY montant_moyen_achat DESC;


-- Par moyen de paiement
SELECT
    payment_method,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY payment_method
ORDER BY nombre_achats DESC;


-- Par tranche d'age
SELECT
    age_group,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY age_group
ORDER BY chiffre_affaires DESC;


-- Par produit
SELECT
    item_purchased,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY item_purchased
ORDER BY chiffre_affaires DESC;


-- Par saison
SELECT
    season,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY season
ORDER BY chiffre_affaires DESC;


-- Par remise
SELECT
    discount_applied,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY discount_applied
ORDER BY chiffre_affaires DESC;


-- Selon la fréquence déclarée des achats
SELECT
    frequency_of_purchases,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY frequency_of_purchases
ORDER BY nombre_achats DESC;


-- Selon la taille des vêtements
SELECT
    size,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY size
ORDER BY nombre_achats DESC;


-- Selon le genre
SELECT
    gender,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY gender
ORDER BY chiffre_affaires DESC;


-- Selon la localisation
SELECT
    location,
    COUNT(*) AS nombre_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS FLOAT)), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY location
ORDER BY chiffre_affaires DESC;


-- selon le codes promotionnel
SELECT
    discount_applied,
    COUNT(*) AS nombre_achats,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS pourcentage_achats,
    SUM(purchase_amount) AS chiffre_affaires,
    ROUND(
        AVG(CAST(purchase_amount AS DECIMAL(10, 2))), 2
    ) AS montant_moyen_achat
FROM customer
GROUP BY discount_applied
ORDER BY nombre_achats DESC;


/*---------------------------------------------------------------------------------
  Construire une synthèse des KPI
   ------------------------------------------------------------------------------- */

SELECT
    COUNT(*) AS nombre_achats,
    COUNT(DISTINCT customer_id) AS nombre_clients,
    SUM(purchase_amount) AS chiffre_affaires_total,
    ROUND(
        AVG(CAST(purchase_amount AS DECIMAL(10, 2))), 2
    ) AS montant_moyen_achat,
    MIN(purchase_amount) AS montant_minimum,
    MAX(purchase_amount) AS montant_maximum
FROM customer;


