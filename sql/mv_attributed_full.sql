-- =================================================================================
-- MATERIALIZED VIEW: analytics.mv_attributed_orders_full
-- Cel: pełna lista zamówień (z atrybucją i bez) — do analiz Paid vs Organic
-- Autor: [Twoje imię]
-- Data: 2025-10-24
-- =================================================================================

CREATE SCHEMA IF NOT EXISTS analytics;

DROP MATERIALIZED VIEW IF EXISTS analytics.mv_attributed_orders_full;

CREATE MATERIALIZED VIEW analytics.mv_attributed_orders_full AS
WITH candidate AS (
    SELECT
        o.order_id,
        o.user_id,
        o.order_date::date AS order_date,
        o.total_amount,
        s.campaign_id,
        c.channel,
        ROW_NUMBER() OVER (
            PARTITION BY o.order_id
            ORDER BY s.session_date DESC NULLS LAST
        ) AS rn
    FROM public.orders o
    LEFT JOIN public.sessions s
      ON s.user_id = o.user_id
     AND s.campaign_id IS NOT NULL
     AND s.session_date BETWEEN (o.order_date::date - INTERVAL '7 days') AND o.order_date::date
    LEFT JOIN public.campaigns c
      ON s.campaign_id = c.campaign_id
)
SELECT
    o.order_id,
    o.user_id,
    o.order_date,
    o.total_amount,
    c.campaign_id,
    c.channel,
    CASE
        WHEN c.campaign_id IS NULL THEN 'Organic / Unattributed'
        ELSE c.channel
    END AS traffic_source
FROM (
    SELECT *
    FROM candidate
    WHERE rn = 1
) c
RIGHT JOIN public.orders o
  ON o.order_id = c.order_id;

-- Indeksy dla wydajności
CREATE UNIQUE INDEX IF NOT EXISTS mv_attributed_orders_full_pk
    ON analytics.mv_attributed_orders_full (order_id);

CREATE INDEX IF NOT EXISTS mv_attributed_orders_full_campaign_idx
    ON analytics.mv_attributed_orders_full (campaign_id);

CREATE INDEX IF NOT EXISTS mv_attributed_orders_full_channel_idx
    ON analytics.mv_attributed_orders_full (channel);

CREATE INDEX IF NOT EXISTS mv_attributed_orders_full_orderdate_idx
    ON analytics.mv_attributed_orders_full (order_date);
