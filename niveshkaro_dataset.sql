-- =====================================================
-- Window Functions - DAY 3 : LAG, LEAD, FIRST_VALUE, LAST_VALUE, NTH_VALUE
-- Business: "NiveshKaro" - a stock & mutual fund investing app (simulated data)
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- Tables : stock_prices, sip_transactions, app_metrics
-- Prices are simulated for teaching. 24 Nov 2026 is a market holiday (no rows).
-- =====================================================

CREATE DATABASE IF NOT EXISTS niveshkaro_db;
USE niveshkaro_db;

DROP TABLE IF EXISTS app_metrics;
DROP TABLE IF EXISTS sip_transactions;
DROP TABLE IF EXISTS stock_prices;

-- -----------------------------------------------------
-- 1) stock_prices : daily closing price of 5 NSE stocks, Nov 2026 (simulated)
-- -----------------------------------------------------
CREATE TABLE stock_prices (
    trade_date   DATE,
    symbol       VARCHAR(12),
    close_price  DECIMAL(10,2),                 -- rupees
    volume       INT                            -- shares traded
);

INSERT INTO stock_prices VALUES
    ('2026-11-02', 'INFY', 1480.0, 4748138),
    ('2026-11-03', 'INFY', 1491.7, 9260733),
    ('2026-11-04', 'INFY', 1490.79, 7700705),
    ('2026-11-05', 'INFY', 1490.9, 5896092),
    ('2026-11-06', 'INFY', 1511.83, 7997639),
    ('2026-11-09', 'INFY', 1520.74, 6247239),
    ('2026-11-10', 'INFY', 1491.55, 9376220),
    ('2026-11-11', 'INFY', 1484.13, 5652142),
    ('2026-11-12', 'INFY', 1465.15, 7736865),
    ('2026-11-13', 'INFY', 1429.76, 11547028),
    ('2026-11-16', 'INFY', 1442.62, 8258892),
    ('2026-11-17', 'INFY', 1459.93, 6968744),
    ('2026-11-18', 'INFY', 1470.15, 6694286),
    ('2026-11-19', 'INFY', 1492.21, 9785149),
    ('2026-11-20', 'INFY', 1511.66, 9049655),
    ('2026-11-23', 'INFY', 1524.94, 8140875),
    ('2026-11-25', 'INFY', 1503.05, 7377625),
    ('2026-11-26', 'INFY', 1553.0, 12670839),
    ('2026-11-27', 'INFY', 1540.81, 9259582),
    ('2026-11-02', 'TCS', 3420.0, 2502727),
    ('2026-11-03', 'TCS', 3468.1, 3280935),
    ('2026-11-04', 'TCS', 3426.16, 2996056),
    ('2026-11-05', 'TCS', 3478.84, 2692695),
    ('2026-11-06', 'TCS', 3534.04, 3143688),
    ('2026-11-09', 'TCS', 3573.43, 2376865),
    ('2026-11-10', 'TCS', 3549.19, 2521614),
    ('2026-11-11', 'TCS', 3605.2, 3651622),
    ('2026-11-12', 'TCS', 3554.57, 3415852),
    ('2026-11-13', 'TCS', 3572.63, 1991267),
    ('2026-11-16', 'TCS', 3532.88, 3264828),
    ('2026-11-17', 'TCS', 3627.18, 3745111),
    ('2026-11-18', 'TCS', 3653.23, 2150100),
    ('2026-11-19', 'TCS', 3688.3, 2047150),
    ('2026-11-20', 'TCS', 3585.03, 3446916),
    ('2026-11-23', 'TCS', 3604.53, 2089104),
    ('2026-11-25', 'TCS', 3620.68, 2513374),
    ('2026-11-26', 'TCS', 3700.54, 3470115),
    ('2026-11-27', 'TCS', 3716.94, 2050815),
    ('2026-11-02', 'HDFCBANK', 1720.0, 10850966),
    ('2026-11-03', 'HDFCBANK', 1734.72, 11919921),
    ('2026-11-04', 'HDFCBANK', 1698.29, 17591994),
    ('2026-11-05', 'HDFCBANK', 1722.07, 16265204),
    ('2026-11-06', 'HDFCBANK', 1718.63, 8508517),
    ('2026-11-09', 'HDFCBANK', 1729.93, 8959994),
    ('2026-11-10', 'HDFCBANK', 1754.23, 12650612),
    ('2026-11-11', 'HDFCBANK', 1760.68, 9895778),
    ('2026-11-12', 'HDFCBANK', 1782.67, 12351269),
    ('2026-11-13', 'HDFCBANK', 1772.08, 12139861),
    ('2026-11-16', 'HDFCBANK', 1792.32, 12095689),
    ('2026-11-17', 'HDFCBANK', 1777.49, 11220893),
    ('2026-11-18', 'HDFCBANK', 1775.95, 7898222),
    ('2026-11-19', 'HDFCBANK', 1755.04, 10525552),
    ('2026-11-20', 'HDFCBANK', 1762.41, 9841091),
    ('2026-11-23', 'HDFCBANK', 1742.85, 13340819),
    ('2026-11-25', 'HDFCBANK', 1736.57, 9378560),
    ('2026-11-26', 'HDFCBANK', 1742.57, 12878844),
    ('2026-11-27', 'HDFCBANK', 1734.11, 10111191),
    ('2026-11-02', 'RELIANCE', 1310.0, 7433143),
    ('2026-11-03', 'RELIANCE', 1293.11, 12183667),
    ('2026-11-04', 'RELIANCE', 1323.7, 16331943);

