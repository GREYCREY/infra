# ONI · Локальное окружение

Для запуска нужны Docker с Compose и четыре соседних каталога с именами `account`, `auth`, `transaction` и `infra`. Compose ищет исходники по относительным путям. Выполняйте команды из `infra`.

## Запуск и проверка

```sh
docker compose up -d --build --wait
docker compose ps
node --test "tests/*.test.mjs"
```

Для тестов используйте Node.js 22 или новее. Сценарий создаёт пользователей и проверяет работу API. Если статус операции не обновился, посмотрите сообщения через `docker compose logs --tail=80 account transaction`.

| Компонент | Адрес на хосте |
| --- | --- |
| Account | http://localhost:9000/api/account/docs |
| Auth | http://localhost:9001/api/auth/docs |
| Transaction | http://localhost:9002/api/transaction/docs |
| Kafka UI | http://localhost:8080 |
| Redis Commander | http://localhost:8081 |

PostgreSQL доступен на порту 5433, Redis на 6379, Kafka на 29092.

## Полный цикл тестирования

Команда `KEEP_UP=1 bash scripts/pipeline.sh` устанавливает зависимости, запускает линтер, тесты и сборку каждого сервиса, затем проверяет систему в Compose. Без `KEEP_UP=1` скрипт при завершении удаляет контейнеры и тома с данными. Для обычной остановки с сохранением томов выполните `docker compose down`.

## Kubernetes

Создайте пространство имён командой `kubectl create namespace oni`, затем выполните `kubectl apply -n oni -f k8s/manifests`. Проверьте ссылки на образы в манифестах. Для проверки локальных правок используйте Compose или опубликуйте свои образы и обновите манифесты.
