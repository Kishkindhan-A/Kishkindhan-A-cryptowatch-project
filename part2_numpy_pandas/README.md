# Part 2 · NumPy and Pandas wrangling

In this part, I look at how price and sentiment line up across a complete daily calendar. The supplied prices and posts are synthetic. My four SQL input tables are in [exports](exports/).

## Design and checks

The raw price inspection shows ticker variants, two date spellings, duplicate keys, missing volume, unit outliers, reversed high/low, stale rows and calendar gaps. Tickers are stripped and uppercased and the USD suffix is removed. Dates are parsed before retaining the last coin-day duplicate. Nonpositive OHLC is invalid. Unit anomalies beyond 20× are repaired with one shared multiplier for OHLC only if the repaired close is 0.3–3× the median. The analysis swaps reversed extremes and removes repeated closes or zero-volume observations. Missing volume remains unknown.

Posts are deduplicated by ID and normalized text plus coin set within 15 minutes, after parsing timestamps and before selecting English. UTC timestamps set the date and hour. Engagement such as 1.2K is converted to 1,200. Blank values stay missing. The bot rule combines fewer than 150 followers and age below 60 days. The scorer is copied locally from Part 1. Coin-less posts contribute to the market index and are classified as MARKET for aggregation. A multi-coin post contributes once to each named asset and once to the market index.

Reindexing to all 4,368 coin-days makes gaps visible. The validated left merges preserve the price calendar even on days without posts. Consecutive-day returns stay missing if either close is missing. Volatility uses sample standard deviation with at least 5 observations in a 7-day window and 20 in a 30-day window. Trusted sentiment uses at least three human English posts, which reduces reliance on one prolific account but retains only about 47% of LINK days versus nearly all BTC days. Missing sentiment stays missing. The coverage table counts zero posts when no posts were observed.

Calendar differences and previous-day sentiment are independently checked. Forward returns and up flags are outcomes. Full-snapshot volatility tercile thresholds are descriptive and would need to be fitted using historical data only for live forecasting. Both cleaning audits match Part 1 and the final merge retains all calendar rows.

## Recorded results

```text
Part 1 counts agree {'duplicate': 30, 'blank_volume': 34, 'invalid_ohlc': 0, 'unit_fixed': 7, 'unit_dropped': 0, 'high_low_swapped': 8, 'stale': 11, 'clean': 4300} {'duplicate_id': 501, 'timestamp_utc': 12, 'near_duplicate': 977, 'clean': 32414, 'english': 27556}
        missing_days  median_posts  trusted_share
symbol
ADA               11           3.0       0.571429
BNB                9           3.0       0.626374
BTC                8          12.0       0.998168
DOGE               8           5.0       0.851648
ETH                8           7.0       0.981685
LINK               9           2.0       0.470696
SOL               11           5.0       0.866300
XRP                4           5.0       0.838828
                  size      mean
source   is_bot
news     0        3556 -0.018769
         1          41 -0.078455
reddit   0        5888 -0.034988
         1          70 -0.103772
telegram 0        3590 -0.044490
         1        1708  0.694362
twitter  0       10862 -0.032981
         1        1841  0.669782
Return array (4233,) float64
Percentiles [-0.08895863 -0.05620638  0.00022689  0.0523128   0.08306672]
First z-score -1.206615081236685 |z| > 4 11
Rebased prices, final day {'ADA': np.float64(51.4677371678954), 'BNB': np.float64(214.79838412732556), 'BTC': np.float64(67.89554991116985), 'DOGE': np.float64(84.75134654604403), 'ETH': np.float64(75.93137814811864), 'LINK': np.float64(155.35162232658496), 'SOL': np.float64(nan), 'XRP': np.float64(47.62000803469677)}
ADA maximum drawdown -0.6806428071940445
BNB maximum drawdown -0.25417122345445275
BTC maximum drawdown -0.55577473069647
DOGE maximum drawdown -0.5416070058582495
ETH maximum drawdown -0.42837991908850725
LINK maximum drawdown -0.44880086002539754
SOL maximum drawdown -0.5281458583641743
XRP maximum drawdown -0.7835016669591156
Mean pairwise correlation on common dates 0.4304555158788711 dates 424
Calendar, lag and gap assertions passed
```
## Run the notebook

Open `Part_2.ipynb` from the Part 2 folder with NumPy and Pandas available. Keep the five input CSVs in `data/` and run the cells in order. The notebook builds the 4,368-row coin-day table and saves the SQL input files in `exports/`.
## SQL exports

The four output files are `coins.csv`, `prices_daily.csv`, `daily_sentiment.csv`, and `posts_scored.csv`. The price export contains valid price rows only. The three-post threshold is applied during analysis, so the daily sentiment export also includes days with fewer than three human posts.
