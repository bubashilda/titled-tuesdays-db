import pytest

@pytest.fixture(scope="session")
def db_config():
    return {
        'dbname': 'sems',
        'user': 'bubashilda',
        'password': '12345678',
        'host': 'localhost'
    }
