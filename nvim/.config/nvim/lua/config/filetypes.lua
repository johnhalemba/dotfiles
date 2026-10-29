-- Extra filetype detection (Terraform, Helm, compose, .envrc)

vim.filetype.add({
	extension = {
		tf = "terraform",
		tfvars = "terraform-vars",
		tfbackend = "hcl",
		hcl = "hcl",
	},
	filename = {
		[".terraformrc"] = "hcl",
		["terraform.rc"] = "hcl",
		[".envrc"] = "sh",
	},
	pattern = {
		-- Helm chart templates (Go templates in YAML) -> helm_ls instead of yamlls
		[".*/templates/.*%.ya?ml"] = "helm",
		[".*/templates/.*%.tpl"] = "helm",
		[".*/templates/NOTES%.txt"] = "helm",
		["helmfile.*%.ya?ml"] = "helm",
		["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
		["compose.*%.ya?ml"] = "yaml.docker-compose",
	},
})
