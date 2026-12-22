DROP SCHEMA IF EXISTS derinlik CASCADE;
CREATE SCHEMA derinlik;
SET search_path TO derinlik, public;
DISCARD TEMP;

DROP TABLE IF EXISTS kocurme_log;
DROP TABLE IF EXISTS satis;
DROP TABLE IF EXISTS hesab;
DROP TABLE IF EXISTS anbar;
DROP TABLE IF EXISTS isci;
DROP TABLE IF EXISTS kateqoriya;
DROP TABLE IF EXISTS qraf;
-- 1) Satış faktları — CTE, aqreqasiya, temp cədvəl bölmələri üçün
CREATE TABLE satis (
 satis_id INT PRIMARY KEY,
 tarix DATE NOT NULL,
 seher VARCHAR(30),
 kateqoriya_id INT,
 satici_id INT,
 musteri_id INT,
 mebleg NUMERIC(10, 2) NOT NULL
);
INSERT INTO satis VALUES
 ( 1, DATE '2024-01-12', 'Bakı', 100, 4, 101, 2500.00),
 ( 2, DATE '2024-01-25', 'Gəncə', 20, 5, 102, 129.50),
 ( 3, DATE '2024-01-30', 'Bakı', 110, 7, 103, 1799.00),
 ( 4, DATE '2024-02-08', 'Sumqayıt', 101, 8, 104, 641.00),
 ( 5, DATE '2024-02-14', 'Bakı', 210, 4, 101, 349.90),
 ( 6, DATE '2024-02-22', 'Şəki', 100, 9, 105, 1250.00),
 ( 7, DATE '2024-03-05', 'Bakı', 110, 7, 106, 899.99),
 ( 8, DATE '2024-03-11', 'Gəncə', 100, 5, 102, 3598.00),
 ( 9, DATE '2024-03-19', 'Sumqayıt', 21, 8, 107, 89.90),
 (10, DATE '2024-03-28', 'Bakı', 101, 4, 103, 320.50),
 (11, DATE '2024-04-03', NULL, 100, 9, 108, 1799.00),
 (12, DATE '2024-04-16', 'Gəncə', 210, 5, 102, 699.80),
 (13, DATE '2024-04-21', 'Bakı', 110, 7, 101, 2699.97),
 (14, DATE '2024-04-29', 'Şəki', 20, 9, 105, 62.50),
 (15, DATE '2024-06-04', 'Bakı', 100, 4, 109, 4999.00),
 (16, DATE '2024-06-12', 'Sumqayıt', 101, 8, 104, 961.50),
 (17, DATE '2024-06-20', 'Gəncə', 21, 5, 110, 269.70),
 (18, DATE '2024-06-27', 'Bakı', 110, 7, 106, 1799.98),
 (19, DATE '2024-07-02', 'Bakı', 210, 4, 103, 174.95),
 (20, DATE '2024-07-15', 'Şəki', 100, 9, 105, 2500.00),
 (21, DATE '2024-07-23', 'Sumqayıt', 20, 8, 107, 37.50),
 (22, DATE '2024-08-05', 'Bakı', 101, 4, 101, 1282.00),
 (23, DATE '2024-08-14', 'Gəncə', 110, 5, 102, 899.99),
 (24, DATE '2024-08-27', 'Bakı', 100, 7, 109, 3750.00);
-- 2) İşçi ierarxiyası — rekursiv CTE üçün (özünə istinad)
CREATE TABLE isci (
 isci_id INT PRIMARY KEY,
 ad VARCHAR(50),
 vezife VARCHAR(40),
 rehber_id INT REFERENCES isci (isci_id),
 maas NUMERIC(10, 2),
 ise_qebul DATE
);
INSERT INTO isci VALUES
 ( 1, 'Aygün Məmmədova', 'Baş direktor', NULL, 9000.00, DATE '2018-02-01'),
 ( 2, 'Rauf Əliyev', 'Satış direktoru', 1, 6500.00, DATE '2019-03-15'),
 ( 3, 'Nigar Hüseynova', 'Texnologiya direktoru', 1, 6800.00, DATE '2019-05-20'),
 ( 4, 'Elvin Qasımov', 'Satış meneceri (Bakı)', 2, 4200.00, DATE '2020-01-10'),
 ( 5, 'Leyla Nəbiyeva', 'Satış meneceri (Gəncə)', 2, 4000.00, DATE '2020-06-01'),
 ( 6, 'Tural Səfərov', 'Komanda lideri', 3, 4800.00, DATE '2020-09-14'),
 ( 7, 'Kamran Vəliyev', 'Satıcı', 4, 2600.00, DATE '2021-02-11'),
 ( 8, 'Səbinə Quliyeva', 'Satıcı', 4, 2500.00, DATE '2021-04-05'),
 ( 9, 'Orxan Babayev', 'Satıcı', 5, 2400.00, DATE '2021-07-19'),
 (10, 'Günel Rzayeva', 'Developer', 6, 3800.00, DATE '2021-11-03'),
 (11, 'Anar Cəfərov', 'Developer', 6, 3600.00, DATE '2022-01-17'),
 (12, 'Nərmin Əliyeva', 'Stajçı', 10, 1200.00, DATE '2023-09-01');
-- 3) Kateqoriya ağacı — rekursiya və kompleks hesabat üçün
CREATE TABLE kateqoriya (
 kateqoriya_id INT PRIMARY KEY,
 ad VARCHAR(40),
 ust_id INT
);
INSERT INTO kateqoriya VALUES
 ( 1, 'Texnika', NULL),
 ( 2, 'Aksesuar', NULL),
 ( 10, 'Kompüter', 1),
 ( 11, 'Telefon', 1),
 ( 20, 'Kabel', 2),
 ( 21, 'Qulaqlıq', 2),
 (100, 'Noutbuk', 10),
 (101, 'Monitor', 10),
 (110, 'Smartfon', 11),
 (210, 'Simsiz qulaqlıq', 21);
