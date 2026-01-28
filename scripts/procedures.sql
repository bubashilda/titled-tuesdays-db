CREATE OR REPLACE PROCEDURE chess_base.cleanup_old_ratings(
    p_cutoff_date TIMESTAMP WITHOUT TIME ZONE
)
AS $$
DECLARE
    v_deleted_count INTEGER;
BEGIN
    DELETE FROM chess_base.rating_storage
    WHERE valid_to < p_cutoff_date;

    GET DIAGNOSTICS v_deleted_count = ROW_COUNT;

    RAISE NOTICE 'Удалено % устаревших записей рейтингов', v_deleted_count;
END;
$$ LANGUAGE plpgsql;

-- CALL chess_base.cleanup_old_ratings(CURRENT_TIMESTAMP::TIMESTAMP WITHOUT TIME ZONE);
