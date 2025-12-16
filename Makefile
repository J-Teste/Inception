NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml

all: up

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

clean:
	$(COMPOSE) down

fclean:
	$(COMPOSE) down --volumes --remove-orphans
	docker image prune -f

re: fclean all

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs

.PHONY: all up down clean fclean re ps logs
