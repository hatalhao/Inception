.PHONY: all build up down clean fclean re logs

all: build up

build:
	docker compose -f srcs/docker-compose.yml build

up:
	docker compose -f srcs/docker-compose.yml up -d --remove-orphans

down:
	cd srcs && docker compose down

clean: down
	cd srcs && docker compose down --volumes --remove-orphans
	docker system prune -f

fclean: clean
	cd srcs && docker compose down --volumes --remove-orphans --rmi all
	docker system prune -af --volumes

re: fclean all

logs:
	cd srcs && docker compose logs -f

data:
	sudo rm -rf ~/data/mariadb/*
	sudo rm -rf ~/data/wordpress/*

ps:
	cd srcs && docker compose ps