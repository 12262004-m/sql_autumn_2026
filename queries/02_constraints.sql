-- 1. Вставка корректных данных
INSERT INTO app_user (full_name, email, phone, password_hash, role)
VALUES
    ('Иван Иванов', 'ivan@example.com', '+79001111111', 'test_hash_1', 'client'),
    ('Анна Сидорова', 'anna@example.com', '+79002222222', 'test_hash_2', 'worker'),
    ('Мария Петрова', 'maria@example.com', '+79003333333', 'test_hash_3', 'manager'),
    ('Алексей Алексеев', 'alex@example.com', '+79004444444', 'test_hash_4', 'admin');

INSERT INTO coworking (title, address, phone)
VALUES
    ('Коворкинг №1', 'Невский проспект, 10', '+79111111111'),
    ('Коворкинг №2', 'Лиговский проспект, 20', '+79222222222');

INSERT INTO coworking_staff (coworking_id, user_id)
VALUES
    (1, 2),
    (1, 3),
    (2, 2);

INSERT INTO workspace (coworking_id, title, type, capacity, price)
VALUES
    (1, 'Простое рабочее место №1', 'general', 1, 300.00),
    (1, 'Переговорная №1', 'meeting_room', 4, 500.00),
    (2, 'Лекторий №1', 'lecture_room', 4, 700.00);

INSERT INTO booking (user_id, workspace_id, start_time, end_time, price, status)
VALUES
    (1, 2, '2026-12-10 10:00:00+03', '2026-12-10 12:00:00+03', 1000.00, 'confirmed');

INSERT INTO payment (booking_id, amount, status)
VALUES
    (1, 1000.00, 'success');


-- 2. Чтение
SELECT * FROM app_user;
SELECT * FROM coworking;
SELECT * FROM coworking_staff;
SELECT * FROM workspace;
SELECT * FROM booking;
SELECT * FROM payment;


-- 3. Негативные тесты
-- Повторяющийся идентификатор пользователя
-- Ошибка: duplicate key value
INSERT INTO app_user (user_id, full_name, email, phone, password_hash)
VALUES (1, 'Тест', 'test@example.com', '+79000000000', 'test_hash');

-- Повторное назначение сотрудника в коворкинг
-- Ошибка: duplicate key value
INSERT INTO coworking_staff (coworking_id, user_id)
VALUES (1, 2);

-- Повторяющийся email пользователя
-- Ошибка: duplicate key value
INSERT INTO app_user (full_name, email, phone, password_hash)
VALUES ('Тест', 'ivan@example.com', '+79000000000', 'test_hash');

-- Повторная оплата одного бронирования
-- Ошибка: duplicate key value
INSERT INTO payment (booking_id, amount, status)
VALUES (1, 1000.00, 'success');

-- Назначение сотрудника в несуществующий коворкинг
-- Ошибка: violates foreign key constraint
INSERT INTO coworking_staff (coworking_id, user_id)
VALUES (999999, 2);

-- Оплата несуществующего бронирования
-- Ошибка: violates foreign key constraint
INSERT INTO payment (booking_id, amount)
VALUES (999999, 1000.00);

-- Недопустимая роль пользователя
-- Ошибка: violates check constraint
UPDATE app_user SET role = 'unknown' WHERE user_id = 1;

-- Нулевая вместимость рабочего пространства
-- Ошибка: violates check constraint
UPDATE workspace SET capacity = 0 WHERE workspace_id = 1;

-- Отрицательная стоимость аренды
-- Ошибка: violates check constraint
UPDATE workspace SET price = -100 WHERE workspace_id = 1;

-- Отрицательная стоимость бронирования
-- Ошибка: violates check constraint
UPDATE booking SET price = -100 WHERE booking_id = 1;

-- Недопустимый статус бронирования
-- Ошибка: violates check constraint
UPDATE booking SET status = 'unknown' WHERE booking_id = 1;

-- Время окончания бронирования меньше времени начала
-- Ошибка: violates check constraint
UPDATE booking
SET end_time = '2026-12-10 09:00:00+03'
WHERE booking_id = 1;

-- Пересечение активных бронирований
-- Ошибка: violates exclusion constraint
INSERT INTO booking (user_id, workspace_id, start_time, end_time, price)
VALUES (1, 2, '2026-12-10 11:00:00+03', '2026-12-10 13:00:00+03', 1000.00);

-- Удаление пользователя с бронированием
-- Ошибка: violates foreign key constraint
DELETE FROM app_user WHERE user_id = 1;

-- Отсутствие обязательного имени пользователя
-- Ошибка: violates not-null constraint
INSERT INTO app_user (full_name, email, phone, password_hash)
VALUES (NULL, 'test@example.com', '+79000000000', 'test_hash');


-- 4. Позитивные тесты
-- Дата создания и обновления заполнена автоматически
-- Результат: role = client, status = active,
INSERT INTO app_user (full_name, email, phone, password_hash)
VALUES ('Тест', 'default@example.com', '+79000000000', 'test_hash')
RETURNING role, status, created_at, updated_at;

-- Бронирования не пересекаются
-- Результат: успешный INSERT
INSERT INTO booking (user_id, workspace_id, start_time, end_time, price)
VALUES (1, 2, '2026-12-10 12:00:00+03', '2026-12-10 14:00:00+03', 1000.00);

-- Пересечение с отмененным бронированием допускается
-- Результат: успешный INSERT
INSERT INTO booking (user_id, workspace_id, start_time, end_time, price, status)
VALUES (1, 2, '2026-12-10 11:00:00+03', '2026-12-10 13:00:00+03', 1000.00, 'cancelled');


-- 5. Проверка ON DELETE CASCADE
-- Удаление сотрудника и связанных с ним назначений
-- Результат: назначения удаляются автоматически
BEGIN;
DELETE FROM app_user WHERE user_id = 2;
SELECT * FROM coworking_staff WHERE user_id = 2;
ROLLBACK;
