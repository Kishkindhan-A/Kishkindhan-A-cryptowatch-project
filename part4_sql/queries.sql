SELECT 'coins' AS table_name, COUNT(*) AS row_count FROM coins
UNION ALL SELECT 'prices_daily', COUNT(*) FROM prices_daily
UNION ALL SELECT 'daily_sentiment', COUNT(*) FROM daily_sentiment
UNION ALL SELECT 'posts_scored', COUNT(*) FROM posts_scored;

SELECT trade_date, close_price AS closing_usd, volume_usd AS traded_usd
FROM prices_daily
WHERE symbol = 'BTC' AND volume_usd IS NOT NULL
ORDER BY traded_usd DESC, trade_date
LIMIT 5;

SELECT DISTINCT source FROM posts_scored ORDER BY source;

SELECT source, COUNT(*) AS post_coin_rows, AVG(1.0 * is_bot) AS bot_share,
       AVG(compound) AS mean_sentiment
FROM posts_scored
GROUP BY source
ORDER BY post_coin_rows DESC, source;

SELECT symbol, COUNT(*) AS trusted_days, AVG(avg_score) AS mean_sentiment
FROM daily_sentiment
WHERE n_posts >= 3
GROUP BY symbol
HAVING COUNT(*) >= 400
ORDER BY trusted_days DESC, symbol;

SELECT p.symbol, COUNT(*) AS matched_days
FROM prices_daily AS p
INNER JOIN daily_sentiment AS s
    ON s.symbol = p.symbol AND s.day_no = p.day_no AND s.n_posts >= 3
GROUP BY p.symbol
ORDER BY p.symbol;

SELECT p.symbol, COUNT(*) AS price_days, COUNT(s.day_no) AS trusted_days,
       COUNT(*) - COUNT(s.day_no) AS without_trusted_sentiment
FROM prices_daily AS p
LEFT JOIN daily_sentiment AS s
    ON s.symbol = p.symbol AND s.day_no = p.day_no AND s.n_posts >= 3
GROUP BY p.symbol
ORDER BY p.symbol;

WITH previous_close AS (
    SELECT symbol, trade_date, day_no, close_price,
           LAG(close_price) OVER (PARTITION BY symbol ORDER BY day_no) AS prior_close,
           LAG(day_no) OVER (PARTITION BY symbol ORDER BY day_no) AS prior_day
    FROM prices_daily
)
SELECT symbol, trade_date, 10000.0 * LN(close_price / prior_close) AS return_bps
FROM previous_close
WHERE prior_day = day_no - 1
ORDER BY return_bps, symbol, trade_date
LIMIT 10;

WITH ranked AS (
    SELECT symbol, trade_date, n_posts, avg_score,
           ROW_NUMBER() OVER (
               PARTITION BY symbol ORDER BY avg_score DESC, day_no
           ) AS day_rank
    FROM daily_sentiment
    WHERE n_posts >= 3
)
SELECT symbol, trade_date, n_posts, avg_score, day_rank
FROM ranked
WHERE day_rank <= 2
ORDER BY symbol, day_rank;

WITH ranked AS (
    SELECT sentiment, return_next,
           NTILE(5) OVER (ORDER BY sentiment, symbol, day_no) AS quintile
    FROM analysis_panel
)
SELECT quintile, COUNT(*) AS n_days, AVG(sentiment) AS mean_sentiment,
       10000.0 * AVG(return_next) AS mean_next_bps,
       AVG(CASE WHEN return_next > 0 THEN 1.0 ELSE 0.0 END) AS up_share
FROM ranked
GROUP BY quintile
ORDER BY quintile;

WITH observations AS (
    SELECT 'next' AS horizon, sentiment AS x, return_next AS y FROM analysis_panel
    UNION ALL
    SELECT 'same', s.avg_score, p.return_today
    FROM daily_sentiment AS s
    INNER JOIN calendar_returns AS p ON p.symbol = s.symbol AND p.day_no = s.day_no
    WHERE s.n_posts >= 3 AND p.return_today IS NOT NULL
)
SELECT horizon, COUNT(*) AS n, AVG(x) AS mean_x, AVG(y) AS mean_y,
       AVG(x * x) AS mean_x2, AVG(y * y) AS mean_y2, AVG(x * y) AS mean_xy
FROM observations
GROUP BY horizon
ORDER BY horizon;

SELECT symbol, COUNT(*) AS n_days, AVG(avg_score) AS mean_human,
       AVG(avg_score_all) AS mean_all, AVG(avg_score_all - avg_score) AS mean_shift
FROM daily_sentiment
GROUP BY symbol
ORDER BY symbol;

WITH matched_posts AS (
    SELECT CASE WHEN s.post_hour < 12 THEN 'early' ELSE 'late' END AS utc_half,
           CASE WHEN p.return_today > 0 THEN 'up' ELSE 'down' END AS day_direction,
           s.compound
    FROM posts_scored AS s
    INNER JOIN calendar_returns AS p ON p.symbol = s.symbol AND p.trade_date = s.post_date
    WHERE s.is_bot = 0 AND p.return_today <> 0
)
SELECT utc_half, day_direction, COUNT(*) AS post_coin_rows, AVG(compound) AS mean_sentiment
FROM matched_posts
GROUP BY utc_half, day_direction
ORDER BY utc_half, day_direction;
