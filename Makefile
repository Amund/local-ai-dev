# NOTE: les arguments précédés par des moins (-y, --version) seront capturés par make et ne seront pas disponibles pour les commandes
#
# On peut les forcer en ajoutant un argument "--" :
# Tout ce qui suit cet argument spécial n'est pas capturé par make, et sera donc correctement envoyé vers les commandes
#
# La notation générique permet de complètement contourner ce problème : make [action] -- [arguments]
# exemples :
#   make drush -- cim -y
#   make npm -- install malib --save-dev


## GESTION DES CONTAINERS
.PHONY: up down restart update shell logs

up: # Start up containers
	@docker compose up -d --remove-orphans
down: # Stop containers
	@docker compose down -v
restart: # Stop containers
	@docker compose down -v && docker compose up -d --remove-orphans
update: # Update containers with last image
	@docker compose down -v --rmi all && docker compose up -d --remove-orphans
shell:
	@docker compose exec app /bin/bash
logs:
	@docker compose logs -f


## MODÈLES
# Fichiers utilisés par les presets de config.ini (model, shard, mmproj), téléchargés dans ./models
# Un fichier déjà présent est ignoré ; un téléchargement interrompu reprend depuis son .part
MODELS_DIR := ./models/Qwen4-35B-A3B-GSQ-RCO
MODELS_URL := https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF/resolve/main
MODELS_FILES := \
	Qwen4-35B-A3B-GSQ-RCO-Q3_K_XL-00001-of-00002.gguf \
	ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf \
	mmproj-Qwen4-35B-A3B-BF16.gguf
.PHONY: models

models: # Download model files (~41 GB)
	@mkdir -p $(MODELS_DIR)
	@for f in $(MODELS_FILES); do \
		out="$(MODELS_DIR)/$$(basename $$f)"; \
		if [ -f "$$out" ]; then echo "ok   $$out"; continue; fi; \
		echo "get  $$out"; \
		curl -fL -C - --progress-bar -o "$$out.part" "$(MODELS_URL)/$$f" && mv "$$out.part" "$$out" || exit 1; \
	done


## OUTILS COURANTS
.PHONY: sync-opencode sync-continue remove-index easy-dataset

sync-opencode:
	@cp -f ./opencode/opencode.jsonc ~/.config/opencode && echo opencode config synced
sync-continue:
	@rsync -cavz ./assistants/ ~/.continue/assistants --delete && echo Continue config synced
remove-index:
	@rm -rf ~/.continue/index && echo Continue indexes removed
easy-dataset:
	@docker run -d -p 1717:1717 --name easy-dataset -v ./dataset/local-db:/app/local-db ghcr.io/conardli/easy-dataset
# 	@docker run -d -p 1717:1717 -v ./dataset/local-db:/app/local-db -v ./dataset/prisma:/app/prisma --name easy-dataset --user 1000:1000 ghcr.io/conardli/easy-dataset

%:
	@:
