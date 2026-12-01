SHELL := /bin/bash
.PHONY: infra deploy monitoring gitops smoke test destroy
infra:
	terraform -chdir=cloud-infrastructure init
	terraform -chdir=cloud-infrastructure apply
deploy:
	bash scripts/deploy.sh
monitoring:
	bash scripts/monitoring.sh
gitops:
	bash scripts/gitops.sh
smoke:
	bash scripts/smoke.sh
test:
	python3 -m unittest discover -s app -v
	bash scripts/test-linux.sh
destroy:
	terraform -chdir=cloud-infrastructure destroy
