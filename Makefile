
.PHONY: help up down build restart logs backend-logs frontend-logs mysql-logs \
        shell-backend shell-frontend shell-mysql ps rebuild clean \
        dev-up dev-down dev-build dev-logs dev-ps \
        prod-build prod-up prod-deploy prod-down prod-logs prod-ps \
        sync-from-e sync-to-e sync-to-e-safe

DEV_COMPOSE = docker compose -f docker-compose.yml -f docker-compose.dev.yml
PROD_COMPOSE = docker compose -f docker-compose.yml -f docker-compose.prod.yml

help:
	@echo "Development commands:"
	@echo "  make dev-up       Start development"
	@echo "  make dev-down     Stop development"
	@echo "  make dev-build    Build development images"
	@echo "  make dev-logs     View development logs"
	@echo "  make dev-ps       Show development containers"
	@echo ""
	@echo "Production commands:"
	@echo "  make prod-build   Build production images"
	@echo "  make prod-up      Start production"
	@echo "  make prod-deploy  Pull main and deploy"
	@echo "  make prod-down    Stop production"
	@echo "  make prod-logs    View production logs"
	@echo "  make prod-ps      Show production containers"

# DEVELOPMENT
dev-up:
	$(DEV_COMPOSE) up -d --build

dev-down:
	$(DEV_COMPOSE) down

dev-build:
	$(DEV_COMPOSE) build

dev-logs:
	$(DEV_COMPOSE) logs -f

dev-ps:
	$(DEV_COMPOSE) ps

# PRODUCTION
prod-build:
	$(PROD_COMPOSE) build

prod-up:
	$(PROD_COMPOSE) up -d --build

prod-deploy:
	git fetch origin main
	git reset --hard origin/main
	$(PROD_COMPOSE) up -d --build --remove-orphans

prod-down:
	$(PROD_COMPOSE) down

prod-logs:
	$(PROD_COMPOSE) logs -f

prod-ps:
	$(PROD_COMPOSE) ps

# CONTAINER LOGS
backend-logs:
	docker compose logs -f backend

frontend-logs:
	docker compose logs -f frontend

mysql-logs:
	docker compose logs -f mysql

# CONTAINER SHELLS
shell-backend:
	docker compose exec backend sh

shell-frontend:
	docker compose exec frontend sh

shell-mysql:
	docker compose exec mysql mysql -u root -p

# GENERAL
ps:
	docker ps

# WARNING: Rebuilds without cache
rebuild:
	docker compose build --no-cache
	docker compose up -d

# WARNING: Deletes Docker volumes and database data
clean:
	docker compose down -v
	docker system prune -f

# WSL2 FILE SYNCHRONIZATION
sync-from-e:
	rsync -av \
	--delete \
	--exclude=node_modules \
	--exclude=.git \
	--exclude=dist \
	--exclude=build \
	--exclude=mysql_data \
	/mnt/e/Workspace/docker/my-app/ \
	~/workspace/my-app/

sync-to-e:
	rsync -av \
	--delete \
	--exclude=node_modules \
	--exclude=.git \
	--exclude=dist \
	--exclude=build \
	--exclude=mysql_data \
	~/workspace/my-app/ \
	/mnt/e/Workspace/docker/my-app/

sync-to-e-safe:
	rsync -avc --delete \
	--exclude=node_modules \
	--exclude=.git \
	--exclude=dist \
	--exclude=build \
	--exclude=mysql_data \
	~/workspace/my-app/ \
	/mnt/e/Workspace/docker/my-app/
