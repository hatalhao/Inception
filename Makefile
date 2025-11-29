.PHONY: all build up down clean fclean re logs

all: build up

build:
	docker compose -f srcs/docker-compose.yml build

up:
	docker compose -f srcs/docker-compose.yml up -d --remove-orphans

#update:

down:
	docker compose -f srcs/docker-compose.yml down

clean: down
	docker compose -f srcs/docker-compose.yml down --volumes --remove-orphans
	docker system prune -f

fclean: clean
	docker compose -f srcs/docker-compose.yml down --volumes --remove-orphans --rmi all
	docker system prune -af --volumes

re: fclean all

logs:
	docker compose -f srcs/docker-compose.yml logs -f

data:
	sudo rm -rf ~/data/mariadb/*
	sudo rm -rf ~/data/wordpress/*

ps:
	docker compose -f srcs/docker-compose.yml ps