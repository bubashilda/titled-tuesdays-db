-- Ускорение JOIN по id миттельшпиля

CREATE INDEX chess_base.idx_moves_id_hash ON chess_base.moves USING HASH (moves_id);

CREATE INDEX chess_base.idx_games_remainder_id_hash ON chess_base.game USING HASH (remainder_id);

-- Выборка дебюта

CREATE INDEX chess_base.idx__opening ON chess_base.game(opening_code);

CREATE INDEX chess_base.idx_game_opening ON chess_base.opening(eco_code);

-- Ускорение выборки партий определенного гроссмейстера

CREATE INDEX chess_base.idx_games_players ON chess_base.game(white_name, white_surname, black_name, black_surname);
