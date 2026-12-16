ENV ?= dev
ENV_DIR := env-$(ENV)
NAMESPACE ?= roboshop
CHART_DB := charts/roboshop-db
CHART_APP := charts/roboshop
DB_RELEASE := roboshop-$(ENV)-db

APP_NAMES := redis rabbitmq user catalogue cart shipping payment ratings notification orders frontend
UNINSTALL_NAMES := frontend orders notification ratings payment shipping cart catalogue user rabbitmq redis

# Literal '#'. Keep this out of the AWK program text.
# A recipe that contains \# is passed to AWK as an invalid escape and warns:
# escape sequence '\#' treated as plain '#'
HASH := \#

ifeq ($(OS),Windows_NT)
SHELL := C:/PROGRA~1/Git/bin/bash.exe
.SHELLFLAGS := --noprofile --norc -c
endif

.PHONY: help app install-db install-app install template lint uninstall

help: ## Show targets
	@awk -v hash="$(HASH)" 'BEGIN {FS = ":.*" hash hash; print "Targets:"} /^[a-zA-Z0-9_.%-]+:/ { if ($$2 != "") printf "  %-16s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

app: ## Install or upgrade one app. Example: make app appname=cart ENV=dev
	@if [ -z "$(appname)" ]; then \
		echo "appname is required. Example: make app appname=cart ENV=dev"; \
		exit 1; \
	fi
	@case " $(APP_NAMES) " in \
		*" $(appname) "*) ;; \
		*) echo "Unknown appname '$(appname)'. Expected one of: $(APP_NAMES)"; exit 1 ;; \
	esac
	@test -f "$(ENV_DIR)/$(appname).yaml" || { echo "Missing $(ENV_DIR)/$(appname).yaml"; exit 1; }
	helm upgrade --install "roboshop-$(ENV)-$(appname)" "$(CHART_APP)" \
		--namespace "$(NAMESPACE)" \
		--create-namespace \
		-f "$(ENV_DIR)/$(appname).yaml"

install-db: ## Install or upgrade MongoDB and MySQL. Example: make install-db ENV=dev
	helm upgrade --install "$(DB_RELEASE)" "$(CHART_DB)" \
		--namespace "$(NAMESPACE)" \
		--create-namespace \
		-f "$(ENV_DIR)/common.yaml" \
		-f "$(ENV_DIR)/mongodb.yaml" \
		-f "$(ENV_DIR)/mysql.yaml"

install-app: ## Install or upgrade every application release. Example: make install-app ENV=dev
	@for app in $(APP_NAMES); do \
		$(MAKE) app appname=$$app ENV=$(ENV) NAMESPACE=$(NAMESPACE) || exit $$?; \
	done

install: install-db install-app ## Install the database, then every application. Example: make install ENV=dev

template: ## Render the database and every application. Example: make template ENV=dev
	helm template "$(DB_RELEASE)" "$(CHART_DB)" --namespace "$(NAMESPACE)" \
		-f "$(ENV_DIR)/common.yaml" \
		-f "$(ENV_DIR)/mongodb.yaml" \
		-f "$(ENV_DIR)/mysql.yaml"
	@for app in $(APP_NAMES); do \
		echo "--- $$app ---"; \
		helm template "roboshop-$(ENV)-$$app" "$(CHART_APP)" --namespace "$(NAMESPACE)" \
			-f "$(ENV_DIR)/$$app.yaml" || exit $$?; \
	done

template-%: ## Render one component. Example: make template-cart ENV=dev
	helm template "roboshop-$(ENV)-$*" "$(CHART_APP)" --namespace "$(NAMESPACE)" \
		-f "$(ENV_DIR)/$*.yaml"

lint: ## Lint the database and application charts. Example: make lint ENV=dev
	helm lint "$(CHART_DB)" \
		-f "$(ENV_DIR)/common.yaml" \
		-f "$(ENV_DIR)/mongodb.yaml" \
		-f "$(ENV_DIR)/mysql.yaml"
	@for app in $(APP_NAMES); do \
		helm lint "$(CHART_APP)" -f "$(ENV_DIR)/$$app.yaml" || exit $$?; \
	done

uninstall: ## Uninstall application releases, then the database. Example: make uninstall ENV=dev
	@for app in $(UNINSTALL_NAMES); do \
		helm uninstall "roboshop-$(ENV)-$$app" --namespace "$(NAMESPACE)" || exit $$?; \
	done
	helm uninstall "$(DB_RELEASE)" --namespace "$(NAMESPACE)"
