# Executables (local)
DOCKER_COMP = docker compose

# Compose stacks
DEV_COMP  = $(DOCKER_COMP) -f compose.yaml -f compose.dev.yaml
UAT_COMP  = $(DOCKER_COMP) -f compose.yaml -f compose.uat.yaml
PROD_COMP = $(DOCKER_COMP) -f compose.yaml -f compose.prod.yaml

# Dev containers & executables
APP_CONT = $(DEV_COMP) exec app
COMPOSER = $(APP_CONT) composer
DRUSH    = $(APP_CONT) vendor/bin/dr

.DEFAULT_GOAL = help
.PHONY        : help dev-config dev-build dev-up dev-down dev-logs dev-sh dev-composer dev-dr dev-cr uat-config uat-build uat-up uat-down uat-logs uat-sh prod-config prod-build prod-up prod-down prod-logs prod-sh

## —— 💧 🐳 The Drupal-FrankenPHP Makefile 🐳 💧 ————————————————————————————
help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9\./_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s\033[0m %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'

## —— Dev 🐳 —————————————————————————————————————————————————————————————————
dev-config: ## Validates the development compose stack
	@$(DEV_COMP) config --quiet

dev-build: ## Builds the development FrankenPHP image (with Xdebug & Composer)
	@$(DEV_COMP) build

dev-up: ## Starts the development stack (FrankenPHP, MariaDB, Mailpit)
	@$(DEV_COMP) up --detach

dev-down: ## Stops the development stack
	@$(DEV_COMP) down --remove-orphans

dev-logs: ## Follows logs from the development FrankenPHP container
	@$(DEV_COMP) logs -f app

dev-sh: ## Connects to the development FrankenPHP container
	@$(APP_CONT) bash

dev-composer: ## Runs Composer in dev, e.g. make dev-composer c='require drupal/devel'
	@$(eval c ?=)
	@$(COMPOSER) $(c)

dev-dr: ## Runs Drush 15 in dev, e.g. make dev-dr c='sql:cli'
	@$(eval c ?=)
	@$(DRUSH) $(c)

dev-cr: c=cr ## Rebuilds Drupal caches in dev
dev-cr: dev-dr

## —— UAT 🧪 —————————————————————————————————————————————————————————————————
uat-config: ## Validates the UAT compose stack
	@$(UAT_COMP) config --quiet

uat-build: ## Builds the UAT image (prod target, baked codebase)
	@$(UAT_COMP) build

uat-up: uat-config ## Starts the UAT stack on port 8081
	@$(UAT_COMP) up --detach

uat-down: ## Stops the UAT stack
	@$(UAT_COMP) down --remove-orphans

uat-logs: ## Follows logs from the UAT FrankenPHP container
	@$(UAT_COMP) logs -f app

uat-sh: ## Connects to the UAT FrankenPHP container
	@$(UAT_COMP) exec app bash

## —— Prod 🚀 ————————————————————————————————————————————————————————————————
prod-config: ## Validates the production compose stack
	@$(PROD_COMP) config --quiet

prod-build: ## Builds the production image (prod target, baked codebase)
	@$(PROD_COMP) build

prod-up: prod-config ## Starts the production stack (ports 80/443 with Caddy HTTPS)
	@$(PROD_COMP) up --detach

prod-down: ## Stops the production stack
	@$(PROD_COMP) down --remove-orphans

prod-logs: ## Follows logs from the production FrankenPHP container
	@$(PROD_COMP) logs -f app

prod-sh: ## Connects to the production FrankenPHP container
	@$(PROD_COMP) exec app bash
