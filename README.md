# Financial API

JSON API built with Rails 8 (API-only mode), PostgreSQL, and JWT bearer authentication.

## Requirements

* Ruby 3.4.2 (see `.ruby-version`)
* PostgreSQL

## Setup

```bash
bundle install
bin/rails db:prepare
```

## Running

```bash
bin/rails server
```

The API listens on `http://localhost:3000` by default. `GET /up` returns 200 once the
app has booted, which is useful as a health check.

## Authentication

Tokens are HS256 JWTs signed with `secret_key_base` and expire **one hour** after they
are issued. Every endpoint except `POST /api/v1/users` and `POST /api/v1/sessions` requires the token
in an `Authorization: Bearer <token>` header; requests without a valid token get a 401.

Amounts are always integer **cents** — `5000` means $50.00. There are no floats anywhere
in the money path.

## Endpoints

| Method | Path                   | Auth | Description                               |
| ------ | ---------------------- | ---- | ----------------------------------------- |
| POST   | `/api/v1/users`        | no   | Register a new user                       |
| POST   | `/api/v1/sessions`     | no   | Exchange credentials for a token          |
| GET    | `/api/v1/users/:id`    | yes  | Return the authenticated user and balance |
| POST   | `/api/v1/deposit`      | yes  | Add funds to the authenticated user       |
| POST   | `/api/v1/withdrawal`   | yes  | Remove funds from the authenticated user  |
| POST   | `/api/v1/transfer`     | yes  | Move funds to another user                |

---

### Create a user

```bash
curl -i -X POST http://localhost:3000/api/v1/users \
  -H 'Content-Type: application/json' \
  -d '{"email":"alice@example.com","password":"secret123"}'
```

```json
{
  "id": 1,
  "email": "alice@example.com",
  "balance_cents": 0,
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}
```

### Log in

```bash
curl -i -X POST http://localhost:3000/api/v1/sessions \
  -H 'Content-Type: application/json' \
  -d '{"email":"alice@example.com","password":"secret123"}'
```

```json
{
  "user": { "id": 1, "email": "alice@example.com" },
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}
```

### Check a balance

```bash
curl -i http://localhost:3000/api/v1/users/1 \
  -H 'Authorization: Bearer PASTE_TOKEN_HERE'
```

```json
{ "id": 1, "email": "alice@example.com", "balance_cents": 5000 }
```

### Deposit funds

```bash
curl -i -X POST http://localhost:3000/api/v1/deposit \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer PASTE_TOKEN_HERE' \
  -d '{"amount_cents":5000}'
```

```json
{
  "id": 1,
  "transaction_type": "deposit",
  "amount_cents": 5000,
  "from_user_id": null,
  "to_user_id": 1,
  "created_at": "2026-08-23T12:00:00.000Z"
}
```
### Withdraw funds

```bash
curl -i -X POST http://localhost:3000/api/v1/withdrawal \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer PASTE_TOKEN_HERE' \
  -d '{"amount_cents":1500}'
```


```json
{
  "id": 2,
  "transaction_type": "withdrawal",
  "amount_cents": 1500,
  "from_user_id": 1,
  "to_user_id": null,
  "created_at": "2026-08-23T12:00:00.000Z"
}
```

### Transfer between users

```bash
curl -i -X POST http://localhost:3000/api/v1/transfer \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer PASTE_TOKEN_HERE' \
  -d '{"to_user_id":2,"amount_cents":2500}'
```

```json
{
  "id": 3,
  "transaction_type": "transfer",
  "amount_cents": 2500,
  "from_user_id": 1,
  "to_user_id": 2,
  "created_at": "2026-08-23T12:00:00.000Z"
}
```

## Tests

```bash
bin/rails db:test:prepare
bundle exec rspec
```
