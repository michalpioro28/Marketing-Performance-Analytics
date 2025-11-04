-- ===============================================================
-- Tworzymy model danych dla analizy marketingowej
-- ===============================================================

CREATE SCHEMA IF NOT EXISTS public;

-- Użytkownicy
DROP TABLE IF EXISTS public.users CASCADE;
CREATE TABLE public.users (
    user_id SERIAL PRIMARY KEY,
    user_name TEXT,
    email TEXT,
    registration_date DATE
);

-- Sesje
DROP TABLE IF EXISTS public.sessions CASCADE;
CREATE TABLE public.sessions (
    session_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES public.users(user_id),
    campaign_id INT,
    session_date DATE,
    device TEXT,
    source TEXT,
    medium TEXT
);

-- Zamówienia
DROP TABLE IF EXISTS public.orders CASCADE;
CREATE TABLE public.orders (
    order_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES public.users(user_id),
    order_date DATE,
    total_amount NUMERIC(18,2)
);

-- Kampanie marketingowe
DROP TABLE IF EXISTS public.campaigns CASCADE;
CREATE TABLE public.campaigns (
    campaign_id SERIAL PRIMARY KEY,
    campaign_name TEXT,
    channel TEXT,
    spend NUMERIC(18,2),
    start_date DATE,
    end_date DATE
);
