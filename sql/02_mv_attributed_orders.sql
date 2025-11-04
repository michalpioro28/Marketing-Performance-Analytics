-- =================================================================================
-- Cel: przypisanie zamówień do kampanii (last click, okno 7dni)
-- Każde zamówienie przypisane maksymalnie do jednej kampanii
-- =================================================================================
CREATE SCHEMA IF NOT EXISTS analytics;

DROP MATERIALIZED VIEW IF EXISTS analytics.mv_attributed_orders;

CREATE MATERIALIZED VIEW analytics.mv_attributed_orders AS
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
    JOIN public.sessions s
      ON s.user_id = o.user_id
     AND s.campaign_id IS NOT NULL
     AND s.session_date BETWEEN (o.order_date::date - INTERVAL '7 days') AND o.order_date::date
    LEFT JOIN public.campaigns c
      ON s.campaign_id = c.campaign_id
)
SELECT
    order_id,
    user_id,
    order_date,
    total_amount,
    campaign_id,
    channel
FROM candidate
WHERE rn = 1;

-- indeksy
CREATE UNIQUE INDEX IF NOT EXISTS mv_attributed_orders_pk ON analytics.mv_attributed_orders (order_id);
CREATE INDEX IF NOT EXISTS mv_attributed_orders_campaign_idx ON analytics.mv_attributed_orders (campaign_id);
CREATE INDEX IF NOT EXISTS mv_attributed_orders_channel_idx ON analytics.mv_attributed_orders (channel);
CREATE INDEX IF NOT EXISTS mv_attributed_orders_orderdate_idx ON analytics.mv_attributed_orders (order_date);
