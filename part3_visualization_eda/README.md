# Part 3 · Exploratory analysis

My main question is whether sentiment leads or follows price changes. The analysis uses the supplied synthetic snapshot, and my nine figures are in [charts](charts/).

## Profile and timing

The full panel has 4,368 rows and 32 columns. There are 3,237 observations with trusted sentiment and both return horizons. The IQR rule flags 112 of 4,233 one-day returns. I keep those observations because the price cleaner already handles unit anomalies and a large consecutive-day move can represent genuine volatility within the simulation. Return skew is −0.25 and sentiment skew is −0.04.

On trusted days with data in the relevant half, the early sentiment correlations are +0.048 for the same day and +0.021 for tomorrow. The late sentiment correlations are +0.273 and +0.049. The stronger late same-day relationship fits a reaction to price moves during the day. The early and late samples differ because some days have no posts in one half, so the gap is descriptive.

## Charts and interpretations

### 1. Rebased prices

[Price index chart](charts/01_prices.png)

The assets diverged substantially from their starting level of 100. BNB ended near 215, and XRP ended near 48. This argues for retaining the asset identifier throughout the analysis. Lines preserve the time ordering and make relative paths comparable across different starting prices.

### 2. Post volume

[Post-volume chart](charts/02_post_volume.png)

The 27,556 English posts include 3,660 from bot-like accounts. Those accounts are especially concentrated in Telegram and Twitter, where their mean scores were around +0.69 and +0.67. Plotting daily volume and UTC-hour totals separately shows whether changes in the account mix could alter the sentiment series.

### 3. Distributions

[Return and sentiment distributions](charts/03_distributions.png)

The 112 IQR-flagged returns show that the center of the daily return distribution misses substantial tail moves. Trusted sentiment is close to symmetric by skew (−0.04), with slightly negative typical scores. Box plots compare coin-level spreads and extreme values, while the histogram shows the shape of the pooled sentiment distribution.

### 4. Sentiment and tomorrow's return

[Scatter and quintile means](charts/04_next_return.png)

The cloud is wide even though the top fifth averaged about +27 basis points and the bottom fifth about −13. Fifths two and four break the ordering, so the relationship is uneven. The scatter shows dispersion that the grouped bars hide, and the bars make the typical outcomes by sentiment tier easy to compare.

### 5. Lead and lag profile

[Pooled lag profile](charts/05_lags.png)

The largest correlation is +0.274 at offset −1, meaning that today's sentiment aligns most strongly with yesterday's return. Same-day correlation is +0.238 and next-day correlation is +0.047. The line chart shows the asymmetry around zero and makes the sign convention visible.

### 6. Coin-by-lag heatmap

[Coin lag heatmap](charts/06_coin_lags.png)

BTC has about +0.41 at zero and +0.14 tomorrow. SOL has about +0.31 at −1 and +0.01 tomorrow. The stronger values around zero and −1 appear across the grid. A diverging heatmap shows sign and magnitude across assets and offsets together.

### 7. Per-coin uncertainty

[Per-coin interval plot](charts/07_intervals.png)

Samples range from 248 to 528 coin-days. Most 95% intervals cross zero, and BTC's interval of roughly +0.06 to +0.22 overlaps several others. The intervals illustrate how much estimates vary under date resampling. The point-and-interval layout makes overlap visible and these estimates should not be used to rank coins.

The pooled date-cluster bootstrap 95% interval is about +0.008 to +0.086. Each resampled date keeps all of that day's observed coins together because market-wide moves can affect many coins at once. Sampling dates independently still ignores dependence between dates. The 2,000 within-coin shuffles give a two-sided p-value of 0.0075 against exchangeable within-coin sentiment. The shuffle breaks time structure, and testing multiple offsets and variants makes a single p-value insufficient as evidence of a deployable rule.

### 8. Sensitivity

[Sensitivity comparison](charts/08_sensitivity.png)

| Variant | Same-day rows | Same-day r | Next-day rows | Next-day r |
| --- | ---: | ---: | ---: | ---: |
| Extended, human ≥3 | 3,283 | 0.238 | 3,286 | 0.047 |
| Starter, human ≥3 | 3,283 | 0.222 | 3,286 | 0.049 |
| Extended, all ≥3 | 3,346 | 0.185 | 3,351 | 0.034 |
| Extended, human ≥5 | 2,185 | 0.281 | 2,182 | 0.068 |
| Extended, human ≥1 | 4,115 | 0.201 | 4,116 | 0.044 |

Threshold changes have the largest spread and also change sample coverage. Including bot-like accounts weakens both relationships, while the lexicon extension changes the lead estimate little. Paired bars put both horizons on the same scale across variants.

### 9. Rolling and volatility regime results

[Rolling 90-day correlation](charts/09_rolling.png)

The rolling correlation ranges from −0.035 to +0.107. The calm, normal and turbulent groups have correlations of +0.057, +0.055 and +0.024. Their date-cluster 95% intervals are [−0.013, +0.128], [−0.009, +0.118] and [−0.033, +0.084], respectively. These intervals overlap substantially. A rolling line reveals changes through time, with adjacent values sharing most of their data.

## Memo to the head of research

In this simulated market, online mood mainly echoed recent price moves. Today's mood was most closely linked to yesterday's return, with a correlation of 0.27, followed by today's return at 0.24. Tomorrow's correlation was 0.05. The top sentiment fifth earned about 27 basis points the next day on average, versus minus 13 for the bottom fifth, and the middle groups were uneven. Late-day posts tracked the same day's prices much more closely than early posts.

