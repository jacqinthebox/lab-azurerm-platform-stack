.PHONY: fmt validate lint test scan docs ci plan apply destroy

CONFIG ?= ../lab-config/lab.terraform.tfvars

fmt:
	terraform fmt -check -recursive

validate:
	terraform init -input=false
	terraform validate

lint:
	tflint --init
	tflint --recursive -f compact

test:
	terraform test

scan:
	checkov -d . --framework terraform --quiet --compact

docs:
	terraform-docs markdown table --output-file README.md .

ci: fmt validate lint test scan

plan:
	terraform plan -var-file="$(CONFIG)"

apply:
	terraform apply -var-file="$(CONFIG)"

destroy:
	terraform destroy -var-file="$(CONFIG)"
