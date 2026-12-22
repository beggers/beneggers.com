# Prod stuff

.PHONY: full
full: clean test content gen-tf deploy clear-caches

.PHONY: clean
clean:
	rm -rf public/*

.PHONY: test
test:
	pytest

# python -m beneggerscom.ssg.main
.PHONY: content
content: clean
	mkdir -p public
	cp index.html public/index.html
	cp static/* public/

.PHONY: gen-tf
gen-tf:
	python3 -m beneggerscom.gen_tf.main

.PHONY: deploy
deploy: gen-tf
	terraform -chdir=terraform init && terraform -chdir=terraform apply

.PHONY: clear-caches
clear-caches:
	./scripts/invalidate_caches.sh

.PHONY: continuous-test
continuous-test:
	find . | grep -v public | grep -v -e "^\./\." | entr -d pytest

.PHONY: dev-clean
dev-clean:
	rm -rf public_dev/*

# python -m beneggerscom.ssg.main --dev
.PHONY: dev-content
dev-content: dev-clean
	mkdir -p public_dev
	cp index.html public_dev/index.html
	cp static/* public_dev/

.PHONY: server
server:
	python3 -m beneggerscom.dev_server.main

# Reloads everything on any file changes, including content.
.PHONY: dev
dev: dev-content
	find . | grep -v public | grep -v -e "^\./\." | entr -drz make server

# Scripts and local stuff

.PHONY: output
output:
	terraform -chdir=terraform output