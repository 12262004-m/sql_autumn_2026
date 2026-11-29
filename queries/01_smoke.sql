-- 1. Версия
SELECT version();

-- 2. Вставка корректных данных
INSERT INTO app_user (full_name, email, phone, password_hash, role)
VALUES
    ('Иван Иванов', 'ivan@example.com', '+79001111111', 'test_hash_1', 'client'),
    ('Анна Сидорова', 'anna@example.com', '+79002222222', 'test_hash_2', 'worker'),
    ('Мария Петрова', 'maria@example.com', '+79003333333', 'test_hash_3', 'manager'),
    ('Алексей Алексеев', 'alex@example.com', '+79004444444', 'test_hash_4', 'admin');

INSERT INTO workspace (title, type, capacity, price)
VALUES
    ('Простое рабочее место №1', 'general', 1, 300.00),
    ('Переговорная №1', 'meeting_room', 4, 500.00),
    ('Лекторий №1', 'lecture_room', 4, 700.00);

INSERT INTO booking (user_id, workspace_id, start_time, end_time, price)
VALUES
    (1, 1, '2026-12-10 10:00:00+03', '2026-12-10 12:00:00+03', 600.00);

-- 3. Чтение
SELECT * FROM app_user;
SELECT * FROM workspace;
SELECT * FROM booking;

-- 4. Негативный тест FK: ожидается ошибка
-- Пользователя и рабочего пространства не существуют
-- INSERT INTO booking (user_id, workspace_id, start_time, end_time, price)
-- VALUES (999999, 999999, '2026-12-10 10:00:00+03', '2026-12-10 12:00:00+03', 600.00);
