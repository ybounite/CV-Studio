.PHONY: all build up down pdf watch logs clean fonts version

all: up

build:
	docker compose build

up:
	docker compose up -d --build

down:
	docker compose down

pdf:
	docker compose run --rm typst compile \
		--font-path assets/fonts \
		main.typ output/My_Resume.pdf

watch:
	docker compose up --build

logs:
	docker compose logs -f typst

fonts:
	docker compose run --rm typst fonts \
		--font-path assets/fonts

version:
	docker compose run --rm typst --version

clean:
	docker compose down
	rm -f output/*.pdf