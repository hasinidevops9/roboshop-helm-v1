# Roboshop Helm. Each app is its own chart and its own release.
#   make app appname=cart
#   make app appname=cart ENV=qa
#   make install ENV=dev
#
# Every app uses the roboshop chart. appname selects env-<ENV>/<appname>.yaml.

ENV ?= dev
ENV_DIR := env-$(ENV)

NAMESPACE := $(shell awk '\
  $$0 ~ /^namespace:/ { in_ns=1; next } \
  in_ns && $$0 ~ /^[A-Za-z]/ { in_ns=0 } \
  in_ns && $$1 == "name:" { print $$2; exit } \
' $(ENV_DIR)/common.yaml)

APPS := frontend catalogue user cart shipping payment ratings orders notification

DB_VALUES := \
	-f $(ENV_DIR)/common.yaml \
	-f $(ENV_DIR)/mongodb.yaml \
	-f $(ENV_DIR)/mysql.yaml \
	-f $(ENV_DIR)/redis.yaml \
	-f $(ENV_DIR)/rabbitmq.yaml

.DEFAULT_GOAL := help
.PHONY: help app lint template install install-db install-app uninstall uninstall-db

help:
	@echo "ENV=$(ENV)  namespace=$(NAMESPACE)"
	@echo ""
	@echo "  make app appname=cart  install ./roboshop with $(ENV_DIR)/cart.yaml"
	@echo "  make install-db        mongodb, mysql, redis, rabbitmq"
	@echo "  make install           install-db, then every app"
	@echo "  make template          render db and every app"
	@echo "  make lint              lint db and every app"
	@echo "  make uninstall         remove every app release, then db"
	@echo ""
	@echo "Another environment: make app appname=cart ENV=qa"

app:
	@if [ -z "$(appname)" ]; then echo "usage: make app appname=cart"; exit 1; fi
	@if [ ! -f "$(ENV_DIR)/$(appname).yaml" ]; then echo "missing values file: $(ENV_DIR)/$(appname).yaml"; exit 1; fi
	helm upgrade --install $(appname) ./roboshop \
		--namespace $(NAMESPACE) \
		--create-namespace \
		-f $(ENV_DIR)/common.yaml \
		-f $(ENV_DIR)/$(appname).yaml

lint:
	helm lint db $(DB_VALUES)
	helm lint roboshop
	@for app in $(APPS); do \
	  helm lint roboshop -f $(ENV_DIR)/common.yaml -f $(ENV_DIR)/$$app.yaml; \
	done

template:
	@helm template db ./db --namespace $(NAMESPACE) $(DB_VALUES)
	@for app in $(APPS); do \
	  helm template $$app ./roboshop --namespace $(NAMESPACE) -f $(ENV_DIR)/common.yaml -f $(ENV_DIR)/$$app.yaml; \
	done

install-db:
	helm upgrade --install db ./db \
		--namespace $(NAMESPACE) \
		--create-namespace \
		$(DB_VALUES)
	kubectl label namespace $(NAMESPACE) app.kubernetes.io/part-of=roboshop --overwrite >/dev/null \
		|| echo "db release installed; namespace label was not applied"

install-app:
	@for app in $(APPS); do \
	  helm upgrade --install $$app ./roboshop \
	    --namespace $(NAMESPACE) \
	    --create-namespace \
	    -f $(ENV_DIR)/common.yaml \
	    -f $(ENV_DIR)/$$app.yaml; \
	done

install: install-db install-app

uninstall:
	@for app in $(APPS); do \
	  helm uninstall $$app --namespace $(NAMESPACE); \
	done
	helm uninstall db --namespace $(NAMESPACE)