-- 4) Dövrəli qraf — rekursiyanın təhlükəsi üçün (2 → 3 → 4 → 2)
CREATE TABLE qraf (ust INT, alt INT);
INSERT INTO qraf VALUES (1, 2), (2, 3), (3, 4), (4, 2), (3, 5);
-- 5) Bank hesabları — tranzaksiya və ACID üçün
CREATE TABLE hesab (
 hesab_id INT PRIMARY KEY,
 sahib VARCHAR(50),
 balans NUMERIC(12, 2) NOT NULL CHECK (balans >= 0),
 valyuta CHAR(3) DEFAULT 'AZN'
);
INSERT INTO hesab VALUES
 (1, 'Aysel Məmmədova', 5000.00, 'AZN'),
 (2, 'Rauf Əliyev', 1200.00, 'AZN'),
 (3, 'Nigar Hüseynova', 300.00, 'AZN'),
 (4, 'Elvin Qasımov', 0.00, 'AZN');
CREATE TABLE kocurme_log (
 log_id SERIAL PRIMARY KEY,
 hesab_id INT,
 emeliyyat VARCHAR(20),
 mebleg NUMERIC(12, 2),
 qeyd TEXT,
 yaradildi TIMESTAMP DEFAULT now()
);
-- 6) Anbar — lock, deadlock və optimistic locking üçün
CREATE TABLE anbar (
 mehsul_id INT PRIMARY KEY,
 ad VARCHAR(40),
 qaliq INT NOT NULL CHECK (qaliq >= 0),
 versiya INT NOT NULL DEFAULT 1
);
INSERT INTO anbar VALUES
 (1, 'Noutbuk Pro 15', 24, 1),
 (2, 'Monitor 27 düym', 40, 1),
 (3, 'Simsiz qulaqlıq', 65, 1),
 (4, 'USB-C kabel', 300, 1),
 (5, 'Smartfon X', 18, 1);
CREATE TABLE olcme (sira INT GENERATED ALWAYS AS IDENTITY, ad TEXT, metn TEXT);
CREATE FUNCTION olc(p_ad TEXT, p_sorgu TEXT) RETURNS VOID LANGUAGE plpgsql AS $f$
DECLARE r RECORD; m TEXT := '';
BEGIN
    FOR r IN EXECUTE p_sorgu LOOP
        m := m || (SELECT string_agg(e.value, ' | ') FROM json_each_text(row_to_json(r)) e) || E'\n';
    END LOOP;
    INSERT INTO olcme (ad, metn) VALUES (p_ad, m);
END $f$;
WITH aktiv_satis AS (
    SELECT satis_id, seher, mebleg
    FROM satis
    WHERE tarix >= DATE '2024-04-01' AND tarix < DATE '2024-07-01'
)
SELECT COALESCE(seher, 'Namelum') AS seher,
       COUNT(*)                   AS satis_sayi,
       SUM(mebleg)                AS umumi_mebleg
FROM aktiv_satis
GROUP BY COALESCE(seher, 'Namelum')
ORDER BY umumi_mebleg DESC;
WITH ayliq AS (
    SELECT DATE_TRUNC('month', tarix)::date AS ay, SUM(mebleg) AS cem
    FROM satis
    GROUP BY 1
)
SELECT a.ay, a.cem AS bu_ay, b.cem AS evvelki_ay
FROM ayliq a
LEFT JOIN ayliq b ON b.ay = a.ay - INTERVAL '1 month'
ORDER BY a.ay;
WITH seher_cem AS (
    SELECT seher, SUM(mebleg) AS cem
    FROM satis
    GROUP BY seher
),
orta AS (
    SELECT AVG(cem) AS orta_cem
    FROM seher_cem
)
SELECT s.seher, s.cem
FROM seher_cem s
CROSS JOIN orta o
WHERE s.cem > o.orta_cem;
WITH ay_cem(ay, cem, say) AS (
    SELECT DATE_TRUNC('month', tarix)::date, SUM(mebleg), COUNT(*)
    FROM satis
    GROUP BY 1
)
SELECT ay, cem, say
FROM ay_cem
ORDER BY ay;
WITH ayliq AS (
    SELECT DATE_TRUNC('month', tarix)::date AS ay, SUM(mebleg) AS cem
    FROM satis
    GROUP BY 1
),
orta AS (
    SELECT AVG(cem) AS orta_cem
    FROM ayliq
),
yuksek AS (
    SELECT a.ay, a.cem, (a.cem / o.orta_cem - 1) * 100 AS ferq_faiz
    FROM ayliq a
    CROSS JOIN orta o
    WHERE a.cem > o.orta_cem
)
SELECT ay, cem AS dovriyye, ROUND(ferq_faiz, 1) AS ortadan_yuxari_faiz
FROM yuksek
ORDER BY ay;
WITH ayliq AS (
    SELECT DATE_TRUNC('month', tarix) AS ay, SUM(mebleg) AS cem
    FROM satis GROUP BY 1
),
orta AS (
    SELECT AVG(cem) AS orta_cem FROM ayliq
)
SELECT a.ay, a.cem FROM ayliq a CROSS JOIN orta o WHERE a.cem > o.orta_cem;
WITH ayliq AS (
    SELECT DATE_TRUNC('month', tarix)::date AS ay, SUM(mebleg) AS cem
    FROM satis
    GROUP BY 1
),
yigilan AS (
    SELECT ay, cem, SUM(cem) OVER (ORDER BY ay) AS yigilan_cem
    FROM ayliq
),
faizler AS (
    SELECT ay, cem, yigilan_cem,
           cem * 100 / SUM(cem) OVER ()         AS faiz_payi,
           yigilan_cem * 100 / SUM(cem) OVER () AS yigilan_faiz
    FROM yigilan
),
pareto AS (
    SELECT ay, cem, yigilan_cem, faiz_payi, yigilan_faiz,
           CASE WHEN yigilan_faiz >= 50 AND yigilan_faiz - faiz_payi < 50
                THEN 'Pareto sərhədi' ELSE '' END AS isare
    FROM faizler
)
SELECT ay, cem AS dovriyye, yigilan_cem,
       ROUND(faiz_payi, 1)    AS faiz_payi,
       ROUND(yigilan_faiz, 1) AS yigilan_faiz,
       isare