INSERT INTO stock_prices VALUES
    ('2026-11-05', 'RELIANCE', 1341.0, 12832767),
    ('2026-11-06', 'RELIANCE', 1341.14, 6501827),
    ('2026-11-09', 'RELIANCE', 1296.88, 14058941),
    ('2026-11-10', 'RELIANCE', 1330.6, 15041843),
    ('2026-11-11', 'RELIANCE', 1345.24, 9747837),
    ('2026-11-12', 'RELIANCE', 1356.0, 9540567),
    ('2026-11-13', 'RELIANCE', 1360.1, 6869801),
    ('2026-11-16', 'RELIANCE', 1359.52, 9099096),
    ('2026-11-17', 'RELIANCE', 1370.61, 8958880),
    ('2026-11-18', 'RELIANCE', 1377.45, 7209901),
    ('2026-11-19', 'RELIANCE', 1347.1, 15374668),
    ('2026-11-20', 'RELIANCE', 1373.62, 9663645),
    ('2026-11-23', 'RELIANCE', 1407.24, 15968632),
    ('2026-11-25', 'RELIANCE', 1406.06, 7193053),
    ('2026-11-26', 'RELIANCE', 1403.42, 9839654),
    ('2026-11-27', 'RELIANCE', 1412.86, 10882585),
    ('2026-11-02', 'TATAMOTORS', 720.0, 11103076),
    ('2026-11-03', 'TATAMOTORS', 732.94, 20053795),
    ('2026-11-04', 'TATAMOTORS', 730.26, 13120991),
    ('2026-11-05', 'TATAMOTORS', 737.15, 17605226),
    ('2026-11-06', 'TATAMOTORS', 729.72, 18888456),
    ('2026-11-09', 'TATAMOTORS', 732.57, 11908660),
    ('2026-11-10', 'TATAMOTORS', 734.24, 16001783),
    ('2026-11-11', 'TATAMOTORS', 731.09, 14227718),
    ('2026-11-12', 'TATAMOTORS', 738.56, 16070952),
    ('2026-11-13', 'TATAMOTORS', 691.29, 31909561),
    ('2026-11-16', 'TATAMOTORS', 696.23, 16688994),
    ('2026-11-17', 'TATAMOTORS', 705.17, 16223701),
    ('2026-11-18', 'TATAMOTORS', 715.46, 17129791),
    ('2026-11-19', 'TATAMOTORS', 726.56, 14246760),
    ('2026-11-20', 'TATAMOTORS', 739.24, 20323529),
    ('2026-11-23', 'TATAMOTORS', 738.62, 15674465),
    ('2026-11-25', 'TATAMOTORS', 739.05, 14256309),
    ('2026-11-26', 'TATAMOTORS', 743.74, 17641584),
    ('2026-11-27', 'TATAMOTORS', 747.38, 13705829);

-- -----------------------------------------------------
-- 2) sip_transactions : monthly SIP debits of 6 investors, Jan-Nov 2026
-- -----------------------------------------------------
CREATE TABLE sip_transactions (
    sip_id     INT PRIMARY KEY,
    user_id    INT,
    user_name  VARCHAR(40),
    fund_name  VARCHAR(40),
    sip_date   DATE,
    amount     INT                              -- rupees
);

