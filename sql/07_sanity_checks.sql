-- ===============================================================
-- Cel: sprawdzenie danych po utworzeniu widoków
-- ===============================================================

-- liczba wierszy w głównych tabelach
SELECT
    'users' AS table_name, COUNT(*) AS row_count FROM public.users
UNION ALL
SELECT 'sessions', COUNT(*) FROM public.sessions
UNION ALL
SELECT 'orders', COUNT(*) FROM public.orders
UNION ALL
SELECT 'campaigns', COUNT(*) FROM public.campaigns
UNION ALL
SELECT 'ad_events', COUNT(*) FROM public.ad_events;

-- czy wszystkie widoki zwracają dane
SELECT 'mv_attributed_orders' AS view_name, COUNT(*) AS row_count FROM analytics.mv_attributed_orders
UNION ALL
SELECT 'v_campaign_performance', COUNT(*) FROM analytics.v_campaign_performance
UNION ALL
SELECT 'mv_monthly_channel', COUNT(*) FROM analytics.mv_monthly_channel;

-- sanity check wartości (czy nie ma NULL, ujemnych kwot itp.)
SELECT
    SUM(CASE WHEN total_amount < 0 THEN 1 ELSE 0 END) AS negative_orders,
    SUM(CASE WHEN spend < 0 THEN 1 ELSE 0 END) AS negative_spend,
    SUM(CASE WHEN total_amount IS NULL THEN 1 ELSE 0 END) AS null_revenue
FROM public.orders
LEFT JOIN public.campaigns USING (campaign_id);

-- suma przychodu i wydatków
SELECT
    ROUND(SUM(total_amount), 2) AS total_revenue_orders,
    ROUND(SUM(spend), 2) AS total_spend_campaigns
FROM public.orders, public.campaigns;

-- top 5 kampanii według ROAS
SELECT
    campaign_name,
    channel,
    conversions,
    revenue,
    spend,
    roas
FROM analytics.v_campaign_performance
ORDER BY roas DESC NULLS LAST
LIMIT 5;

-- podgląd trendów miesięcznych (czy dane się grupują)
SELECT
    month,
    channel,
    orders,
    revenue,
    spend,
    roas
FROM analytics.mv_monthly_channel
ORDER BY month, channel
LIMIT 10;
