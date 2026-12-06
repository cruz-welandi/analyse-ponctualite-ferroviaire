-- Indicateur : Nombre de billets
SELECT COUNT(*) as number_ticket 
FROM train_cleaned;

-- Indicateur : Renevu total
SELECT SUM(price) as total_revenue
FROM train_cleaned;

-- Indicateur : Taux de ponctualité (%)
SELECT 
    (SUM(CASE WHEN journey_status = 'On Time' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as punctuality_rate
FROM train_cleaned;

-- Indicateur : Taux de retard (%)
SELECT 
    (SUM(CASE WHEN journey_status = 'Delayed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as delay_rate
FROM train_cleaned;

-- Indicateur : Taux d'annulation (%)
SELECT 
    (SUM(CASE WHEN journey_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as cancellation_rate
FROM train_cleaned;

-- Indicateur : Retard moyen (minutes)
SELECT AVG(delay_in_minutes) as average_delay
FROM train_cleaned;

-- Indicateur : Répartition des causes (%)
SELECT 
    (SUM(CASE WHEN reason_for_delay = 'No Delay' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as no_delay_rate,
    (SUM(CASE WHEN reason_for_delay = 'Technical Issue' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as mechanical_issue_rate,
    (SUM(CASE WHEN reason_for_delay = 'Weather' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as weather_rate,
    (SUM(CASE WHEN reason_for_delay = 'Signal Failure' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as signal_failure_rate,
    (SUM(CASE WHEN reason_for_delay = 'Staffing' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as staffing_rate,
    (SUM(CASE WHEN reason_for_delay = 'Traffic' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as traffic_rate
FROM train_cleaned;

--SELECT DISTINCT journey 
--FROM train_cleaned;

-- Indicateur : Revenu par trajet ($)
SELECT journey, SUM(price) as revenue_per_journey
FROM train_cleaned
GROUP BY journey;

-- Indicateur : Taux de retard par trajet (%)
SELECT journey,
    (SUM(CASE WHEN journey_status = 'Delayed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as delay_rate
FROM train_cleaned
GROUP BY journey;

-- Indicateur : Taux de demande de remboursement (%)
SELECT (
    SUM(CASE WHEN refund_request = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)
) as refund_request_rate
FROM train_cleaned
WHERE journey_status NOT LIKE 'On Time'

-- Indicateur : Montant exposé aux remboursement ($)
SELECT SUM(price) as exposed_amount
FROM train_cleaned
WHERE refund_request = 'Yes';
