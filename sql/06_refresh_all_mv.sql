-- ===============================================================
-- Cel: Odświeżenie wszystkich materialized views w projekcie
-- ===============================================================


REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_attributed_orders;
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_channel;

