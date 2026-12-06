# Northwind ELT Pipeline (`northwind_dbt`)

Kompletná ELT pipeline pre databázu **Northwind** implementovaná v **PostgreSQL** a **dbt Core** podľa medailónovej architektúry (**Bronze → Silver → Gold → Reporting**) s dimenzionálnym modelom typu **schéma snehovej vločky (Snowflake Schema)** v Gold vrstve.

---

## Štruktúra projektu

```text
northwind_dbt/
├── dbt_project.yml                      # Hlavný konfiguračný súbor dbt projektu
├── macros/
│   └── generate_schema_name.sql         # Zabezpečuje čisté názvy schém (silver, gold, reporting)
├── models/
│   ├── sources.yml                      # Definícia zdrojových tabuliek vo vrstve bronze
│   ├── staging/                         # Silver vrstva (materializácia: view, schéma: silver)
│   │   ├── stg_categories.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_employees.sql
│   │   ├── stg_suppliers.sql
│   │   ├── stg_shippers.sql
│   │   ├── stg_products.sql
│   │   ├── stg_orders.sql
│   │   └── stg_orderdetails.sql
│   ├── marts/                           # Gold vrstva – schéma snehovej vločky (table, schéma: gold)
│   │   ├── dim_countries.sql            # Poddimenzia krajín
│   │   ├── dim_cities.sql               # Poddimenzia miest -> dim_countries
│   │   ├── dim_categories.sql           # Poddimenzia kategórií
│   │   ├── dim_suppliers.sql            # Poddimenzia dodávateľov -> dim_cities
│   │   ├── dim_products.sql             # Dimenzia produktov -> dim_categories, dim_suppliers
│   │   ├── dim_customers.sql            # Dimenzia zákazníkov -> dim_cities
│   │   ├── dim_employees.sql            # Dimenzia zamestnancov
│   │   ├── dim_shippers.sql             # Dimenzia prepravcov
│   │   ├── dim_date.sql                 # Časová dimenzia
│   │   ├── fact_sales.sql               # Tabuľka faktov predaja
│   │   └── schema.yml                   # 48 schémových testov (unique, not_null, relationships)
│   └── reporting/                       # Reporting vrstva (materializácia: view, schéma: reporting)
│       ├── rpt_sales_overview.sql
│       ├── rpt_monthly_sales.sql
│       ├── rpt_sales_by_category.sql
│       ├── rpt_sales_by_country.sql
│       └── rpt_employee_performance.sql
├── tests/
│   └── assert_fact_sales_positive_revenue.sql
├── ingestion/
│   ├── 1_ingestion.sql                  # Vytvorenie DB northwind_dbt, schémy bronze a import CSV
│   └── data/                            # 8 zdrojových CSV súborov Northwind
└── docs/
    ├── pgadmin_reporting_queries.sql    # SQL dotazy pre pgAdmin Query Tool / Graph Visualiser
    └── charts/                          # Vygenerované obrázky grafov (.png)
```

---

## Architektúra vrstiev ELT

1. **Bronze (`bronze`, tabuľky cez `ingestion/1_ingestion.sql`)**:
   - Načíta surové dáta z 8 CSV súborov (`;`-delimited, UTF-8) bez úprav do stĺpcov typu `TEXT` vrátane auditných stĺpcov `_source_file_` a `_loaded_at_`.
2. **Silver (`silver`, pohľady cez `models/staging/`)**:
   - Čistenie a typová konverzia (`::INT`, `::NUMERIC(10,2)`, `::DATE`), orezanie medzier (`TRIM`), prevod prázdnych hodnôt na `NULL` (`NULLIF`), oprava zdvojených apostrofov (`''` → `'`) v `stg_customers` a zjednotenie preklepu `'Londona'` → `'London'` v `stg_suppliers`.
3. **Gold (`gold`, tabuľky cez `models/marts/`) – Schéma snehovej vločky**:
   - Centrálna tabuľka faktov `fact_sales` (úroveň položky objednávky: 518 riadkov, 196 objednávok) prepojená na 5 hlavných dimenzií (`dim_customers`, `dim_employees`, `dim_products`, `dim_shippers`, `dim_date`).
   - Normalizované **poddimenzie (snehové vetvy)**:
     - `dim_products` → `dim_categories` a `dim_suppliers`
     - `dim_customers` a `dim_suppliers` → `dim_cities` → `dim_countries`
4. **Reporting (`reporting`, pohľady cez `models/reporting/`)**:
   - Predpripravené analytické pohľady pre pgAdmin a BI vizualizácie.

