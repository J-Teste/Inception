DOCKER_COMPOSE = docker compose -f srcs/docker-compose.yml
PROJECT_NAME = inception

GREEN = \033[0;32m
RED = \033[0;31m
YELLOW = \033[1;33m
RESET = \033[0m

up:
	@echo "$(GREEN)🚀 Lancement du projet $(PROJECT_NAME)...$(RESET)"
	@$(DOCKER_COMPOSE) up -d --build

down:
	@echo "$(RED)🛑 Arrêt et suppression des conteneurs...$(RESET)"
	@$(DOCKER_COMPOSE) down

restart: down up

logs:
	@$(DOCKER_COMPOSE) logs -f

ps:
	@$(DOCKER_COMPOSE) ps

clean: down
	@echo "$(YELLOW)🧹 Suppression des volumes...$(RESET)"
	@$(DOCKER_COMPOSE) down -v

re: clean up

prune:
	@echo "$(RED)🔥 Suppression totale des images, conteneurs et volumes inutilisés...$(RESET)"
	@docker system prune -af --volumes

.PHONY: up down restart logs ps clean re prune
