# Internship API schema task

Тестовое задание: реализация Rails API по OpenAPI-схеме для работы со школами, классами и студентами.

## Стек

- Ruby on Rails
- PostgreSQL
- Docker (для базы данных)

## Запуск

1. Поднять PostgreSQL в Docker:

```bash
docker run --name internship-postgres \
  -e POSTGRES_USER=admin \
  -e POSTGRES_PASSWORD=password \
  -e POSTGRES_DB=internship_api_schema_task_development \
  -p 5433:5432 \
  -d postgres:16
```

2. Настроить `config/database.yml` (development):

```yaml
development:
  adapter: postgresql
  encoding: unicode
  database: internship_api_schema_task_development
  username: admin
  password: password
  host: localhost
  port: 5433
```

3. Применить миграции:

```bash
bin/rails db:migrate
```

4. Запустить сервер:

```bash
bin/rails s
```

По умолчанию API доступен на `http://127.0.0.1:3000`.

## Эндпоинты

### GET /schools/{school_id}/classes

Список классов школы.

**Пример запроса:**

```bash
curl http://127.0.0.1:3000/schools/1/classes
```

**Пример ответа 200:**

```json
{
  "data": [
    {
      "id": 1,
      "number": 5,
      "letter": "А",
      "students_count": 1
    }
  ]
}
```

**Пример ответа 404 (школа не найдена):**

```json
{
  "errors": [
    { "code": "not_found", "message": "School not found" }
  ]
}
```

---

### GET /schools/{school_id}/classes/{class_id}/students

Список студентов конкретного класса школы.

**Пример запроса:**

```bash
curl http://127.0.0.1:3000/schools/1/classes/1/students
```

**Пример ответа 200:**

```json
{
  "data": [
    {
      "id": 2,
      "first_name": "Иван",
      "last_name": "Иванов",
      "surname": "Иванович",
      "class_id": 1,
      "school_id": 1
    }
  ]
}
```

**Пример ответа 404 (школа не найдена):**

```json
{
  "errors": [
    { "code": "not_found", "message": "School not found" }
  ]
}
```

**Пример ответа 404 (класс не найден внутри школы):**

```json
{
  "errors": [
    { "code": "not_found", "message": "Class not found" }
  ]
}
```

---

### POST /students

Создание студента. В ответе возвращается объект студента и заголовок `X-Auth-Token`, который используется для последующего удаления.

**Пример запроса:**

```bash
curl -i -X POST http://127.0.0.1:3000/students \
  -H "Content-Type: application/json" \
  -d '{
    "student": {
      "first_name": "Иван",
      "last_name": "Иванов",
      "surname": "Иванович",
      "school_id": 1,
      "school_class_id": 1
    }
  }'
```

**Пример успешного ответа 201:**

Заголовки:

```text
HTTP/1.1 201 Created
X-Auth-Token: <token>
Content-Type: application/json; charset=utf-8
```

Тело:

```json
{
  "id": 2,
  "first_name": "Иван",
  "last_name": "Иванов",
  "surname": "Иванович",
  "class_id": 1,
  "school_id": 1
}
```

---

### DELETE /students/{id}

Удаление студента по ID с использованием токена авторизации.  
Токен передаётся в заголовке `Authorization` в формате `Bearer <token>`.

**Пример запроса:**

```bash
curl -i -X DELETE http://127.0.0.1:3000/students/2 \
  -H "Authorization: Bearer <X-Auth-Token>"
```

**Пример успешного ответа 204:**

```text
HTTP/1.1 204 No Content
```

**Пример ошибки (некорректный id студента):**

```json
{
  "errors": [
    { "code": "bad_request", "message": "Bad student id" }
  ]
}
```

**Пример ошибки (нет токена или токен не совпадает):**

```json
{
  "errors": [
    { "code": "unauthorized", "message": "Unauthorized" }
  ]
}
```