FROM pareto
ORDER BY ay;

WITH ikinci AS (
    SELECT seher, SUM(mebleg) AS cem FROM satis GROUP BY seher
),
birinci AS (
    SELECT AVG(cem) AS orta_cem FROM ikinci
)
SELECT ROUND(orta_cem, 2) AS orta_cem FROM birinci;
WITH RECURSIVE ierarxiya AS (
    SELECT isci_id, ad, vezife, 1 AS seviyye
    FROM isci
    WHERE rehber_id IS NULL
    UNION ALL
    SELECT i.isci_id, i.ad, i.vezife, h.seviyye + 1
    FROM isci i
    JOIN ierarxiya h ON i.rehber_id = h.isci_id
    WHERE h.seviyye < 10
)
SELECT isci_id, ad, vezife, seviyye
FROM ierarxiya
ORDER BY seviyye, ad;
WITH RECURSIVE ierarxiya AS (
    SELECT isci_id, ad, 1 AS seviyye, ad::text AS yol
    FROM isci
    WHERE rehber_id IS NULL
    UNION ALL
    SELECT i.isci_id, i.ad, h.seviyye + 1, h.yol || ' > ' || i.ad
    FROM isci i
    JOIN ierarxiya h ON i.rehber_id = h.isci_id
    WHERE h.seviyye < 10
)
SELECT ad, seviyye, yol
FROM ierarxiya
ORDER BY yol;
WITH RECURSIVE tabe AS (
    SELECT isci_id, ad, vezife, maas, 0 AS derinlik
    FROM isci
    WHERE isci_id = 2
    UNION ALL
    SELECT i.isci_id, i.ad, i.vezife, i.maas, t.derinlik + 1
    FROM isci i
    JOIN tabe t ON i.rehber_id = t.isci_id
    WHERE t.derinlik < 10
),
yekun AS (
    SELECT COUNT(*) AS isci_sayi, SUM(maas) AS maas_fondu
    FROM tabe
    WHERE derinlik > 0
)
SELECT t.isci_id, t.ad, t.vezife, t.derinlik, y.isci_sayi, y.maas_fondu
FROM tabe t
CROSS JOIN yekun y
WHERE t.derinlik > 0
ORDER BY t.derinlik, t.ad;
WITH RECURSIVE aylar AS (
    SELECT DATE '2024-01-01' AS ay
    UNION ALL
    SELECT (ay + INTERVAL '1 month')::date
    FROM aylar
    WHERE ay < DATE '2024-08-01'
)
SELECT a.ay, COALESCE(SUM(s.mebleg), 0) AS dovriyye
FROM aylar a
LEFT JOIN satis s ON DATE_TRUNC('month', s.tarix)::date = a.ay
GROUP BY a.ay
ORDER BY a.ay;
SET statement_timeout = '3s';
RESET statement_timeout;
WITH RECURSIVE gezinti AS (
    SELECT ust, alt, 1 AS seviyye, ARRAY[ust, alt] AS yol
    FROM qraf
    WHERE ust = 1
    UNION ALL
    SELECT q.ust, q.alt, g.seviyye + 1, g.yol || q.alt
    FROM qraf q
    JOIN gezinti g ON q.ust = g.alt
    WHERE NOT (q.alt = ANY (g.yol))
      AND g.seviyye < 10
)
SELECT ust, alt, seviyye, yol
FROM gezinti
ORDER BY seviyye, alt;
SET max_parallel_workers_per_gather = 0;
ANALYZE satis;

SELECT olc('15m', $q$EXPLAIN (ANALYZE, BUFFERS)
WITH t AS MATERIALIZED (
    SELECT s.seher, s.kateqoriya_id, SUM(s.mebleg) AS cem
    FROM satis s
    CROSS JOIN generate_series(1, 20000) AS g(n)
    GROUP BY s.seher, s.kateqoriya_id
)
SELECT seher, kateqoriya_id, cem FROM t WHERE seher = 'Gəncə'$q$);

SELECT olc('15n', $q$EXPLAIN (ANALYZE, BUFFERS)
WITH t AS NOT MATERIALIZED (
    SELECT s.seher, s.kateqoriya_id, SUM(s.mebleg) AS cem
    FROM satis s
    CROSS JOIN generate_series(1, 20000) AS g(n)
    GROUP BY s.seher, s.kateqoriya_id
)
SELECT seher, kateqoriya_id, cem FROM t WHERE seher = 'Gəncə'$q$);
SELECT olc('16n', $q$EXPLAIN ANALYZE
WITH t AS NOT MATERIALIZED (
    SELECT s.seher, SUM(s.mebleg) AS cem
    FROM satis s
    CROSS JOIN generate_series(1, 20000) AS g(n)
    GROUP BY s.seher
)
SELECT (SELECT COUNT(*) FROM t) AS say,
       (SELECT SUM(cem) FROM t) AS umumi,
       (SELECT MAX(cem) FROM t) AS maksimum$q$);

SELECT olc('16m', $q$EXPLAIN ANALYZE
WITH t AS MATERIALIZED (
    SELECT s.seher, SUM(s.mebleg) AS cem
    FROM satis s
    CROSS JOIN generate_series(1, 20000) AS g(n)
    GROUP BY s.seher
)
SELECT (SELECT COUNT(*) FROM t) AS say,
       (SELECT SUM(cem) FROM t) AS umumi,
       (SELECT MAX(cem) FROM t) AS maksimum$q$);
