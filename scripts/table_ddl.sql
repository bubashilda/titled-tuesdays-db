CREATE SCHEMA chess_base;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS chess_base.city
(
    name    VARCHAR(128) PRIMARY KEY,
    country VARCHAR(128)
);

CREATE TABLE IF NOT EXISTS chess_base.grandmaster
(
    name    VARCHAR(128),
    surname VARCHAR(128),
    country VARCHAR(128),

    PRIMARY KEY (name, surname)
);

CREATE TABLE IF NOT EXISTS chess_base.event
(
    name         VARCHAR(128) PRIMARY KEY,
    city         VARCHAR(128) REFERENCES chess_base.city (name),
    date_start   DATE,
    date_end     DATE,
    time_control VARCHAR(128)
);

CREATE TABLE IF NOT EXISTS chess_base.opening
(
    eco_code VARCHAR(3) PRIMARY KEY,
    name     VARCHAR(128) NOT NULL,
    san_seq  TEXT         NOT NULL
);

CREATE TABLE IF NOT EXISTS chess_base.moves
(
    moves_id UUID PRIMARY KEY,
    san_seq  TEXT
);

CREATE TYPE RESULT AS ENUM ('draw', 'win', 'loss');

CREATE TABLE IF NOT EXISTS chess_base.game
(
    game_id       UUID PRIMARY KEY,
    white_name    VARCHAR(128),
    white_surname VARCHAR(128),
    black_name    VARCHAR(128),
    black_surname VARCHAR(128),
    result        RESULT NOT NULL,
    opening_code  VARCHAR(3) REFERENCES chess_base.opening (eco_code),
    remainder_id  UUID REFERENCES chess_base.moves (moves_id),
    event         VARCHAR(128) REFERENCES chess_base.event (name),

    FOREIGN KEY (white_name, white_surname) REFERENCES chess_base.grandmaster (name, surname),
    FOREIGN KEY (black_name, black_surname) REFERENCES chess_base.grandmaster (name, surname)
);

CREATE TABLE IF NOT EXISTS chess_base.rating_storage
(
    rating_id  UUID PRIMARY KEY,
    rating     INTEGER   NOT NULL,
    valid_from TIMESTAMP NOT NULL,
    valid_to   TIMESTAMP NOT NULL DEFAULT '9999-12-31 23:59:59',
    gm_name    VARCHAR(128),
    gm_surname VARCHAR(128),

    FOREIGN KEY (gm_name, gm_surname) REFERENCES chess_base.grandmaster (name, surname)
);

