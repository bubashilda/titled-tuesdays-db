import pytest
import psycopg2
from psycopg2.extras import RealDictCursor

@pytest.fixture
def db_connection():
    conn = psycopg2.connect(
        dbname="sems",
        user="bubashilda",
        password="12345678",
        host="localhost"
    )
    yield conn
    conn.close()

def test_top_10_players_by_rating(db_connection):
    expected_results = [
    {'name': 'Magnus', 'surname': 'Carlsen', 'rating': 2830},
    {'name': 'Ian', 'surname': 'Nepomniachtchi', 'rating': 2795},
    {'name': 'Ding', 'surname': 'Liren', 'rating': 2788},
    {'name': 'Alireza', 'surname': 'Firouzja', 'rating': 2785},
    {'name': 'Fabiano', 'surname': 'Caruana', 'rating': 2782},
    {'name': 'Hikaru', 'surname': 'Nakamura', 'rating': 2780},
    {'name': 'Anish', 'surname': 'Giri', 'rating': 2761},
    {'name': 'Wesley', 'surname': 'So', 'rating': 2760},
    {'name': 'Viswanathan', 'surname': 'Anand', 'rating': 2754},
    {'name': 'Vladimir', 'surname': 'Kramnik', 'rating': 2753}
    ]

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT name,
                   surname,
                   (SELECT rating
                    FROM chess_base.rating_storage AS sub
                    WHERE gm_name = main.name
                      AND gm_surname = main.surname
                      AND valid_to = '9999-12-31 23:59:59.000000') AS rating
            FROM chess_base.grandmaster AS main
            ORDER BY rating DESC
            LIMIT 10
        """)

        actual_results = cursor.fetchall()

        for i, (actual, expected) in enumerate(zip(actual_results, expected_results)):
            assert actual == expected, \
                f"Несоответствие в строке {i+1}:\nОжидалось: {expected}\nПолучено: {actual}"

        assert actual_results == expected_results, \
            "Фактические результаты не полностью соответствуют ожидаемым"

def test_most_popular_openings(db_connection):
    expected_openings = {
        'English',
        'Queen\'s Gambit Declined',
        'Caro-Kann Defense'
    }

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT name AS opening
            FROM chess_base.game
            JOIN chess_base.opening ON game.opening_code = opening.eco_code
            GROUP BY name
            ORDER BY COUNT(*)
            LIMIT 3
        """)

        actual_openings = {row['opening'] for row in cursor.fetchall()}

        assert actual_openings == expected_openings, \
            f"Ожидались дебюты: {expected_openings}, получено: {actual_openings}"

def test_black_players_above_average(db_connection):
    expected_results = [
        # {'black_name': 'Hikaru', 'black_surname': 'Nakamura'},
        # {'black_name': 'Ian', 'black_surname': 'Nepomniachtchi'},
        # {'black_name': 'Anish', 'black_surname': 'Giri'},
        # {'black_name': 'Fabiano', 'black_surname': 'Caruana'},
        {'black_name': 'Viswanathan', 'black_surname': 'Anand'}
    ]

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT black_name, black_surname
            FROM chess_base.game
            GROUP BY black_name, black_surname
            HAVING COUNT(*) > (SELECT AVG(cnt)
                              FROM (SELECT COUNT(*) AS cnt
                                    FROM chess_base.game AS sub
                                    GROUP BY sub.white_name, sub.white_surname) AS avg)
        """)

        actual_results = cursor.fetchall()

        for i, (actual, expected) in enumerate(zip(actual_results, expected_results)):
            assert actual == expected, \
                f"Несоответствие в строке {i+1}:\nОжидалось: {expected}\nПолучено: {actual}"

        assert actual_results == expected_results, \
            "Фактические результаты не полностью соответствуют ожидаемым"

def test_top_ranked_players_by_event(db_connection):
    expected_results = [
        {'event': 'FIDE Candidates Tournament 2016', 'white_name': 'Sergey', 'white_surname': 'Karjakin', 'rank': 1},
        {'event': 'FIDE Candidates Tournament 2020-2021', 'white_name': 'Ian', 'white_surname': 'Nepomniachtchi', 'rank': 1},
        {'event': 'FIDE Chess World Cup 2019', 'white_name': 'Teimour', 'white_surname': 'Radjabov', 'rank': 1}
    ]

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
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
            SELECT * FROM ranked_players WHERE rank <= 3
            LIMIT 3
        """)

        actual_results = cursor.fetchall()

        for i, (actual, expected) in enumerate(zip(actual_results, expected_results)):
            assert actual == expected, \
                f"Несоответствие в строке {i+1}:\nОжидалось: {expected}\nПолучено: {actual}"

        assert actual_results == expected_results, \
            "Фактические результаты не полностью соответствуют ожидаемым"

def test_cities_with_multiple_events(db_connection):
    expected_result = {'city': 'Saint Louis'}

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT city
            FROM chess_base.event
            GROUP BY city
            HAVING COUNT(*) >= 3
            LIMIT 1
        """)

        actual_result = cursor.fetchone()

        assert actual_result is not None, "Запрос не вернул ни одной строки"
        assert 'city' in actual_result, "Столбец должен называться 'city'"
        assert actual_result == expected_result, \
            f"Ожидалось: {expected_result}, получено: {actual_result}"

def test_game_results_distribution(db_connection):
    expected_results = [
        {'result': 'loss', 'count': 1},
        {'result': 'draw', 'count': 8},
        {'result': 'win', 'count': 7}
    ]

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT result, COUNT(*) AS count
            FROM chess_base.game
            GROUP BY result
        """)

        actual_results = cursor.fetchall()

        assert len(actual_results) == 3, f"Ожидалось 3 результата, получено {len(actual_results)}"

        for actual, expected in zip(sorted(actual_results, key=lambda x: x['result']),
                                 sorted(expected_results, key=lambda x: x['result'])):
            assert actual == expected, \
                f"Несоответствие:\nОжидалось: {expected}\nПолучено: {actual}"

        assert sorted(actual_results, key=lambda x: x['result']) == \
               sorted(expected_results, key=lambda x: x['result']), \
               "Фактические результаты не соответствуют ожидаемым"

def test_fide_world_championship_cities(db_connection):
    expected_results = [
        {'city': 'Chennai'},
        {'city': 'Sochi'},
        {'city': 'New York'},
        {'city': 'London'},
        {'city': 'Dubai'},
        {'city': 'Astana'}
    ]

    with db_connection.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT city
            FROM chess_base.event
            WHERE name LIKE 'FIDE World Chess Championship %'
        """)

        actual_results = cursor.fetchall()

        assert len(actual_results) == 6, f"Ожидалось 6 городов, получено {len(actual_results)}"

        for actual, expected in zip(sorted(actual_results, key=lambda x: x['city']),
                                 sorted(expected_results, key=lambda x: x['city'])):
            assert actual == expected, \
                f"Несоответствие:\nОжидалось: {expected}\nПолучено: {actual}"

        assert sorted(actual_results, key=lambda x: x['city']) == \
               sorted(expected_results, key=lambda x: x['city']), \
               "Фактические города не соответствуют ожидаемым"
