# Part 4 · SQL and management summary

## Database and query files

The recorded results use SQLite through Python, NumPy and Pandas. [schema.sql](schema.sql) defines the four tables, [views.sql](views.sql) defines the return views, and [queries.sql](queries.sql) contains the analysis. MySQL 8 provides the natural logarithm and window functions used by the SQL.

## Data and schema

For this part, I use the four exports from Part 2 to compare sentiment with daily price returns in SQL. The inputs come from the supplied synthetic snapshot. Each coin has one reference row. Price and sentiment rows are unique by coin and calendar day. Scored posts are unique by post ID and mentioned coin. Every symbol references the coin lookup. Price and sentiment have independent coverage, and blank dollar volume is stored as SQL NULL. The UTC day number is days since 1 January 2025.

The matched coverage query uses an inner join because it counts days observed on both sides. The coverage audit uses a left join because every price day belongs in the denominator, including days without at least three human posts. The calendar-return view uses the previous row only when its day number is exactly one less. The lead panel requires today's close and tomorrow's close using inner joins. It also preserves rows with a missing same-day return. The same-day Pearson query uses its own available pairs, so its count can differ from the lead sample.

## Interpreting the results

The quintiles pool eligible coin-days and split tied scores by symbol and day number. The top group averaged +26.94 basis points the next day and the bottom group −13.46, a spread of about 40 basis points. The fourth group had a higher average return than the fifth, and the second performed worse than the first. The win rates ranged from 44.4% in the second group to 54.9% in the fourth. These are descriptive results before trading costs.

The moments in query 11 reconstruct Pearson correlation as the mean product minus the product of the means, divided by the product of both standard deviations. The next-day association is weak (+0.047) and the same-day association is larger (+0.238). The separate lag profile in Part 3 peaks at the previous day's return (+0.274), consistent with mood following recent price moves. The early/late split is consistent with mood reflecting the day's move more strongly later in UTC time.

## Management summary

In this simulated market, online mood moved more closely with prices on the same day than with prices the next day. That pattern is consistent with people reacting to price moves. Daily data cannot establish which moved first within the day.

Coins in the most upbeat fifth of observations gained about 0.27% on average the following day. Coins in the most downbeat fifth fell about 0.14%, a gap of roughly 0.40 percentage points before costs. The middle groups were uneven, and the most upbeat group rose the next day about 54% of the time. Across all observations, the link with next-day moves was weak.

Automated-looking accounts were the clearest data-quality concern. Including them pushed the average mood score for Dogecoin up by about 0.12 points on its human-covered days. The account rule can also flag legitimate newcomers. My main analysis screens out those accounts and requires at least three English posts for each coin-day used in the main analysis. The dataset is synthetic, repeated observations from the same coins can move together, and different choices of thresholds or time windows can change the results.

I recommend testing a fixed, predeclared rule on later real data with trading costs before considering it for decisions.

# Recorded query outputs

## 01 Inventory

```text
     table_name  row_count
          coins          8
   prices_daily       4300
daily_sentiment       4245
   posts_scored      28081
```

## 02 Largest reported BTC trading days

```text
trade_date  closing_usd     traded_usd
2025-11-02   28200.2051 1.00402135e+12
2026-01-26   37196.7953 3.85972764e+11
2025-03-02   45037.3016 3.37530747e+11
2025-04-24   34007.5005 3.11394995e+11
2025-10-01   30873.6862 2.95299197e+11
```

## 03 Distinct sources

```text
  source
    news
  reddit
telegram
 twitter
```

## 04 Post mix by source

```text
  source  post_coin_rows    bot_share  mean_sentiment
 twitter           12917  0.137106139    0.0659223437
  reddit            6156 0.0116959064   -0.0360415268
telegram            5326  0.305670297     0.192187051
    news            3682 0.0111352526   -0.0184649906
```

## 05 Coins with at least 400 trusted days

```text
symbol  trusted_days  mean_sentiment
   BTC           545   -0.0134998503
   ETH           536   -0.0481165179
   SOL           473   -0.0310463081
  DOGE           465   -0.0388281554
   XRP           458   -0.0378016466
```

## 06 Matched price and trusted sentiment days

```text
symbol  matched_days
   ADA           306
   BNB           338
   BTC           537
  DOGE           460
   ETH           528
  LINK           251
   SOL           463
   XRP           454
```

## 07 Price days with and without trusted sentiment

