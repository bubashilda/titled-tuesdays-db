INSERT INTO chess_base.game (game_id, white_name, white_surname, black_name, black_surname, result, opening_code, remainder_id, event)
VALUES
    -- Game 1
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Viswanathan', 'Anand', 'win', 'A13', '550e8400-e29b-41d4-a716-446655440001', 'FIDE World Chess Championship 2013'),
    -- Game 2
    (uuid_generate_v4(), 'Fabiano', 'Caruana', 'Levon', 'Aronian', 'draw', 'B12', '550e8400-e29b-41d4-a716-446655440002', 'Sinquefield Cup 2014'),
    -- Game 3
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Viswanathan', 'Anand', 'draw', 'D37', '550e8400-e29b-41d4-a716-446655440003', 'FIDE World Chess Championship 2014'),
    -- Game 4
    (uuid_generate_v4(), 'Anish', 'Giri', 'Magnus', 'Carlsen', 'draw', 'D85', '550e8400-e29b-41d4-a716-446655440004', 'Tata Steel Chess Tournament 2015'),
    -- Game 5
    (uuid_generate_v4(), 'Sergey', 'Karjakin', 'Fabiano', 'Caruana', 'win', 'D85', '550e8400-e29b-41d4-a716-446655440005', 'FIDE Candidates Tournament 2016'),
    -- Game 6
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Sergey', 'Karjakin', 'draw', 'D85', '550e8400-e29b-41d4-a716-446655440006', 'FIDE World Chess Championship 2016'),
    -- Game 7
    (uuid_generate_v4(), 'Hikaru', 'Nakamura', 'Ian', 'Nepomniachtchi', 'loss', 'D85', '550e8400-e29b-41d4-a716-446655440007', 'London Chess Classic 2017'),
    -- Game 8
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Anish', 'Giri', 'win', 'B12', '550e8400-e29b-41d4-a716-446655440008', 'Tata Steel Chess Tournament 2018'),
    -- Game 9
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Fabiano', 'Caruana', 'draw', 'D37', '550e8400-e29b-41d4-a716-446655440009', 'FIDE World Chess Championship 2018'),
    -- Game 10
    (uuid_generate_v4(), 'Ding', 'Liren', 'Hikaru', 'Nakamura', 'draw', 'D85', '550e8400-e29b-41d4-a716-446655440010', 'Sinquefield Cup 2019'),
    -- Game 11
    (uuid_generate_v4(), 'Teimour', 'Radjabov', 'Ding', 'Liren', 'win', 'B12', '550e8400-e29b-41d4-a716-446655440011', 'FIDE Chess World Cup 2019'),
    -- Game 12
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Wesley', 'So', 'draw', 'D85', '550e8400-e29b-41d4-a716-446655440012', 'Tata Steel Chess Tournament 2020'),
    -- Game 13
    (uuid_generate_v4(), 'Ian', 'Nepomniachtchi', 'Anish', 'Giri', 'win', 'B12', '550e8400-e29b-41d4-a716-446655440013', 'FIDE Candidates Tournament 2020-2021'),
    -- Game 14
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Ian', 'Nepomniachtchi', 'win', 'D37', '550e8400-e29b-41d4-a716-446655440014', 'FIDE World Chess Championship 2021'),
    -- Game 15
    (uuid_generate_v4(), 'Magnus', 'Carlsen', 'Hikaru', 'Nakamura', 'draw', 'D85', '550e8400-e29b-41d4-a716-446655440015', 'Norway Chess 2022');
