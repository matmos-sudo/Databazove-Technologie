SELECT
    year_month AS mesiac,
    total_revenue AS celkove_trzby,
    order_count AS pocet_objednavok,
    avg_order_value AS priemerna_hodnota_objednavky
FROM reporting.rpt_monthly_sales
ORDER BY year, month;

SELECT
    category_name AS kategoria,
    total_revenue AS celkove_trzby,
    revenue_share_pct AS podiel_trzieb_pct,
    total_quantity AS predane_mnozstvo,
    order_count AS pocet_objednavok
FROM reporting.rpt_sales_by_category
ORDER BY total_revenue DESC;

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

SELECT
    employee_name AS zamestnanec,
    total_revenue AS celkove_trzby,
    order_count AS pocet_objednavok,
    unique_customers AS unikatni_zakaznici,
    avg_order_value AS priemerna_hodnota_objednavky
FROM reporting.rpt_employee_performance
ORDER BY total_revenue DESC;
