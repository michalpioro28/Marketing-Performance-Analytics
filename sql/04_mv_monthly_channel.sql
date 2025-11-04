-- ===============================================================
-- Cel: miesięczny przychód i koszty per kanał (po atrybucji)
-- ===============================================================

CREATE SCHEMA IF NOT EXISTS analytics;
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_monthly_channel;

CREATE MATERIALIZED VIEW analytics.mv_monthly_channel AS
SELECT
    DATE_TRUNC('month', ao.order_date)::date AS month,
    c.channel,
    COUNT(DISTINCT ao.order_id) AS orders,
    COALESCE(SUM(ao.total_amount), 0)::numeric(18,2) AS revenue,

    -- proporcjonalne rozdzielenie wydatków kampanii po dniach jej trwania
    COALESCE(SUM(
        CASE 
            WHEN ao.order_date BETWEEN c.start_date AND c.end_date 
            THEN c.spend / NULLIF(EXTRACT(DAY FROM (c.end_date::timestamp - c.start_date::timestamp)) + 1, 0)
            ELSE 0 
        END
    ), 0)::numeric(18,2) AS spend_monthly_est,

    ROUND(
        COALESCE(SUM(ao.total_amount), 0)::numeric /
        NULLIF(
            COALESCE(SUM(
                CASE 
                    WHEN ao.order_date BETWEEN c.start_date AND c.end_date 
                    THEN c.spend / NULLIF(EXTRACT(DAY FROM (c.end_date::timestamp - c.start_date::timestamp)) + 1, 0)
                    ELSE 0 
                END
            ), 0),
        0),
    2) AS roas

FROM analytics.mv_attributed_orders ao
LEFT JOIN public.campaigns c 
    ON ao.campaign_id = c.campaign_id
GROUP BY 1, 2
ORDER BY month, c.channel;

-- Indeksy dla wydajności
CREATE UNIQUE INDEX mv_monthly_channel_idx ON analytics.mv_monthly_channel (month, channel);
CREATE INDEX mv_monthly_channel_channel_idx ON analytics.mv_monthly_channel (channel);
CREATE INDEX mv_monthly_channel_month_idx ON analytics.mv_monthly_channel (month);