The desk could use the measure to describe recent market activity in this dataset. It cannot establish that news caused returns or that the result transfers to real markets. Per-coin estimates are uncertain, the volatility groups have overlapping intervals, and checking many offsets increases the chance of a striking result. The data are synthetic and the bot filter can exclude legitimate accounts. I would test a fixed rule on later real data and compare any benefit with costs.

The analysis aligns every observation to its UTC calendar day and required consecutive valid closes. A day's mood used posts available by that day's close. Returns after that close served as outcomes. Rolling measures used trailing data, and the full-sample volatility groups were descriptive. A forward test would set regime cutoffs and scoring rules using only the training period.

## Recorded results

```text
Panel and modelling shapes (4368, 32) (3237, 32)
Missing percentages
 open              1.556777
high              1.556777
low               1.556777
close             1.556777
volume_usd        2.335165
ret               3.090659
ret_next          3.090659
vol7              2.037546
vol30             3.708791
n_posts           2.815934
avg_score         2.815934
pos_share         2.815934
neg_share         2.815934
starter           2.815934
n_posts_all       2.815934
avg_score_all     2.815934
early            18.040293
late              8.768315
trusted          22.435897
sent_lag1        22.550366
sent_lag2        22.641941
sent_ma7          6.730769
sent_change      36.446886
ret_lag1          3.228022
ret_next3         5.929487
up_next           3.090659
regime            3.708791
Modelling summary
            trusted          ret     ret_next
count  3237.000000  3237.000000  3237.000000
mean     -0.034308    -0.000239     0.000147
std       0.220931     0.035918     0.033778
min      -0.646645    -0.207006    -0.207006
25%      -0.188492    -0.021942    -0.019362
50%      -0.027381     0.000699     0.000185
75%       0.125000     0.021883     0.020321
max       0.628385     0.160607     0.160607
IQR outliers 112 of 4233 | skew returns -0.2542452983376614 | skew sentiment -0.044831444363432296
early same & next (3032, np.float64(0.0484064028600793)) (3036, np.float64(0.021155492382420513))
late same & next (3221, np.float64(0.2725167703850775)) (3225, np.float64(0.049205776133967496))
Quintile means (bp)
 quintile
1   -13.461227
2   -35.339176
3   -14.626336
4    38.597192
5    26.941763
Pooled lags
 -7   -0.008969
-6    0.021990
-5    0.053944
-4    0.057005
-3    0.111031
-2    0.154993
-1    0.273507
 0    0.237505
 1    0.047374
 2    0.020746
 3   -0.012548
 4    0.012752
 5    0.001954
 6   -0.017956
 7   -0.000650
Coin lags
             -3        -2        -1         0         1         2         3
ADA   0.091475  0.095493  0.286121  0.158932  0.073173  0.043339  0.037803
BNB   0.106232  0.092461  0.201715  0.300091 -0.004788 -0.017470 -0.003320
BTC   0.123610  0.281038  0.356465  0.407858  0.136501  0.139261  0.044112
DOGE  0.104141  0.139389  0.277067  0.286395  0.066116  0.002927 -0.104349
ETH   0.163837  0.180683  0.299177  0.214755  0.054710  0.028902 -0.010470
LINK  0.050764  0.116273  0.225326  0.096284  0.033876  0.020481  0.069090
SOL   0.138688  0.141685  0.309149  0.203453  0.009379 -0.012107 -0.018521
XRP   0.109204  0.211597  0.260721  0.274611  0.032405  0.012358 -0.010071
Lead correlation and date-cluster 95% interval 0.04737379279903748 [0.00844154 0.08592016]
Within-coin permutation p-value 0.0074962518740629685
Per-coin intervals
 coin   n         r       low     high
 ADA 303  0.073173 -0.035459 0.181327
 BNB 331 -0.004788 -0.116611 0.121210
 BTC 528  0.136501  0.056700 0.216624
DOGE 455  0.066116 -0.020683 0.145832
 ETH 519  0.054710 -0.033855 0.140732
LINK 248  0.033876 -0.077486 0.152826
 SOL 453  0.009379 -0.074498 0.094398
 XRP 449  0.032405 -0.064044 0.124890
Sensitivity
            variant  n_same     same  n_next     lead
Extended, human ≥3    3283 0.237505    3286 0.047374
 Starter, human ≥3    3283 0.222120    3286 0.049465
  Extended, all ≥3    3346 0.185280    3351 0.033582
Extended, human ≥5    2185 0.281460    2182 0.067933
Extended, human ≥1    4115 0.200852    4116 0.044335
Volatility regimes with date-cluster 95% bounds
    regime    n        r       low     high
     calm  996 0.056819 -0.013077 0.127699
   normal 1059 0.054968 -0.009156 0.117899
turbulent 1103 0.023738 -0.033287 0.084495
Rolling 90-day min/max -0.03538543851810702 0.1072981303701019
```
## Run the notebook

Open `Part_3.ipynb` from the Part 3 folder with NumPy, Pandas, Matplotlib, and Seaborn available. Keep the input CSVs in `data/` and run the cells in order. The nine charts are saved in `charts/`.
## How to read the lag chart

An offset of −1 compares today's sentiment with yesterday's return. An offset of 0 uses today's return, and +1 uses tomorrow's return. The strongest pooled result was about 0.27 at −1. The next-day result was about 0.05.