SELECT olc('17c', $q$EXPLAIN ANALYZE
WITH ara_netice AS (
    SELECT g.n AS musteri_id, SUM(s.mebleg) AS cem
    FROM satis s
    CROSS JOIN generate_series(1, 20000) AS g(n)
    GROUP BY g.n
)
SELECT s.satis_id, a.cem
FROM satis s
JOIN ara_netice a ON a.musteri_id = s.musteri_id$q$);

CREATE TEMP TABLE t_ara AS
SELECT g.n AS musteri_id, SUM(s.mebleg) AS cem
FROM satis s
CROSS JOIN generate_series(1, 20000) AS g(n)
GROUP BY g.n;
CREATE INDEX ix_t_ara ON t_ara (musteri_id);
ANALYZE t_ara;

SELECT olc('17t', $q$EXPLAIN ANALYZE
SELECT s.satis_id, a.cem
FROM satis s
JOIN t_ara a ON a.musteri_id = s.musteri_id$q$);
SELECT t.seher, t.dovriyye
FROM (SELECT seher, SUM(mebleg) AS dovriyye FROM satis GROUP BY seher) t
WHERE t.dovriyye > (SELECT AVG(t2.dovriyye)
                    FROM (SELECT SUM(mebleg) AS dovriyye FROM satis GROUP BY seher) t2)
ORDER BY t.seher;
WITH seher_dovriyye AS (
    SELECT seher, SUM(mebleg) AS dovriyye FROM satis GROUP BY seher
)
SELECT seher, dovriyye
FROM seher_dovriyye
WHERE dovriyye > (SELECT AVG(dovriyye) FROM seher_dovriyye)
ORDER BY seher;
CREATE VIEW v_seher_dovriyye AS
SELECT seher, SUM(mebleg) AS dovriyye FROM satis GROUP BY seher;

SELECT seher, dovriyye
FROM v_seher_dovriyye
WHERE dovriyye > (SELECT AVG(dovriyye) FROM v_seher_dovriyye)
ORDER BY seher;
CREATE TEMP TABLE t_seher_dovriyye AS
SELECT seher, SUM(mebleg) AS dovriyye FROM satis GROUP BY seher;

SELECT seher, dovriyye
FROM t_seher_dovriyye
WHERE dovriyye > (SELECT AVG(dovriyye) FROM t_seher_dovriyye)
ORDER BY seher;
SELECT viewname, definition FROM pg_views WHERE viewname = 'v_seher_dovriyye';
SELECT schemaname, tablename FROM pg_tables WHERE tablename = 't_seher_dovriyye';
SELECT COUNT(*) AS cte_obyekt_sayi FROM pg_class WHERE relname = 'seher_dovriyye';
WITH RECURSIVE agac AS (
    SELECT kateqoriya_id, ad, 1 AS seviyye, ad::text AS yol
    FROM kateqoriya
    WHERE ust_id IS NULL
    UNION ALL
    SELECT k.kateqoriya_id, k.ad, a.seviyye + 1, a.yol || ' > ' || k.ad
    FROM kateqoriya k
    JOIN agac a ON k.ust_id = a.kateqoriya_id
    WHERE a.seviyye < 10
)
SELECT kateqoriya_id, ad, seviyye, yol
FROM agac
ORDER BY yol;
CREATE TEMP TABLE t_ayliq AS
SELECT DATE_TRUNC('month', tarix)::date AS ay,
       COUNT(*)                         AS satis_sayi,
       SUM(mebleg)                      AS dovriyye
FROM satis
GROUP BY 1;

SELECT COUNT(*) AS setir_sayi FROM t_ayliq;

SELECT c.relname AS cedvel, n.nspname AS sxem
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relname = 't_ayliq';
BEGIN;
CREATE TEMP TABLE t_drop (id INT, ad TEXT) ON COMMIT DROP;
INSERT INTO t_drop VALUES (1, 'bir'), (2, 'iki');
SELECT COUNT(*) AS commit_evvel FROM t_drop;
COMMIT;
CREATE TEMP TABLE t_delete (id INT) ON COMMIT DELETE ROWS;

BEGIN;
INSERT INTO t_delete VALUES (1), (2), (3);
SELECT COUNT(*) AS birinci_tranzaksiya_daxilinde FROM t_delete;
COMMIT;
SELECT COUNT(*) AS birinci_commit_sonra FROM t_delete;

BEGIN;
INSERT INTO t_delete VALUES (4), (5);
SELECT COUNT(*) AS ikinci_tranzaksiya_daxilinde FROM t_delete;
COMMIT;
SELECT COUNT(*) AS ikinci_commit_sonra FROM t_delete;
CREATE TEMP TABLE t_boyuk_satis AS
SELECT n AS id, (n % 20000) + 1 AS musteri_id, (n % 500) + 1.50 AS mebleg
FROM generate_series(1, 200000) AS g(n);

SELECT olc('25a', $q$EXPLAIN ANALYZE
SELECT s.satis_id, t.mebleg
FROM satis s
JOIN t_boyuk_satis t ON t.musteri_id = s.musteri_id$q$);

CREATE INDEX ix_t_boyuk_satis ON t_boyuk_satis (musteri_id);
SELECT olc('25b', $q$EXPLAIN ANALYZE
SELECT s.satis_id, t.mebleg
FROM satis s
JOIN t_boyuk_satis t ON t.musteri_id = s.musteri_id$q$);

ANALYZE t_boyuk_satis;
SELECT olc('25c', $q$EXPLAIN ANALYZE
SELECT s.satis_id, t.mebleg
FROM satis s
JOIN t_boyuk_satis t ON t.musteri_id = s.musteri_id$q$);
CREATE TEMP TABLE t_stat AS
SELECT n AS id, (n % 1000) + 1 AS kod
FROM generate_series(1, 100000) AS g(n);

