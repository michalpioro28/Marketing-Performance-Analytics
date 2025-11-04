-- ===============================================================
-- Cel: Indeksy przyspieszające analizy i odświeżanie
-- ===============================================================


CREATE INDEX IF NOT EXISTS idx_orders_user_date
  ON public.orders (user_id, order_date);

CREATE INDEX IF NOT EXISTS idx_sessions_user_campaign
  ON public.sessions (user_id, campaign_id);

CREATE INDEX IF NOT EXISTS idx_sessions_date
  ON public.sessions (session_date);

CREATE INDEX IF NOT EXISTS idx_mv_attributed_orders_campaign
  ON analytics.mv_attributed_orders (campaign_id);

CREATE INDEX IF NOT EXISTS idx_mv_monthly_channel_month
  ON analytics.mv_monthly_channel (month);

CREATE INDEX IF NOT EXISTS idx_mv_monthly_channel_channel
  ON analytics.mv_monthly_channel (channel);
