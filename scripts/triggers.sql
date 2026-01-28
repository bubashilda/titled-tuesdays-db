-- Обновление рейтинга через представление

CREATE OR REPLACE FUNCTION chess_base.manual_rating_update() RETURNS TRIGGER AS
$$
DECLARE
    prev_rating INT;
BEGIN
    SELECT rating INTO prev_rating
    FROM chess_base.rating_storage
    WHERE gm_name = NEW.name AND gm_surname = NEW.surname
    AND valid_to = '9999-12-31 23:59:59';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No current rating found for % %', NEW.name, NEW.surname;
    END IF;

    UPDATE chess_base.rating_storage
    SET valid_to = NOW()
    WHERE gm_name = NEW.name AND gm_surname = NEW.surname
    AND valid_to = '9999-12-31 23:59:59';

    INSERT INTO chess_base.rating_storage
    VALUES (
        uuid_generate_v4(),
        NEW.current_rating,
        NOW(),
        '9999-12-31 23:59:59',
        NEW.name,
        NEW.surname
    );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tr_gm_rating
INSTEAD OF UPDATE ON chess_base.current_ratings
FOR EACH ROW EXECUTE FUNCTION chess_base.manual_rating_update();

-- Добавление события через представление

CREATE OR REPLACE FUNCTION chess_base.insert_event() RETURNS TRIGGER AS
$$
BEGIN
    INSERT INTO chess_base.event VALUES (new.event_name, new.city, new.date_start, new.date_end, new.time_control);
    RETURN NEW;
END
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_new_event
INSTEAD OF INSERT ON chess_base.event_details
FOR EACH ROW EXECUTE FUNCTION chess_base.insert_event();

-- Обновление рейтинга в результате игры

CREATE OR REPLACE FUNCTION chess_base.update_rating_after_game() RETURNS TRIGGER AS
$$
DECLARE
    prev_white_rating INT;
    prev_black_rating INT;
BEGIN
    SELECT rating
    FROM chess_base.rating_storage
    WHERE gm_name = NEW.white_name
      AND gm_surname = NEW.white_surname
      AND valid_to = '9999-12-31 23:59:59'
    INTO prev_white_rating;

    SELECT rating
    FROM chess_base.rating_storage
    WHERE gm_name = NEW.black_name
      AND gm_surname = NEW.black_surname
      AND valid_to = '9999-12-31 23:59:59'
    INTO prev_black_rating;

    IF NEW.result = 'win' THEN
        UPDATE chess_base.rating_storage
        SET valid_to = CURRENT_TIMESTAMP
        WHERE (gm_name = NEW.white_name AND gm_surname = NEW.white_surname)
           OR (gm_name = NEW.black_name AND gm_surname = NEW.black_surname)
        AND valid_to = '9999-12-31 23:59:59';

        INSERT INTO chess_base.rating_storage (rating_id, rating, valid_from, valid_to, gm_name, gm_surname)
        VALUES
            (gen_random_uuid(), prev_white_rating + 3, CURRENT_TIMESTAMP, '9999-12-31 23:59:59', NEW.white_name, NEW.white_surname),
            (gen_random_uuid(), prev_black_rating - 3, CURRENT_TIMESTAMP, '9999-12-31 23:59:59', NEW.black_name, NEW.black_surname);

    ELSIF NEW.result = 'loss' THEN
        UPDATE chess_base.rating_storage
        SET valid_to = CURRENT_TIMESTAMP
        WHERE (gm_name = NEW.white_name AND gm_surname = NEW.white_surname)
           OR (gm_name = NEW.black_name AND gm_surname = NEW.black_surname)
        AND valid_to = '9999-12-31 23:59:59';

        INSERT INTO chess_base.rating_storage (rating_id, rating, valid_from, valid_to, gm_name, gm_surname)
        VALUES
            (gen_random_uuid(), prev_white_rating - 3, CURRENT_TIMESTAMP, '9999-12-31 23:59:59', NEW.white_name, NEW.white_surname),
            (gen_random_uuid(), prev_black_rating + 3, CURRENT_TIMESTAMP, '9999-12-31 23:59:59', NEW.black_name, NEW.black_surname);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_new_game
AFTER INSERT ON chess_base.game
FOR EACH ROW EXECUTE FUNCTION chess_base.update_rating_after_game();
