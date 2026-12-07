DROP VIEW IF EXISTS analysis_panel;
DROP VIEW IF EXISTS calendar_returns;
DROP TABLE IF EXISTS posts_scored;
DROP TABLE IF EXISTS daily_sentiment;
DROP TABLE IF EXISTS prices_daily;
DROP TABLE IF EXISTS coins;

CREATE TABLE coins (
    symbol VARCHAR(12) PRIMARY KEY NOT NULL,
    name VARCHAR(80) NOT NULL,
    category VARCHAR(40) NOT NULL
);

CREATE TABLE prices_daily (
    symbol VARCHAR(12) NOT NULL,
    trade_date CHAR(10) NOT NULL,
    day_no INTEGER NOT NULL,
    open_price DOUBLE NOT NULL CHECK (open_price > 0),
    high_price DOUBLE NOT NULL CHECK (high_price > 0),
    low_price DOUBLE NOT NULL CHECK (low_price > 0),
    close_price DOUBLE NOT NULL CHECK (close_price > 0),
    volume_usd DOUBLE,
    PRIMARY KEY (symbol, day_no),
    UNIQUE (symbol, trade_date),
    FOREIGN KEY (symbol) REFERENCES coins (symbol)
);

CREATE TABLE daily_sentiment (
    symbol VARCHAR(12) NOT NULL,
    trade_date CHAR(10) NOT NULL,
    day_no INTEGER NOT NULL,
    n_posts INTEGER NOT NULL CHECK (n_posts > 0),
    avg_score DOUBLE NOT NULL,
    pos_share DOUBLE NOT NULL,
    neg_share DOUBLE NOT NULL,
    n_posts_all INTEGER NOT NULL CHECK (n_posts_all >= n_posts),
    avg_score_all DOUBLE NOT NULL,
    PRIMARY KEY (symbol, day_no),
    UNIQUE (symbol, trade_date),
    FOREIGN KEY (symbol) REFERENCES coins (symbol)
);

CREATE TABLE posts_scored (
    post_id VARCHAR(24) NOT NULL,
    symbol VARCHAR(12) NOT NULL,
    post_date CHAR(10) NOT NULL,
    post_hour INTEGER NOT NULL CHECK (post_hour BETWEEN 0 AND 23),
    source VARCHAR(40) NOT NULL,
    is_bot INTEGER NOT NULL CHECK (is_bot IN (0, 1)),
    raw_score DOUBLE NOT NULL,
    compound DOUBLE NOT NULL,
    label VARCHAR(10) NOT NULL,
    PRIMARY KEY (post_id, symbol),
    FOREIGN KEY (symbol) REFERENCES coins (symbol)
);
