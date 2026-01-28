CREATE OR REPLACE FUNCTION chess_base.find_eco_code_for_game(game TEXT) RETURNS TEXT AS
$$
DECLARE
    code TEXT;
BEGIN
    SELECT eco_code
    FROM chess_base.opening
    WHERE STRPOS(game, san_seq) > 0
    ORDER BY LENGTH(san_seq)
    LIMIT 1
    INTO code;

    RETURN COALESCE(code, 'A00');
END;
$$ LANGUAGE plpgsql;



CREATE OR REPLACE FUNCTION chess_base.extract_endgame_and_insert_into_moves(game TEXT) RETURNS UUID AS
$$
DECLARE
    code TEXT;
    id   UUID;
BEGIN
    code = chess_base.find_eco_code_for_game(game);

    id = uuid_generate_v4();

    INSERT INTO moves(moves_id, san_seq)
    VALUES (id,
            SUBSTRING(
                    game,
                    (SELECT LENGTH(san_seq)
                     FROM chess_base.opening
                     WHERE eco_code = code
                     LIMIT 1) + 1
            ));

    RETURN id;
END;
$$ LANGUAGE plpgsql;