SELECT olc('26r1', $q$SELECT reltuples AS analyze_evvel FROM pg_class WHERE oid = 't_stat'::regclass$q$);
SELECT olc('26a', $q$EXPLAIN ANALYZE SELECT id FROM t_stat WHERE kod = 5$q$);

ANALYZE t_stat;

SELECT olc('26r2', $q$SELECT reltuples AS analyze_sonra FROM pg_class WHERE oid = 't_stat'::regclass$q$);
SELECT olc('26b', $q$EXPLAIN ANALYZE SELECT id FROM t_stat WHERE kod = 5$q$);
CREATE TEMP TABLE t_vaxt (usul TEXT, ms NUMERIC);
CREATE TEMP TABLE t_a (id INT, acar TEXT);
CREATE TEMP TABLE t_b (id INT, acar TEXT);

DO $$
DECLARE
    v_bas TIMESTAMPTZ;
BEGIN
    v_bas := clock_timestamp();
    CREATE INDEX ix_t_a ON t_a (acar);
    INSERT INTO t_a SELECT n, md5(n::text) FROM generate_series(1, 200000) AS g(n);
    INSERT INTO t_vaxt VALUES ('(a) əvvəl indeks, sonra INSERT',
                               EXTRACT(EPOCH FROM clock_timestamp() - v_bas) * 1000);

    v_bas := clock_timestamp();
    INSERT INTO t_b SELECT n, md5(n::text) FROM generate_series(1, 200000) AS g(n);
    CREATE INDEX ix_t_b ON t_b (acar);
    INSERT INTO t_vaxt VALUES ('(b) əvvəl INSERT, sonra indeks',
                               EXTRACT(EPOCH FROM clock_timestamp() - v_bas) * 1000);
END $$;

SELECT olc('27', $q$SELECT string_agg(usul || ' = ' || ROUND(ms, 1) || ' ms', '; ' ORDER BY usul) AS vaxtlar FROM t_vaxt$q$);
SELECT olc('28c', $q$EXPLAIN ANALYZE
WITH RECURSIVE agac AS (
    SELECT kateqoriya_id, ad AS kok, 1 AS seviyye
    FROM kateqoriya
    WHERE ust_id IS NULL
    UNION ALL
    SELECT k.kateqoriya_id, a.kok, a.seviyye + 1
    FROM kateqoriya k
    JOIN agac a ON k.ust_id = a.kateqoriya_id
    WHERE a.seviyye < 10
),
hesabat AS (
    SELECT a.kok, DATE_TRUNC('month', s.tarix)::date AS ay,
           COALESCE(s.seher, 'Namelum') AS seher, SUM(s.mebleg) AS dovriyye
    FROM satis s
    JOIN agac a ON a.kateqoriya_id = s.kateqoriya_id
    GROUP BY 1, 2, 3
)
SELECT kok, ay, seher, dovriyye,
       ROUND(dovriyye * 100 / SUM(dovriyye) OVER (PARTITION BY kok, ay), 1) AS seher_payi_faiz
FROM hesabat
ORDER BY kok, ay, seher$q$);
SELECT olc('28t1', $q$EXPLAIN ANALYZE
CREATE TEMP TABLE t_agac AS
WITH RECURSIVE agac AS (
    SELECT kateqoriya_id, ad AS kok, 1 AS seviyye
    FROM kateqoriya
    WHERE ust_id IS NULL
    UNION ALL
    SELECT k.kateqoriya_id, a.kok, a.seviyye + 1
    FROM kateqoriya k
    JOIN agac a ON k.ust_id = a.kateqoriya_id
    WHERE a.seviyye < 10
)
SELECT kateqoriya_id, kok FROM agac$q$);
CREATE INDEX ix_t_agac ON t_agac (kateqoriya_id);
ANALYZE t_agac;

SELECT olc('28t2', $q$EXPLAIN ANALYZE
WITH hesabat AS (
    SELECT a.kok, DATE_TRUNC('month', s.tarix)::date AS ay,
           COALESCE(s.seher, 'Namelum') AS seher, SUM(s.mebleg) AS dovriyye
    FROM satis s
    JOIN t_agac a ON a.kateqoriya_id = s.kateqoriya_id
    GROUP BY 1, 2, 3
)
SELECT kok, ay, seher, dovriyye,
       ROUND(dovriyye * 100 / SUM(dovriyye) OVER (PARTITION BY kok, ay), 1) AS seher_payi_faiz
FROM hesabat
ORDER BY kok, ay, seher$q$);
CREATE VIEW v_seher_agir AS
SELECT s.seher, COUNT(*) / 20000 AS satis_sayi, ROUND(SUM(s.mebleg) / 20000, 2) AS dovriyye
FROM satis s
CROSS JOIN generate_series(1, 20000) AS g(n)
GROUP BY s.seher;

CREATE MATERIALIZED VIEW mv_seher_agir AS
SELECT s.seher, COUNT(*) / 20000 AS satis_sayi, ROUND(SUM(s.mebleg) / 20000, 2) AS dovriyye
FROM satis s
CROSS JOIN generate_series(1, 20000) AS g(n)
GROUP BY s.seher;

INSERT INTO satis VALUES (25, DATE '2024-08-30', 'Şəki', 100, 9, 105, 1000.00);

SELECT v.seher, v.dovriyye AS view_dovriyye, m.dovriyye AS mv_refresh_evvel
FROM v_seher_agir v
JOIN mv_seher_agir m ON m.seher = v.seher
WHERE v.seher = 'Şəki';

REFRESH MATERIALIZED VIEW mv_seher_agir;

