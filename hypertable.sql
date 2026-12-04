-- 1. Create a standard PostgreSQL table
CREATE TABLE market_ticks (
    time TIMESTAMPTZ NOT NULL,
    symbol TEXT NOT NULL,
    price DOUBLE PRECISION NOT NULL,
    volume INT NOT NULL
);

-- 2. Convert it into a TimescaleDB Hypertable partitioned by 1-day chunks
SELECT create_hypertable('market_ticks', by_range('time', INTERVAL '1 day'));

-- 3. Insert sample time-series data across different days
INSERT INTO market_ticks (time, symbol, price, volume) VALUES
    ('2026-12-01 10:00:00+00', 'AAPL', 228.50, 1200),
    ('2026-12-01 14:30:00+00', 'AAPL', 230.10, 1850),
    ('2026-12-02 10:00:00+00', 'AAPL', 231.40, 1500),
    ('2026-12-03 11:15:00+00', 'AAPL', 229.80, 2100),
    ('2026-12-04 09:45:00+00', 'AAPL', 233.25, 2400);

-- 4. Inspect the automatically created time chunks
SELECT hypertable_name, chunk_name, range_start, range_end
FROM timescaledb_information.chunks
WHERE hypertable_name = 'market_ticks';

-- 5. Reusable daily aggregation query using time_bucket()
SELECT time_bucket('1 day', time) AS day,
       symbol,
       AVG(price) AS avg_price,
       SUM(volume) AS total_volume
FROM market_ticks
GROUP BY day, symbol
ORDER BY day DESC;
