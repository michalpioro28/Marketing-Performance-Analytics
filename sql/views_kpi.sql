-- ==============================================================
-- Plik: 04_views_kpi.sql
-- Cel: Widoki z głównymi KPI marketingowymi
-- ==============================================================

-- 1️⃣ Wydajność kampanii
DROP VIEW IF EXISTS analytics.vw_campaign_performance;
CREATE VIEW analytics.vw_campaign_performance AS
SELECT
    c.campaign_id,
    c.campaign_name,
    c.channel,
    COUNT(DISTINCT s.session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS conversions,
    COALESCE(SUM(o.total_amount), 0)::numeric(18,2) AS revenue,
    COALESCE(c.spend, 0)::numeric(18,2) AS spend,
    ROUND(COALESCE(SUM(o.total_amount), 0)::numeric / NULLIF(c.spend, 0), 2) AS roas,
    ROUND(COUNT(DISTINCT o.order_id)::numeric / NULLIF(COUNT(DISTINCT s.session_id), 0) * 100, 2) AS conversion_rate_pct
FROM public.campaigns c
LEFT JOIN public.sessions s ON s.campaign_id = c.campaign_id
LEFT JOIN public.orders o ON o.user_id = s.user_id
GROUP BY c.campaign_id, c.campaign_name, c.channel, c.spend;

-- 2️⃣ Wydajność kanałów
DROP VIEW IF EXISTS analytics.vw_channel_performance;
CREATE VIEW analytics.vw_channel_performance AS
SELECT
    c.channel,
    COALESCE(SUM(c.spend), 0)::numeric(18,2) AS total_spend,
    COUNT(DISTINCT s.session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS conversions,
    COALESCE(SUM(o.total_amount), 0)::numeric(18,2) AS revenue,
    ROUND(COALESCE(SUM(o.total_amount), 0)::numeric / NULLIF(SUM(c.spend), 0), 2) AS roas,
    ROUND(COUNT(DISTINCT o.order_id)::numeric / NULLIF(COUNT(DISTINCT s.session_id), 0) * 100, 2) AS conversion_rate_pct
FROM public.campaigns c
LEFT JOIN public.sessions s ON s.campaign_id = c.campaign_id
LEFT JOIN public.orders o ON o.user_id = s.user_id
GROUP BY c.channel
ORDER BY roas DESC NULLS LAST;

-- 3️⃣ KPI globalne
DROP VIEW IF EXISTS analytics.vw_kpi_global;
CREATE VIEW analytics.vw_kpi_global AS
SELECT
    COALESCE(SUM(o.total_amount), 0)::numeric(18,2) AS total_revenue,
    COALESCE(SUM(c.spend), 0)::numeric(18,2) AS total_spend,
    ROUND(COALESCE(SUM(o.total_amount), 0)::numeric / NULLIF(SUM(c.spend), 0), 2) AS roas,
    ROUND(COUNT(DISTINCT o.order_id)::numeric / NULLIF(COUNT(DISTINCT s.session_id), 0) * 100, 2) AS conversion_rate_pct
FROM public.campaigns c
LEFT JOIN public.sessions s ON s.campaign_id = c.campaign_id
LEFT JOIN public.orders o ON o.user_id = s.user_id;
