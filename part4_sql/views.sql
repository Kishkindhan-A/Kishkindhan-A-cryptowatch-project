CREATE VIEW calendar_returns AS
WITH previous_close AS (
    SELECT symbol, trade_date, day_no, close_price,
           LAG(day_no) OVER (PARTITION BY symbol ORDER BY day_no) AS previous_day,
           LAG(close_price) OVER (PARTITION BY symbol ORDER BY day_no) AS previous_price
    FROM prices_daily
)
SELECT symbol, trade_date, day_no,
       CASE WHEN previous_day = day_no - 1
            THEN LN(close_price / previous_price) END AS return_today
FROM previous_close;

CREATE VIEW analysis_panel AS
SELECT s.symbol, s.day_no, s.avg_score AS sentiment, p.return_today,
       LN(t.close_price / today.close_price) AS return_next
FROM daily_sentiment AS s
INNER JOIN prices_daily AS today ON today.symbol = s.symbol AND today.day_no = s.day_no
INNER JOIN prices_daily AS t ON t.symbol = s.symbol AND t.day_no = s.day_no + 1
LEFT JOIN calendar_returns AS p ON p.symbol = s.symbol AND p.day_no = s.day_no
WHERE s.n_posts >= 3;
