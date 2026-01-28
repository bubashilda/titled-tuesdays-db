CREATE OR REPLACE VIEW chess_base.current_ratings AS
SELECT
    gm.name,
    gm.surname,
    gm.country,
    rs.rating AS current_rating
FROM
    chess_base.grandmaster gm
JOIN
    chess_base.rating_storage rs ON gm.name = rs.gm_name AND gm.surname = rs.gm_surname
WHERE
    rs.valid_to = '9999-12-31 23:59:59'
ORDER BY
    rs.rating DESC;


CREATE VIEW chess_base.event_details AS
SELECT
    e.name AS event_name,
    e.date_start,
    e.date_end,
    e.time_control,
    c.name AS city,
    c.country
FROM
    chess_base.event e
JOIN
    chess_base.city c ON e.city = c.name
ORDER BY
    e.date_start DESC;
