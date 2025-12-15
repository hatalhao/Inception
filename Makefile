FILE := srcs/docker-compose.yml

.PHONY: all build up down clean fclean re logs

all: build up

build:
	docker compose -f $(FILE) build

up:
	docker compose -f $(FILE) up -d --remove-orphans

logs:
	docker compose -f $(FILE) logs -f

down:
	docker compose -f $(FILE) down

clean: down
	docker compose -f $(FILE) down --volumes --remove-orphans
	docker system prune -f

fclean: clean
	docker compose -f $(FILE) down --volumes --remove-orphans --rmi all
	docker system prune -af --volumes

re: fclean all

nuclear: fclean data all

data:
	sudo rm -rf ~/data/mariadb/*
	sudo rm -rf ~/data/wordpress/*

ps:
	docker compose -f $(FILE) ps