SELECT v.seher, v.dovriyye AS view_dovriyye, m.dovriyye AS mv_refresh_sonra
FROM v_seher_agir v
JOIN mv_seher_agir m ON m.seher = v.seher
WHERE v.seher = 'Şəki';

SELECT olc('29v', $q$EXPLAIN ANALYZE SELECT seher, dovriyye FROM v_seher_agir$q$);
SELECT olc('29m', $q$EXPLAIN ANALYZE SELECT seher, dovriyye FROM mv_seher_agir$q$);

DELETE FROM satis WHERE satis_id = 25;
REFRESH MATERIALIZED VIEW mv_seher_agir;
SELECT hesab_id, balans, SUM(balans) OVER () AS cem FROM hesab WHERE hesab_id IN (1, 2) ORDER BY hesab_id;

BEGIN;
UPDATE hesab SET balans = balans - 500 WHERE hesab_id = 1;
UPDATE hesab SET balans = balans + 500 WHERE hesab_id = 2;
COMMIT;

SELECT hesab_id, balans, SUM(balans) OVER () AS cem FROM hesab WHERE hesab_id IN (1, 2) ORDER BY hesab_id;
BEGIN;
UPDATE hesab SET balans = balans + 500 WHERE hesab_id = 1;
UPDATE hesab SET balans = balans - 500 WHERE hesab_id = 2;
COMMIT;
BEGIN;
UPDATE hesab SET balans = balans + 500 WHERE hesab_id = 2;
ROLLBACK;

SELECT hesab_id, balans FROM hesab WHERE hesab_id IN (2, 3) ORDER BY hesab_id;
BEGIN;
INSERT INTO kocurme_log (hesab_id, emeliyyat, mebleg, qeyd) VALUES (1, 'mexaric', 100, 'ilk sətir');
SAVEPOINT sp1;
INSERT INTO kocurme_log (hesab_id, emeliyyat, mebleg, qeyd) VALUES (2, 'medaxil', 999, 'səhv sətir');
ROLLBACK TO SAVEPOINT sp1;
INSERT INTO kocurme_log (hesab_id, emeliyyat, mebleg, qeyd) VALUES (2, 'medaxil', 100, 'düzgün sətir');
COMMIT;

SELECT hesab_id, emeliyyat, mebleg, qeyd FROM kocurme_log ORDER BY log_id;

TRUNCATE kocurme_log RESTART IDENTITY;
BEGIN;
ROLLBACK;

BEGIN;
SAVEPOINT sp1;
ROLLBACK TO SAVEPOINT sp1;
SELECT COUNT(*) AS say FROM hesab;
COMMIT;
BEGIN;
SAVEPOINT s1;
UPDATE hesab SET balans = balans - 200 WHERE hesab_id = 1;
SAVEPOINT s2;
ROLLBACK TO SAVEPOINT s2;
SAVEPOINT s3;
UPDATE hesab SET balans = balans + 300 WHERE hesab_id = 2;
SAVEPOINT s4;
ROLLBACK TO SAVEPOINT s4;
SAVEPOINT s5;
UPDATE hesab SET balans = balans + 150 WHERE hesab_id = 3;
COMMIT;

SELECT hesab_id, balans FROM hesab ORDER BY hesab_id;
UPDATE hesab SET balans = CASE hesab_id WHEN 1 THEN 5000 WHEN 2 THEN 1200 WHEN 3 THEN 300 ELSE 0 END;
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN SELECT v.sira, v.hesab, v.ferq
             FROM (VALUES (1, 1, -200), (2, 3, -500), (3, 2, 300), (4, 4, -50), (5, 3, 150)) AS v(sira, hesab, ferq)
             ORDER BY v.sira
    LOOP
        BEGIN
            UPDATE hesab SET balans = balans + r.ferq WHERE hesab_id = r.hesab;
        EXCEPTION WHEN check_violation THEN
            RAISE NOTICE '% nömrəli sətir atlandı: %', r.sira, SQLERRM;
        END;
    END LOOP;
END $$;

SELECT hesab_id, balans FROM hesab ORDER BY hesab_id;
UPDATE hesab SET balans = CASE hesab_id WHEN 1 THEN 5000 WHEN 2 THEN 1200 WHEN 3 THEN 300 ELSE 0 END;
UPDATE anbar SET qaliq = qaliq + 10;
ROLLBACK;
SELECT mehsul_id, qaliq FROM anbar ORDER BY mehsul_id;
UPDATE anbar SET qaliq = qaliq - 10;
BEGIN;
SELECT COUNT(*) AS deyisecek_setir FROM anbar WHERE mehsul_id = 1;
UPDATE anbar SET qaliq = qaliq + 10 WHERE mehsul_id = 1;
SELECT mehsul_id, qaliq FROM anbar ORDER BY mehsul_id;
ROLLBACK;
SELECT mehsul_id, qaliq FROM anbar ORDER BY mehsul_id;
BEGIN;
CREATE TABLE ddl_test (id INT);
ALTER TABLE ddl_test ADD COLUMN ad TEXT;
SELECT to_regclass('ddl_test') AS rollback_evvel;
ROLLBACK;
SELECT to_regclass('ddl_test') AS rollback_sonra;
BEGIN;
UPDATE hesab SET balans = balans - 1000 WHERE hesab_id = 1;
SELECT balans AS tranzaksiya_daxilinde FROM hesab WHERE hesab_id = 1;
ROLLBACK;
SELECT balans AS rollback_sonra FROM hesab WHERE hesab_id = 1;
ALTER TABLE kocurme_log
    ADD CONSTRAINT fk_log_hesab FOREIGN KEY (hesab_id) REFERENCES hesab (hesab_id);