INSERT INTO sip_transactions VALUES
    (1, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-01-03', 3000),
    (2, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-01-05', 5000),
    (3, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-01-07', 2000),
    (4, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-01-10', 10000),
    (5, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-01-15', 7500),
    (6, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-01-20', 15000),
    (7, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-02-03', 3000),
    (8, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-02-05', 5000),
    (9, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-02-07', 2000),
    (10, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-02-10', 10000),
    (11, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-02-16', 7500),
    (12, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-02-20', 15000),
    (13, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-03-03', 3000),
    (14, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-03-05', 5000),
    (15, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-03-07', 2000),
    (16, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-03-10', 10000),
    (17, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-03-16', 7500),
    (18, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-03-20', 15000),
    (19, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-04-03', 3000),
    (20, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-04-06', 6000),
    (21, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-04-07', 2000),
    (22, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-04-10', 10000),
    (23, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-04-15', 7500),
    (24, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-04-20', 15000),
    (25, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-05-04', 3000),
    (26, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-05-05', 6000),
    (27, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-05-07', 2000),
    (28, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-05-11', 10000),
    (29, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-05-15', 7500),
    (30, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-05-20', 20000),
    (31, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-06-03', 3000),
    (32, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-06-05', 6000),
    (33, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-06-08', 2000),
    (34, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-06-15', 7500),
    (35, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-06-20', 20000),
    (36, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-07-03', 4500),
    (37, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-07-06', 6000),
    (38, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-07-07', 2000),
    (39, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-07-15', 7500),
    (40, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-07-20', 20000),
    (41, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-08-03', 4500),
    (42, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-08-05', 6000),
    (43, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-08-07', 2000),
    (44, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-08-10', 10000),
    (45, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-08-15', 7500),
    (46, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-08-20', 20000),
    (47, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-09-03', 4500),
    (48, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-09-05', 6000),
    (49, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-09-07', 2000),
    (50, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-09-10', 10000),
    (51, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-09-21', 20000),
    (52, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-10-03', 4500),
    (53, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-10-05', 6000),
    (54, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-10-07', 2000),
    (55, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-10-10', 10000),
    (56, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-10-15', 7500),
    (57, 3, 'Meena Iyer', 'ELSS Tax Saver', '2026-11-03', 4500),
    (58, 1, 'Aditi Sharma', 'Nifty 50 Index Fund', '2026-11-05', 6000),
    (59, 5, 'Farah Khan', 'Nifty 50 Index Fund', '2026-11-07', 2000),
    (60, 2, 'Rohit Gupta', 'Flexi Cap Fund', '2026-11-10', 10000);

INSERT INTO sip_transactions VALUES
    (61, 4, 'Kunal Shah', 'Mid Cap Fund', '2026-11-16', 7500),
    (62, 6, 'Vivek Reddy', 'Small Cap Fund', '2026-11-20', 20000);

-- -----------------------------------------------------
-- 3) app_metrics : monthly KPIs of the NiveshKaro app, Jan-Nov 2026
-- -----------------------------------------------------
CREATE TABLE app_metrics (
    month_start   DATE,                         -- first day of the month
    active_users  INT,                          -- monthly active users
    new_signups   INT,
    revenue       INT                           -- rupees
);

INSERT INTO app_metrics VALUES
    ('2026-01-01', 182000, 41000, 9100000),
    ('2026-02-01', 196500, 38500, 9850000),
    ('2026-03-01', 231000, 62000, 12400000),
    ('2026-04-01', 224800, 30500, 11900000),
    ('2026-05-01', 241300, 39800, 12750000),
    ('2026-06-01', 258900, 44100, 13600000),
    ('2026-07-01', 252100, 33600, 13100000),
    ('2026-08-01', 275400, 47900, 14800000),
    ('2026-09-01', 298700, 52300, 16200000),
    ('2026-10-01', 341200, 71800, 19300000),
    ('2026-11-01', 329800, 45200, 18600000);

-- Quick check
SELECT COUNT(*) AS stock_prices_rows FROM stock_prices;   -- expected 95
SELECT COUNT(*) AS sip_transactions_rows FROM sip_transactions;   -- expected 62
SELECT COUNT(*) AS app_metrics_rows FROM app_metrics;   -- expected 11
