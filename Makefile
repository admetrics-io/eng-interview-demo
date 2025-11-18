SHELL := /bin/sh
VERSION ?= latest
DOCKER_TAG ?= $(VERSION)
DOCKER_REGISTRY ?= x.nexttuesday.de:4567/a
DOCKER_IMAGE ?= $(shell basename $(CURDIR))
DOCKER_IMAGE_DAG ?= $(shell basename $(CURDIR))/dags
AIRFLOW_IMAGE_NAME ?= $(DOCKER_REGISTRY)/$(DOCKER_IMAGE):$(DOCKER_TAG)
.PHONY: all help build tests

-include .env
VARS:=$(shell sed -ne 's/ *\#.*$$//; /./ s/=.*$$// p' .env )
$(foreach v,$(VARS),$(eval $(shell echo export $(v)="$($(v))")))

# Help target
help: ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[0-9a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST) Makefile.nomad.help

build: ## Build Docker images
	docker build -t $(DOCKER_REGISTRY)/$(DOCKER_IMAGE):$(DOCKER_TAG) .

init: ## init db and users
	AIRFLOW_IMAGE_NAME=$(AIRFLOW_IMAGE_NAME) docker compose up airflow-init

run: ## run airflow locally through compose
	mkdir -p dags
	AIRFLOW_IMAGE_NAME=$(AIRFLOW_IMAGE_NAME) docker compose up -d

stop: ## stop airflow locally through compose
	AIRFLOW_IMAGE_NAME=$(AIRFLOW_IMAGE_NAME) docker compose down

info: ## run the info command
	AIRFLOW_IMAGE_NAME=$(AIRFLOW_IMAGE_NAME) docker compose run airflow-worker airflow info