ALTER TABLE kocurme_log DROP CONSTRAINT fk_log_hesab;
SELECT olc('41a', $q$SHOW fsync$q$);
SELECT olc('41b', $q$SHOW synchronous_commit$q$);
SELECT olc('41c', $q$SHOW wal_level$q$);
SHOW transaction_isolation;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SHOW transaction_isolation;
COMMIT;
SHOW deadlock_timeout;
SELECT mehsul_id, qaliq, versiya FROM anbar WHERE mehsul_id = 1;
WITH deyisen AS (
    UPDATE anbar SET qaliq = qaliq - 1, versiya = versiya + 1
    WHERE mehsul_id = 1 AND versiya = 1
    RETURNING mehsul_id
)
SELECT COUNT(*) AS birinci_cehd FROM deyisen;
WITH deyisen AS (
    UPDATE anbar SET qaliq = qaliq - 1, versiya = versiya + 1
    WHERE mehsul_id = 1 AND versiya = 1
    RETURNING mehsul_id
)
SELECT COUNT(*) AS ikinci_cehd FROM deyisen;
UPDATE anbar SET qaliq = 24, versiya = 1 WHERE mehsul_id = 1;
DO $$
DECLARE
    v_cehd INT := 0;
BEGIN
    LOOP
        v_cehd := v_cehd + 1;
        BEGIN
            UPDATE hesab SET balans = balans - 10 WHERE hesab_id = 1;
            UPDATE hesab SET balans = balans + 10 WHERE hesab_id = 2;
            RAISE NOTICE 'Uğurlu, cəhd: %', v_cehd;
            EXIT;
        EXCEPTION WHEN deadlock_detected THEN
            IF v_cehd >= 3 THEN
                RAISE;
            END IF;
            PERFORM pg_sleep(0.2);
        END;
    END LOOP;
END $$;
UPDATE hesab SET balans = CASE hesab_id WHEN 1 THEN 5000 WHEN 2 THEN 1200 WHEN 3 THEN 300 ELSE 0 END;
SELECT olc('48t1', $q$EXPLAIN ANALYZE
CREATE TEMP TABLE t_kok AS
WITH RECURSIVE agac AS (
    SELECT kateqoriya_id, ad AS kok, 1 AS seviyye
    FROM kateqoriya
    WHERE ust_id IS NULL
    UNION ALL
    SELECT k.kateqoriya_id, a.kok, a.seviyye + 1
    FROM kateqoriya k
    JOIN agac a ON k.ust_id = a.kateqoriya_id
    WHERE a.seviyye < 10
)
SELECT a.kateqoriya_id, a.kok
FROM agac a
WHERE NOT EXISTS (SELECT 1 FROM kateqoriya k WHERE k.ust_id = a.kateqoriya_id)$q$);

CREATE INDEX ix_t_kok ON t_kok (kateqoriya_id);
ANALYZE t_kok;

SELECT t.kok, DATE_TRUNC('month', s.tarix)::date AS ay, SUM(s.mebleg) AS dovriyye,
       ROUND(SUM(s.mebleg) * 100 / SUM(SUM(s.mebleg)) OVER (), 1) AS faiz_payi
FROM satis s
JOIN t_kok t ON t.kateqoriya_id = s.kateqoriya_id
GROUP BY 1, 2
ORDER BY 1, 2;

SELECT olc('48t2', $q$EXPLAIN ANALYZE
SELECT t.kok, DATE_TRUNC('month', s.tarix)::date AS ay, SUM(s.mebleg) AS dovriyye,
       ROUND(SUM(s.mebleg) * 100 / SUM(SUM(s.mebleg)) OVER (), 1) AS faiz_payi
FROM satis s
JOIN t_kok t ON t.kateqoriya_id = s.kateqoriya_id
GROUP BY 1, 2
ORDER BY 1, 2$q$);
SELECT olc('48c', $q$EXPLAIN ANALYZE
WITH RECURSIVE agac AS (
    SELECT kateqoriya_id, ad AS kok, 1 AS seviyye
    FROM kateqoriya
    WHERE ust_id IS NULL
    UNION ALL
    SELECT k.kateqoriya_id, a.kok, a.seviyye + 1
    FROM kateqoriya k
    JOIN agac a ON k.ust_id = a.kateqoriya_id
    WHERE a.seviyye < 10
),
yarpaq AS (
    SELECT a.kateqoriya_id, a.kok
    FROM agac a
    WHERE NOT EXISTS (SELECT 1 FROM kateqoriya k WHERE k.ust_id = a.kateqoriya_id)
)
SELECT y.kok, DATE_TRUNC('month', s.tarix)::date AS ay, SUM(s.mebleg) AS dovriyye,
       ROUND(SUM(s.mebleg) * 100 / SUM(SUM(s.mebleg)) OVER (), 1) AS faiz_payi
FROM satis s
JOIN yarpaq y ON y.kateqoriya_id = s.kateqoriya_id
GROUP BY 1, 2
ORDER BY 1, 2$q$);
CREATE TABLE ayliq_yekun (
    ay         DATE PRIMARY KEY,
    satis_sayi INT,
    dovriyye   NUMERIC(12, 2)
);
BEGIN;
CREATE TEMP TABLE t_ara_yekun ON COMMIT DROP AS
SELECT DATE_TRUNC('month', tarix)::date AS ay, COUNT(*) AS satis_sayi, SUM(mebleg) AS dovriyye
FROM satis
GROUP BY 1;
INSERT INTO ayliq_yekun (ay, satis_sayi, dovriyye)
SELECT ay, satis_sayi, dovriyye FROM t_ara_yekun
ON CONFLICT (ay) DO UPDATE
    SET satis_sayi = EXCLUDED.satis_sayi, dovriyye = EXCLUDED.dovriyye;
