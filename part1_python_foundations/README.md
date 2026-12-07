# Part 1 · Python foundations

For Part 1, I use the five synthetic CSVs supplied with the project. The notebook keeps the last price row for each ticker and UTC date, repairs supported price unit errors, swaps reversed high and low prices, and drops stale rows. Blank volume stays unknown. Date sets identify missing days and show which dates have prices for every coin.

My post analysis starts by keeping the first occurrence of each ID and removes repeated normalized text for the same tickers within 15 minutes. An account is marked bot-like when it is younger than 60 days and has fewer than 150 followers. That catches some repeated campaigns, but it can also flag real newcomers.

The loader returns a list of dictionaries so fields can be read by name. Tuple keys identify a coin and day, sets track unique dates, and counters collect bot and sentiment results. A nested dictionary groups sentiment counts by source. The shared numeric conversion function handles bad values in prices, volume, engagement, and account metadata.

My example is “not very bullish.” The word “bullish” scores 2, “very” multiplies it to 3, and “not” flips it to −3. The run produced 4,300 clean prices and 32,414 clean posts. All eight scorer tests passed.
## Run the notebook

Open `Part_1.ipynb` from the Part 1 folder with Pandas available. Keep the five CSVs in the `data/` folder next to the notebook. Run the cells in order to reproduce the cleaning counts and scorer tests.
## Sentiment coverage

The starter lexicon matched at least one word in 53.9% of English posts. After adding slang and emoji, coverage rose to 67.7%. More posts received a score, but that alone does not show that the scores were more accurate.
