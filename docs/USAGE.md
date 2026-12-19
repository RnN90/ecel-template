# Guia de uso do Golden Path

## 1. Personalizar o repositório criado

Depois de usar **Use this template**, substitua a identidade do Golden Path pela do LAB:

| Arquivo | Ação |
| --- | --- |
| `README.md` | Reescreva para o LAB: cenário, objetivos, arquitetura, estado e próximos passos |
| `NOTICE` | Troque o nome do projeto pelo nome do repositório do LAB |
| `CHANGELOG.md` | Reinicie com a criação do LAB |
| `governance/repository.json` | Ajuste `name` e use `role` adequado (`lab`, `enterprise`, `platform` ou `modules`) |
| `.github/CODEOWNERS` | Informe o owner real, sem equipes fictícias |

Execute `make repository-check` ao final.

## 2. O que é obrigatório e o que é opcional

| Componente | Status | Motivo |
| --- | --- | --- |
| LICENSE, NOTICE, README, CONTRIBUTING, SECURITY, CHANGELOG | Obrigatório | Identidade, licença e canais do projeto |
| `.github/` (CODEOWNERS, templates de Issue e Pull Request) | Obrigatório | Fluxo de revisão |
| Quality Framework (`Makefile`, `scripts/`, `governance/`, `.terraform-version`) | Obrigatório quando houver código | Gates reproduzíveis com versões fixadas |
| `validation/quality-project/` | Temporário | Exercita o framework até existir código real; remova quando o LAB tiver Terraform e Python próprios validados pelos gates |
| `.github/workflows/ci.yml` | Recomendado | Valida os padrões do repositório em Pull Requests, pushes na `main` e dispatch manual |
| `.github/dependabot.yml.example` | Opcional | Ative somente quando houver revisão regular das atualizações |

## 3. Evoluir a estrutura por etapa

Crie diretórios quando houver conteúdo real. Não crie placeholders.

| Etapa | Adicione |
| --- | --- |
| Architecture Design | `docs/ARCHITECTURE.md` com cenário, arquitetura conceitual e hipóteses; `docs/decisions/` para ADRs |
| Infrastructure Engineering | `terraform/` com root modules por ambiente, provider lockfile e Remote Backend aprovado |
| Application Engineering | `src/` e `tests/`, `pyproject.toml`, `uv.lock` e `.python-version` quando houver código Python |
| Lab Engineering | Documentação de desafios, assessment, FinOps e cleanup, com evidências verificáveis |

Um LAB sem Python não precisa de `pyproject.toml`; um LAB Kubernetes pode adicionar manifests e charts quando precisar deles. A estrutura de referência dos root modules e as regras de tags, custos e cleanup estão nos [Engineering Standards](https://github.com/RnN90/ecel/blob/main/docs/ENGINEERING_STANDARDS.md).

## 4. Apontar os gates para o código do LAB

Por padrão, `make quality` valida `validation/quality-project`. Quando o LAB tiver código próprio, aponte os gates para ele:

```sh
make quality QUALITY_PROJECT="$PWD/terraform/environments/lab"
```

O diretório informado é avaliado pelos 13 gates e precisa ter a mesma forma da fixture: código Terraform, `README.md` com o bloco do terraform-docs, `metadata.json` (`schema_version = 2`) e `policy/` para o gate de policy, `src/`, `tests/`, `pyproject.toml` e `uv.lock` para os gates Python. Para um projeto somente Terraform, use como referência o perfil de aplicabilidade do [catálogo de módulos](https://github.com/RnN90/ecel-modules), que marca explicitamente como N/A os gates que não se aplicam.

### Perfis de metadata (`schema_version = 2`)

A policy `validation/quality-project/policy/foundation.rego` valida quatro perfis (`project_type`) em modo *fail-closed* (sem fallbacks permissivos):

- `lab`: LABs educacionais; exige base comum (`schema_version = 2`, `program`, `project_type`, `project_id`, `owner`, `data_classification = "synthetic"`), atributos de deployment/FinOps (`environment`, `cost_center`, `budget_usd > 0`, `region` ou `regions`) e `lab_id`.
- `enterprise`: projetos corporativos (ex.: `ECEL — AI Gateway Enterprise Platform`); exige base comum e atributos de deployment/FinOps, sem `lab_id`.
- `platform`: plataformas compartilhadas; exige base comum e atributos de deployment/FinOps, sem `lab_id`.
- `module-catalog`: catálogos independentes de módulos; exige apenas a base comum, sem região cloud, ambiente ou orçamento artificiais e sem `lab_id`.

Consumidores legados (`AWS-001`, `AZURE-001`) preservam suas policies e contratos históricos mediante adoção **opt-in** de snapshots.

## 5. Manter o framework atualizado

O framework do LAB é uma cópia do snapshot do template. Para atualizá-lo, copie os arquivos de uma revisão específica do template, atualize `template-inventory.json` e registre a mudança no CHANGELOG. Não altere pins ou lockfiles manualmente.

## 6. CI e cloud

O template fornece o CI inicial para padrões de repositório. Ao promover um LAB para o lifecycle cloud, use os workflows homologados do [AWS-001](https://github.com/RnN90/ecel-aws-001-serverless-logistics/tree/main/.github/workflows) ou [Azure-001](https://github.com/RnN90/ecel-azure-001-serverless-logistics/tree/main/.github/workflows) como referência.

| Arquivo | Papel |
| --- | --- |
| `ci.yml` | Pull Requests e pushes na `main`, com Quality Gates sem credenciais cloud |
| `quality-gates.yml` | Quality Gates reutilizáveis por CI, Deploy e Cleanup |
| `deploy.yml` | Plan em `lab-plan`, apply após aprovação em `lab-deploy` e Acceptance em `lab-plan` |
| `cleanup.yml` | Dispatch com confirmação do LAB, destroy plan em `lab-plan`, aprovação em `lab-cleanup` e reconciliação em `lab-plan` |
| `platform-acceptance.yml` | Dispatch de leitura para verificar identidade, isolamento e backend antes do provisionamento |

Configure as identidades, o Remote Backend e os environments do LAB antes de publicar os workflows cloud. Os environments operacionais são restritos à `main` e OIDC é concedido no nível do job autenticado. O Dependabot permanece em `.example`.
