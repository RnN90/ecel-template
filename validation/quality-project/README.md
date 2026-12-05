# Fixture ECEL de validação dos Quality Gates

A fixture usa terraform_data sintético local, testes unitários Python e política de metadados. Não utiliza provider externo, backend, recurso AWS ou Deployment. O bloco delimitado abaixo é a saída original de terraform-docs, preservada como contrato de geração e validação: seus rótulos, tipos e descrições técnicas permanecem no idioma emitido pela ferramenta. Atualizações desse bloco devem usar a ferramenta verificada, sem edição manual.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | = 1.15.8 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [terraform_data.baseline](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

## Inputs

No inputs.

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_baseline"></a> [baseline](#output\_baseline) | n/a |
<!-- END_TF_DOCS -->