```mermaid
erDiagram
    fact_sales {
        int order_detail_id PK
        int order_id
        int customer_id FK
        int employee_id FK
        int product_id FK
        int shipper_id FK
        int date_id FK
        int quantity
        numeric unit_price
        numeric total_price
        int item_count
    }
    dim_customers {
        int customer_id PK
        text customer_name
        text contact_name
        text address
        text postal_code
        int city_id FK
    }
    dim_cities {
        int city_id PK
        text city_name
        int country_id FK
    }
    dim_countries {
        int country_id PK
        text country_name
    }
    dim_products {
        int product_id PK
        text product_name
        int category_id FK
        int supplier_id FK
        text unit
        numeric unit_price
    }
    dim_categories {
        int category_id PK
        text category_name
        text description
    }
    dim_suppliers {
        int supplier_id PK
        text supplier_name
        text contact_name
        text address
        text postal_code
        text phone
        int city_id FK
    }
    dim_employees {
        int employee_id PK
        text first_name
        text last_name
        text full_name
        date birth_date
    }
    dim_shippers {
        int shipper_id PK
        text shipper_name
        text phone
    }
    dim_date {
        int date_id PK
        date order_date
        int day
        int month
        int year
        text year_month
        int quarter
    }

    dim_countries ||--o{ dim_cities : "country_id"
    dim_cities ||--o{ dim_customers : "city_id"
    dim_cities ||--o{ dim_suppliers : "city_id"
    dim_categories ||--o{ dim_products : "category_id"
    dim_suppliers ||--o{ dim_products : "supplier_id"
    dim_customers ||--o{ fact_sales : "customer_id"
    dim_employees ||--o{ fact_sales : "employee_id"
    dim_products ||--o{ fact_sales : "product_id"
    dim_shippers ||--o{ fact_sales : "shipper_id"
    dim_date ||--o{ fact_sales : "date_id"
```

---

## Spustenie pipeline

```powershell
# 1. Ingestion (Bronze vrstva)
cd northwind_dbt\ingestion
psql -U postgres -h localhost -p 5432 -d postgres -f 1_ingestion.sql

# 2. dbt transformácie a testy (Silver -> Gold -> Reporting)
cd ..
dbt run
dbt test
```

---

## Reporting a vizualizácie

Všetky SQL dotazy sú uložené aj v `docs/pgadmin_reporting_queries.sql` a pripravené na spustenie v **pgAdmin 4 → Query Tool / Graph Visualiser**.

### Graf 1: Mesačný vývoj tržieb a počtu objednávok

**SQL dotaz pre pgAdmin:**
```sql
SELECT
    year_month AS mesiac,
    total_revenue AS celkove_trzby,
    order_count AS pocet_objednavok,
    avg_order_value AS priemerna_hodnota_objednavky
FROM reporting.rpt_monthly_sales
ORDER BY year, month;
```

![Mesačný vývoj tržieb a počtu objednávok](docs/charts/graf_1_mesacne_trzby.png)

**Interpretácia:**
- Za sledované obdobie (4. 7. 1996 – 12. 2. 1997) spoločnosť Northwind vygenerovala celkové tržby **\$386 424,23** zo **196 objednávok** (priemer **\$1 971,55** na objednávku).
- Po stabilnom 3. kvartáli 1996 (júl – september na úrovni \$33 tis. – \$38 tis. mesačne) nasledoval výrazný rastový trend v 4. kvartáli a začiatkom roka: október **\$51 528,69**, november **\$62 163,99**, december **\$63 721,23** a vrchol v **januári 1997** na hodnote **\$83 400,47** (33 objednávok, priemerná hodnota objednávky \$2 527,29 – viac než 2,5-násobok augustových tržieb).
- Pokles vo **februári 1997** (\$19 978,91; 11 objednávok) neznamená prepad dopytu, ale je spôsobený **neúplným mesiacom** v datasete (záznamy končia 12. februára 1997, čo zodpovedá dennému tempu približne \$1 665/deň).

---

### Graf 2: Tržby a predané množstvo podľa kategórií produktov

**SQL dotaz pre pgAdmin:**
```sql
SELECT
    category_name AS kategoria,
    total_revenue AS celkove_trzby,
    revenue_share_pct AS podiel_trzieb_pct,
    total_quantity AS predane_mnozstvo,
    order_count AS pocet_objednavok
FROM reporting.rpt_sales_by_category
ORDER BY total_revenue DESC;
```

