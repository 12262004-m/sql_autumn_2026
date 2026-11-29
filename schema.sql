CREATE EXTENSION IF NOT EXISTS btree_gist;


CREATE TABLE app_user (
    user_id BIGSERIAL PRIMARY KEY,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'client' CHECK (role IN ('client', 'worker', 'manager', 'admin')),
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'blocked')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


CREATE TABLE coworking (
    coworking_id BIGSERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    address TEXT NOT NULL,
    phone TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


CREATE TABLE coworking_staff (
    coworking_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (coworking_id, user_id),

    -- При удалении коворкинга удаляется персонал
    FOREIGN KEY (coworking_id)
        REFERENCES coworking(coworking_id)
        ON DELETE CASCADE,

    -- При удалении пользователя удаляются назначения
    FOREIGN KEY (user_id)
        REFERENCES app_user(user_id)
        ON DELETE CASCADE
);


CREATE TABLE workspace (
    workspace_id BIGSERIAL PRIMARY KEY,
    coworking_id BIGINT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    type TEXT NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'unavailable')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Запрет на удаление коворкинга если там есть рабочие пространства
    FOREIGN KEY (coworking_id)
        REFERENCES coworking(coworking_id)
        ON DELETE RESTRICT
);


CREATE TABLE booking (
    booking_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    workspace_id BIGINT NOT NULL,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled', 'expired')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Запрет на удаление пользователя, чтобы сохранить историю бронирований
    FOREIGN KEY (user_id)
        REFERENCES app_user(user_id)
        ON DELETE RESTRICT,

    -- Запрет на удаление пространства если есть связанные бронирования
    FOREIGN KEY (workspace_id)
        REFERENCES workspace(workspace_id)
        ON DELETE RESTRICT,

    CONSTRAINT valid_booking_period
        CHECK (end_time > start_time),

    CONSTRAINT no_overlapping_bookings
        EXCLUDE USING gist (
            workspace_id WITH =,
            tstzrange(start_time, end_time, '[)') WITH &&
        )
        WHERE (status IN ('pending', 'confirmed', 'in_progress'))
);


CREATE TABLE payment (
    payment_id BIGSERIAL PRIMARY KEY,
    booking_id BIGINT NOT NULL UNIQUE,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'success', 'failed', 'refunded')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Запрет на удаление бронирования, чтобы сохранить инфо об оплате
    FOREIGN KEY (booking_id)
        REFERENCES booking(booking_id)
        ON DELETE RESTRICT
);


COMMENT ON TABLE coworking_staff IS
    'Работники коворкингов (менеджеры и сотрудники)';

COMMENT ON COLUMN workspace.price IS
    'Стоимость одного часа аренды';

COMMENT ON COLUMN booking.price IS
    'Итоговая стоимость';

COMMENT ON COLUMN payment.booking_id IS
    'Ссылка на бронирование';