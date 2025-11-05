# 📣 Marketing Campaign Performance — Analiza efektywności kampanii (End-to-End)

**Autor:** Michał Pióro · **Rok:** 2025  

---

## 🚀 TL;DR
Projekt pokazuje kompletny, praktyczny pipeline analityki marketingowej: od czyszczenia danych, przez model analityczny w PostgreSQL (views + materialized views), aż po gotowy dashboard w Power BI.  

🎯 **Cel:** zmierzyć skuteczność kampanii (ROAS, CPA, conversion rate) oraz zbudować solidny, powtarzalny model danych do raportowania marketingowego.  

Unikalne elementy projektu:
- Model atrybucji **last-click (7 dni)** w SQL
- Widoki preagregowane (`mv_attributed_orders`, `mv_monthly_channel`) zoptymalizowane pod Power BI
- Wrappery gotowe do importu do Power BI (unikamy ciężkich joinów w desktopie).

---

## 🛠️ Tech Stack
- **Python** — pandas, EDA, ETL-scripts  
- **PostgreSQL** — tabele, widoki, indeksy  
- **Power BI** — Import Mode, DAX, drillthrough, UX design 
- **Narzędzia dev:** Git, DBeaver / pgAdmin, VS Code

---

## 📊 Krótki opis

Projekt BI w obszarze **digital marketing**, oparty na syntetycznych danych (~10k użytkowników, ~4k zamówień, ~12 kampanii).  

Prezentuje kompletny **end-to-end pipeline**:
1. **ETL & Data Cleaning (Python)** – kontrola danych wejściowych.  
2. **Warstwa analityczna (PostgreSQL)** – model danych, atrybucja last-click.  
3. **Dashboard (Power BI)** – KPI, kanały marketingowe, kampanie, zachowania użytkowników.

Dane zostały **wygenerowane syntetycznie** na potrzeby projektu.

---

### 🧠 Warstwa analityczna (SQL / PostgreSQL)

Przykładowe zapytanie — atrybucja last-click (7 dni):

```sql
CREATE MATERIALIZED VIEW analytics.mv_attributed_orders AS
WITH order_attribution AS (
  SELECT
    o.order_id, o.user_id, o.order_date::date, o.total_amount,
    s.campaign_id,
    ROW_NUMBER() OVER (
      PARTITION BY o.order_id ORDER BY s.session_date DESC
    ) AS rn
  FROM public.orders o
  LEFT JOIN public.sessions s
    ON s.user_id = o.user_id
   AND s.campaign_id IS NOT NULL
   AND s.session_date BETWEEN o.order_date::date - INTERVAL '7 days' AND o.order_date::date
)
SELECT
  a.order_id, a.user_id, a.order_date, a.total_amount,
  c.campaign_id, c.channel
FROM order_attribution a
LEFT JOIN public.campaigns c ON a.campaign_id = c.campaign_id
WHERE rn = 1;
```

---

### 💡 Dashboard (Power BI)
Dashboard zawiera 4 główne strony:
1. **Overview** - KPI, trendy czasowe, ROAS
2. **Kanały** - przychody i wydatki na kanał, trend ROAS
3. **Kampanie** - Top kampanii wg przychodu i ROAS, tabela szczegółowa
4. **Użytkownicy** - zachowania, konwersje


---

## 🖼️ Demo / Screenshots

Pliki znajdują się w katalogu `powerbi/screenshots/`:

### 📌 Strona 1: Overview
![Overview](powerbi/screenshots/01_Overview.png)

---

### 📌 Strona 2: Kanały
![Kanały](powerbi/screenshots/02_Channels.png)

---

### 📌 Strona 3: Kampanie
![Kampanie](powerbi/screenshots/03_Campaigns.png)

---

### 📌 Strona 4: Użytkownicy
![Użytkownicy](powerbi/screenshots/04_Users.png)

---

### 📐 Przykładowe miary DAX 

```dax
Przychód = SUM('mv_attributed_orders'[total_amount])
Zamówienia = DISTINCTCOUNT('mv_attributed_orders'[order_id])
Wydatki = SUM('mv_monthly_channel'[spend_monthly_est])
ROAS = DIVIDE([Przychód], [Wydatki])
AOV = DIVIDE([Przychód], [Zamówienia])
Conversion Rate = DIVIDE([Zamówienia], DISTINCTCOUNT('v_dim_users'[user_id]))
```

---

## ⚙️ Quick Start

1. Sklonuj repo:
```bash
git clone <repo>
pip install -r requirements.txt
```
2. Załaduj strukturę SQL i sample data do PostgreSQL:
```bash
psql -d your_database -f sql/01_schema.sql
psql -d your_database -f sql/02_mv_attributed_orders.sql
...
```
3. Odśwież materialized views:
```bash
psql -d your_database -f sql/06_refresh_all_mv.sql
```
4. Otwórz dashboard Power BI:  
Plik: [`powerbi/campaign_dashboard.pbix`](powerbi/campaign_dashboard.pbix)  
Zaktualizuj połączenie do swojej bazy PostgreSQL i odśwież dane.


---

## 📊 Kluczowe wnioski

### 💼 Wnioski biznesowe
- Kampanie **paid search** wymagają optymalizacji kosztów.
- **Facebook marketing** jest najbardziej efektywny kosztowo – najwyższy ROAS i współczynnik konwersji
- **Średni ROAS całkowity ≈ 0.70**, co oznacza, że kampanie jeszcze się **nie zwracają**.
- Konwersja użytkowników to **9,2%**, co wskazuje na potencjał do poprawy lejka zakupowego.

### 🧠 Wnioski techniczne
- Źródło prawdy dla przychodów: `mv_attributed_orders` (atrybucja last-click 7 dni).  
- Agregacje miesięczne i indeksy poprawiają wydajność Power BI.


---

## 📬 Kontakt i Licencja
**Autor:** Michał Pióro  
💻 GitHub: [michalpioro28](https://github.com/michalpioro28)  
🧾 Licencja: MIT