![Tržby podľa kategórií produktov](docs/charts/graf_2_trzby_podla_kategorii.png)

**Interpretácia:**
- Kategória **Beverages** dominuje celkovým tržbám s hodnotou **\$99 464,50** (**25,74 %** celkových tržieb), čo je spôsobené kombináciou vysokého dopytu (80 objednávok) a prémiových položiek s vysokou jednotkovou cenou (najmä *Côte de Blaye* za \$263,50).
- **Dairy Products** je druhá najvýnosnejšia kategória (**\$69 921,00**, **18,09 %**), no zároveň má **najvyšší objem predaných kusov** (**2 601 ks**) – ide o vysokoobrátkový sortiment so strednou cenou.
- Prvé 4 kategórie (*Beverages*, *Dairy Products*, *Confections*, *Meat/Poultry*) spolu generujú **71,41 %** všetkých tržieb (**\$275 971,18**). Pozoruhodná je kategória *Meat/Poultry*, ktorá dosiahla \$51 676,52 iba so 6 produktmi.
- Najnižší prínos majú kategórie **Grains/Cereals** (\$22 327,75; 5,78 %) a **Produce** (\$23 401,40; 6,06 %).

---

### Graf 3: Top 10 krajín zákazníkov podľa tržieb

**SQL dotaz pre pgAdmin:**
```sql
SELECT
    country_name AS krajina,
    total_revenue AS celkove_trzby,
    revenue_share_pct AS podiel_trzieb_pct,
    active_customers AS aktivni_zakaznici,
    order_count AS pocet_objednavok,
    avg_order_value AS priemerna_hodnota_objednavky
FROM reporting.rpt_sales_by_country
ORDER BY total_revenue DESC
LIMIT 10;
```

![Top 10 krajín zákazníkov podľa tržieb](docs/charts/graf_3_top_krajiny.png)

**Interpretácia:**
- Najväčším trhom je **USA** (**\$69 611,75**, **18,01 %** tržieb, 29 objednávok od 8 aktívnych zákazníkov).
- **Rakúsko (Austria)** je prekvapivo 2. najvýznamnejším trhom (**\$51 671,96**, **13,37 %**) napriek tomu, že má iba **2 aktívnych zákazníkov** (dominantne *Ernst Handel*) – priemerná hodnota objednávky tu dosahuje extrémnych **\$3 974,77**, čo signalizuje vysokú koncentráciu rizika na kľúčovom B2B odberateľovi.
- **Nemecko** (\$47 241,82; 9 zákazníkov) a **Brazília** (\$40 215,25; 9 zákazníkov) majú naopak najširšiu a najlepšie diverzifikovanú zákaznícku základňu.
- Prvých **10 z 21 aktívnych krajín** generuje **86,25 %** celkových tržieb spoločnosti (Top 5 krajín tvorí 62,13 %).

---

### Graf 4: Výkonnosť obchodných zástupcov (zamestnancov)

**SQL dotaz pre pgAdmin:**
```sql
SELECT
    employee_name AS zamestnanec,
    total_revenue AS celkove_trzby,
    order_count AS pocet_objednavok,
    unique_customers AS unikatni_zakaznici,
    avg_order_value AS priemerna_hodnota_objednavky
FROM reporting.rpt_employee_performance
ORDER BY total_revenue DESC;
```

![Výkonnosť obchodných zástupcov](docs/charts/graf_4_vykonnost_zamestnancov.png)

**Interpretácia:**
- Jednoznačným lídrom obchodného tímu je **Margaret Peacock**, ktorá vygenerovala **\$105 696,50** (**27,35 %** celkových tržieb firmy) v 40 objednávkach pre 31 unikátnych zákazníkov – takmer dvojnásobok oproti druhej **Nancy Davolio** (\$57 690,39; 29 objednávok).
- Graf pekne odhaľuje rozdiel medzi **objemom** a **hodnotou objednávky (AOV)**: zatiaľ čo **Janet Leverling** vybavila 2. najvyšší počet objednávok (31), dosiahla najnižšiu priemernú hodnotu objednávky medzi aktívnymi predajcami (\$1 381,88). Naopak **Robert King** vybavil len 14 objednávok, ale vďaka najvyššej AOV v tíme (**\$2 840,88**) sa umiestnil na 4. mieste v celkových tržbách (\$39 772,30).
- Použitie `LEFT JOIN` odhalilo, že **Adam West** nemá v sledovanom období žiadnu objednávku (**\$0,00**), čo poukazuje na neaktívnu alebo neobchodnú rolu v evidencii zamestnancov.
