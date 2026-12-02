# ER-диаграмма базы данных платформы бронирования коворкингов

- Связь M:N между пользователями и коворкингами через промежуточную сущность `coworking_staff`, так как один сотрудник/менеджер может работать в нескольких коворкингах, а один коворкинг может иметь несколько сотрудников/менеджеров
- Сущность `coworking_staff` является зависимой ассоциативной сущностью и имеет составной первичный ключ (`coworking_id`, `user_id`)
- Рекурсивные связи и многозначные атрибуты отсутствуют

```mermaid
---
config:
  theme: base
  layout: elk
  themeVariables:
    darkMode: true
    primaryColor: "#213B56"
    primaryBorderColor: "#437BC8"
    primaryTextColor: "#E6EDF3"
    secondaryColor: "#192633"
    tertiaryColor: "#192633"
    lineColor: "#8B9DB0"
    textColor: "#E6EDF3"
---
erDiagram

    app_user {
        bigint user_id PK
        text full_name
        text email UK
        text phone
        text password_hash
        text role
        text status
        timestamptz created_at
        timestamptz updated_at
    }

    coworking {
        bigint coworking_id PK
        text title
        text description
        text address
        text phone
        text status
        timestamptz created_at
        timestamptz updated_at
    }

    coworking_staff {
        bigint coworking_id PK, FK
        bigint user_id PK, FK
        timestamptz assigned_at
    }

    workspace {
        bigint workspace_id PK
        bigint coworking_id FK
        text title
        text description
        text type
        int capacity
        numeric price
        text status
        timestamptz created_at
        timestamptz updated_at
    }

    booking {
        bigint booking_id PK
        bigint user_id FK
        bigint workspace_id FK
        timestamptz start_time
        timestamptz end_time
        numeric price
        text status
        timestamptz created_at
        timestamptz updated_at
    }

    payment {
        bigint payment_id PK
        bigint booking_id FK, UK
        numeric amount
        text status
        timestamptz created_at
        timestamptz updated_at
    }

    app_user ||..o{ booking : "создает бронирования"
    coworking ||..o{ workspace : "содержит рабочие пространства"
    workspace ||..o{ booking : "имеет бронирование"
    booking ||..o| payment : "имеет оплату"
    app_user ||--o{ coworking_staff : "имеет назначения"
    coworking ||--o{ coworking_staff : "имеет персонал"
```
