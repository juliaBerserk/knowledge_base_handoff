.DEFAULT_GOAL := help

MODE ?= local
PROJECT ?=
SERVICE ?=

COMPOSE := docker compose $(if $(PROJECT),--project-name "$(PROJECT)")
ifeq ($(MODE),tls)
COMPOSE += --env-file .env.production -f docker-compose.yml -f docker-compose.tls.yml
else ifneq ($(MODE),local)
$(error MODE must be local or tls)
endif

.PHONY: help up stop ps logs config db migrate bootstrap nginx-reload

help:
	@echo "make up                         - старт с миграциями"
	@echo "make stop                       - остановка контейнеров"
	@echo "make ps                         - состояние всех контейнеров"
	@echo "make logs SERVICE=backend       - журнал сервиса"
	@echo "make config                     - проверка настроек"
	@echo "make db                         - запуск только PostgreSQL"
	@echo "make migrate                    - применение миграций"
	@echo "make bootstrap                  - приглашение первого администратора"
	@echo "make MODE=tls up                - запуск с HTTPS"
	@echo "make MODE=tls nginx-reload      - проверка и перезагрузка Nginx"

up:
	$(COMPOSE) up --build -d

stop:
	$(COMPOSE) --profile "*" stop

ps:
	$(COMPOSE) --profile "*" ps -a

logs:
	$(COMPOSE) --profile "*" logs --tail 100 -f $(SERVICE)

config:
	$(COMPOSE) config --quiet

db:
	$(COMPOSE) up -d --wait db

migrate:
	$(COMPOSE) run --rm migrate alembic upgrade head

bootstrap:
	$(COMPOSE) run --rm migrate python -m estafeta.auth.bootstrap

nginx-reload:
	$(COMPOSE) exec -T frontend nginx -t
	$(COMPOSE) exec -T frontend nginx -s reload
