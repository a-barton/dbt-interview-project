init:
	bash ./script/dbt_init.sh

postgres_up:
	docker compose up

postgres_down:
	docker compose down