-- Гроссмейстеры топ-10 по рейтингу

SELECT name,
       surname,
       (SELECT rating
        FROM chess_base.rating_storage AS sub
        WHERE gm_name = main.name
          AND gm_surname = main.surname
          AND valid_to = '9999-12-31 23:59:59.000000') AS rating
FROM chess_base.grandmaster AS main
ORDER BY rating DESC
LIMIT 10;


-- Топ 3 разыгранных дебюта

SELECT name AS opening
FROM chess_base.game
         JOIN chess_base.opening
              ON game.opening_code = opening.eco_code
GROUP BY name
ORDER BY COUNT(*)
LIMIT 3;


-- Шахматисты, сыгравшие черными больше партий, чем в среднем

SELECT black_name, black_surname
FROM chess_base.game
GROUP BY black_name, black_surname
HAVING COUNT(*) > (SELECT AVG(cnt)
                   FROM (SELECT COUNT(*) AS cnt
                         FROM chess_base.game AS sub
                         GROUP BY sub.white_name, sub.white_surname) AS avg);


-- На каком турнире было сыграно больше всего партий

SELECT name
FROM chess_base.event
         RIGHT JOIN chess_base.game
                    ON event.name = game.event
GROUP BY name
HAVING COUNT(*) >= ALL (SELECT COUNT(*)
                        FROM chess_base.game
                        GROUP BY game.event);


-- Топ-3 гроссмейстера на турнирах

WITH ranked_players AS (
    SELECT
        event,
        white_name,
        white_surname,
        DENSE_RANK() OVER (PARTITION BY event ORDER BY rating DESC) AS rank
    FROM chess_base.game
    JOIN chess_base.rating_storage
        ON gm_name = white_name
        AND gm_surname = white_surname
        AND valid_to = '9999-12-31 23:59:59.000000'
)
SELECT * FROM ranked_players WHERE rank <= 3;


-- Города, в которых проводилось хотя бы 3 турнира

SELECT city
FROM chess_base.event
GROUP BY city
HAVING COUNT(*) >= 3
LIMIT 1;


-- Количество игр, в которых белыми играл Магнус Карлсен

SELECT COUNT(*) AS count
FROM chess_base.game
WHERE white_name = 'Magnus'
  AND white_surname = 'Carlsen';


-- Общая статистика результатов партий

SELECT result, COUNT(*) AS count
FROM chess_base.game
GROUP BY result;


-- Города, в которых проводился проводился FIDE World Chess Championship

SELECT city
FROM chess_base.event
WHERE name LIKE 'FIDE World Chess Championship %';


-- Города России, в которых проводились турниры

SELECT city
FROM chess_base.event
         JOIN chess_base.city AS match
              ON match.name = city
WHERE match.country = 'Russia';


-- Самый продолжительный турнир

SELECT name, MAX(EXTRACT(DAY FROM AGE(date_end, date_start))) AS days
FROM chess_base.event
GROUP BY name
ORDER BY days DESC
LIMIT 1;


-- Самый популярный контроль времени

SELECT time_control, COUNT(*)
FROM chess_base.event
GROUP BY time_control
ORDER BY COUNT(*) DESC
LIMIT 1;