```text
symbol  price_days  trusted_days  without_trusted_sentiment
   ADA         535           306                        229
   BNB         537           338                        199
   BTC         538           537                          1
  DOGE         538           460                         78
   ETH         538           528                         10
  LINK         537           251                        286
   SOL         535           463                         72
   XRP         542           454                         88
```

## 08 Largest one-day falls

```text
symbol trade_date  return_bps
  DOGE 2025-11-16  -2070.0567
  DOGE 2025-11-02 -2033.34197
   XRP 2025-11-02 -1642.75984
  DOGE 2025-10-29 -1583.68074
  LINK 2026-05-20 -1565.25056
   XRP 2025-10-31 -1431.16513
   XRP 2025-11-03 -1413.50114
   ADA 2025-11-01 -1395.82022
  DOGE 2026-04-09  -1388.6191
  DOGE 2026-06-26 -1332.26671
```

## 09 Two most positive trusted days per coin

```text
symbol trade_date  n_posts   avg_score  day_rank
   ADA 2025-09-10        4 0.553869048         1
   ADA 2025-07-11        3 0.532142857         2
   BNB 2026-06-18        3 0.550324675         1
   BNB 2025-12-08        3 0.464285714         2
   BTC 2026-03-27        6 0.461309524         1
   BTC 2026-05-07        4     0.44375         2
  DOGE 2026-06-02        4 0.608630952         1
  DOGE 2025-05-20        8 0.508333333         2
   ETH 2026-06-02       10 0.475595238         1
   ETH 2025-09-15        7 0.472959184         2
  LINK 2025-01-24        3 0.628384687         1
  LINK 2025-08-22        3 0.583333333         2
   SOL 2025-12-29        3 0.607142857         1
   SOL 2025-02-05        5 0.522619048         2
   XRP 2025-11-11        3 0.557142857         1
   XRP 2025-01-15        3 0.547619048         2
```

## 10 Next-day returns by sentiment quintile

```text
 quintile  n_days  mean_sentiment  mean_next_bps    up_share
        1     658    -0.347913921     -13.461227 0.486322188
        2     657    -0.157288989    -35.3391764 0.444444444
        3     657   -0.0309564357    -14.6263357 0.482496195
        4     657    0.0892067186     38.5971917 0.549467275
        5     657     0.273090224      26.941763 0.544901065
```

## 11 Pearson ingredients by horizon

```text
horizon    n        mean_x          mean_y      mean_x2       mean_y2        mean_xy
   next 3286 -0.0348677763  4.18218024e-05  0.050024299 0.00113980862 0.000351888994
   same 3283 -0.0346188234 -0.000258919851 0.0499094086 0.00129311836  0.00189388888
```

## 12 Bot impact on matched human-covered days

```text
symbol  n_days    mean_human      mean_all     mean_shift
   ADA     514 -0.0474831948  0.0148156902    0.062298885
   BNB     520 -0.0319592219 -0.0313329134 0.000626308587
   BTC     546 -0.0134751253 -0.0131335169 0.000341608415
  DOGE     538 -0.0355492816  0.0875470924    0.123096374
   ETH     546 -0.0494121148 -0.0506142947 -0.00120217988
  LINK     506 -0.0224365508 -0.0234387537  -0.0010022029
   SOL     539 -0.0312775868  0.0128153739   0.0440929607
   XRP     536 -0.0423373401 -0.0425294136 -0.00019207352
```

## 13 Human posts on up and down days by UTC half

```text
utc_half day_direction  post_coin_rows  mean_sentiment
   early          down            4677   -0.0481763187
   early            up            4595   -0.0160273083
    late          down            7398    -0.106124335
    late            up            7128    0.0416310473
```

## SQL and Pandas cross-check

```text
CSV counts match SQL. Foreign-key violations: 0.
Next-day panel keys and values match on all 3286 rows.
horizon      rows            SQL         Pandas
next         3286    0.047373793    0.047373793
same         3283    0.237505133    0.237505133
```
## Run the notebook

Open `Part_4_SQL.ipynb` from the Part 4 folder with NumPy and Pandas available. Keep the SQL files next to the notebook and the four input CSVs in `data/`. Run the cells in order to build the SQLite database, execute the queries, and check the results against Pandas.
## Next-day return check

A next-day return needs a valid close on both the sentiment day and the following day. The SQL matches the same coin at `day_no + 1`, so a missing day cannot turn a multi-day price move into a one-day return. SQL and Pandas agreed on all 3,286 next-day rows.