COMMIT;
SELECT COUNT(*) AS setir_sayi, SUM(satis_sayi) AS satis_sayi, SUM(dovriyye) AS dovriyye FROM ayliq_yekun;
BEGIN;
CREATE TEMP TABLE t_ara_yekun ON COMMIT DROP AS
SELECT DATE_TRUNC('month', tarix)::date AS ay, COUNT(*) AS satis_sayi, SUM(mebleg) AS dovriyye
FROM satis
GROUP BY 1;
INSERT INTO ayliq_yekun (ay, satis_sayi, dovriyye)
SELECT ay, satis_sayi, dovriyye FROM t_ara_yekun
ON CONFLICT (ay) DO UPDATE
    SET satis_sayi = EXCLUDED.satis_sayi, dovriyye = EXCLUDED.dovriyye;
COMMIT;
SELECT COUNT(*) AS setir_sayi, SUM(satis_sayi) AS satis_sayi, SUM(dovriyye) AS dovriyye FROM ayliq_yekun;
CREATE FUNCTION kocurme(gonderen INT, alan INT, mebleg NUMERIC) RETURNS TEXT
LANGUAGE plpgsql AS $$
DECLARE
    v_balans NUMERIC;
    v_cehd   INT := 0;
BEGIN
    IF kocurme.mebleg <= 0 OR gonderen = alan THEN
        RAISE EXCEPTION 'Məbləğ müsbət, hesablar fərqli olmalıdır';
    END IF;
    LOOP
        v_cehd := v_cehd + 1;
        BEGIN
            PERFORM 1 FROM hesab h WHERE h.hesab_id = LEAST(gonderen, alan) FOR UPDATE;
            PERFORM 1 FROM hesab h WHERE h.hesab_id = GREATEST(gonderen, alan) FOR UPDATE;

            IF (SELECT COUNT(*) FROM hesab h WHERE h.hesab_id IN (gonderen, alan)) < 2 THEN
                RAISE EXCEPTION 'Hesab tapılmadı: % və ya %', gonderen, alan;
            END IF;

            SELECT h.balans INTO v_balans FROM hesab h WHERE h.hesab_id = gonderen;
            IF v_balans < kocurme.mebleg THEN
                RAISE EXCEPTION 'Vəsait çatmır: balans %, tələb olunan %', v_balans, kocurme.mebleg;
            END IF;

            UPDATE hesab h SET balans = h.balans - kocurme.mebleg WHERE h.hesab_id = gonderen;
            UPDATE hesab h SET balans = h.balans + kocurme.mebleg WHERE h.hesab_id = alan;

            INSERT INTO kocurme_log (hesab_id, emeliyyat, mebleg, qeyd)
            VALUES (gonderen, 'mexaric', kocurme.mebleg, 'alan hesab: ' || alan),
                   (alan, 'medaxil', kocurme.mebleg, 'gonderen hesab: ' || gonderen);
            RETURN 'Uğurlu köçürmə, cəhd: ' || v_cehd;
        EXCEPTION WHEN deadlock_detected THEN
            IF v_cehd >= 3 THEN
                RAISE;
            END IF;
            PERFORM pg_sleep(0.2);
        END;
    END LOOP;
END $$;

SELECT kocurme(1, 2, 500) AS netice;
SELECT hesab_id, balans FROM hesab ORDER BY hesab_id;
SELECT hesab_id, emeliyyat, mebleg, qeyd FROM kocurme_log ORDER BY log_id;
UPDATE hesab SET balans = CASE hesab_id WHEN 1 THEN 5000 WHEN 2 THEN 1200 WHEN 3 THEN 300 ELSE 0 END;
TRUNCATE kocurme_log RESTART IDENTITY;
CREATE TEMP TABLE t_boyuk AS
SELECT musteri_id, SUM(mebleg) AS cem FROM satis GROUP BY musteri_id;
CREATE INDEX ix_t ON t_boyuk (musteri_id);
ANALYZE t_boyuk;

WITH agir AS (
    SELECT s.satis_id, s.mebleg, t.cem
    FROM satis s
    JOIN t_boyuk t USING (musteri_id)
)
SELECT COUNT(*) AS say, SUM(mebleg) AS cem, MAX(cem) AS maks
FROM agir;

WITH RECURSIVE ag AS (
    SELECT ust, alt, 1 AS seviyye, ARRAY[ust, alt] AS yol
    FROM qraf
    WHERE ust = 1
    UNION ALL
    SELECT q.ust, q.alt, ag.seviyye + 1, ag.yol || q.alt
    FROM qraf q
    JOIN ag ON q.ust = ag.alt
    WHERE NOT (q.alt = ANY (ag.yol))
      AND ag.seviyye < 10
)
SELECT ust, alt, seviyye FROM ag;

BEGIN;
SELECT COUNT(*) AS deyisecek_setir FROM hesab WHERE valyuta = 'AZN';
UPDATE hesab SET balans = balans * 1.05 WHERE valyuta = 'AZN';
SELECT hesab_id, balans FROM hesab ORDER BY hesab_id;
ROLLBACK;   -- data ilkin vəziyyətdə qalsın deyə; real işdə yoxlamadan sonra COMMIT
BEGIN;
UPDATE anbar SET qaliq = qaliq - 1 WHERE mehsul_id = 1;
UPDATE anbar SET qaliq = qaliq - 1 WHERE mehsul_id = 2;
ROLLBACK;   -- data ilkin vəziyyətdə qalsın deyə; real işdə COMMIT

SELECT olc('version', 'SELECT version()');
SELECT olc('deadlock_timeout', 'SHOW deadlock_timeout');
SELECT olc('hesab', 'SELECT hesab_id, balans FROM hesab ORDER BY hesab_id');
SELECT olc('anbar', 'SELECT mehsul_id, qaliq, versiya FROM anbar ORDER BY mehsul_id');
SELECT olc('satis', 'SELECT COUNT(*), SUM(mebleg) FROM satis');
SELECT string_agg('### ' || ad || E'\n' || metn, E'\n' ORDER BY sira) AS netice FROM olcme;
