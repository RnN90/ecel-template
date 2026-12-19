# Changelog

## Unreleased

### Modelo genérico de metadata e policies (`schema_version = 2`, Plan 02.2)

- `validation/quality-project/policy/foundation.rego` e `metadata.json`: evoluídos para `schema_version = 2` com suporte aos perfis `lab`, `enterprise`, `platform` e `module-catalog`, `lab_id` condicional apenas ao perfil `lab`, suporte multirregional (`regions`) e validação *fail-closed* sem fallbacks permissivos.
- `validation/quality-project/policy/foundation_test.rego`: adicionados 12 testes unitários OPA positivos e negativos cobrindo todos os perfis, contrato legado e tentativas de contorno.
- `docs/USAGE.md` e `template-inventory.json`: documentados os perfis, compatibilidade opt-in e hashes atualizados.

### Formalização das decisões de segurança (até 19/03/2027 UTC)

- `docs/TOOLCHAIN_SECURITY.md`: formalizada a aceitação temporária de risco até `2027-03-19` (UTC), com revisões intermediárias em `2027-01-19` e `2027-02-19`, restrita aos 9 CVEs analisados em `opa 1.23.0`, `terraform-docs 0.25.1`, `tflint 0.66.0` e `trivy 0.77.0` e à suspensão do Gitleaks (`ECEL-FND-013`).
- `template-inventory.json`: atualizados os hashes SHA-256 de `docs/TOOLCHAIN_SECURITY.md` e `CHANGELOG.md`.

### Auditoria de segurança da toolchain (Plan 02.1)

- `docs/TOOLCHAIN_SECURITY.md`: registrada a reavaliação de 19/12/2026 (`35` findings / `31 HIGH` em `stdlib v1.27.4` e `x/net v0.62.0`), documentada a suspensão do Gitleaks (`ECEL-FND-013` / `RS-003`) e a inelegibilidade da candidata `v8.30.1` (`1 CRITICAL`, `43 HIGH`).
- `template-inventory.json`: atualizados os hashes SHA-256 de `docs/TOOLCHAIN_SECURITY.md` e `CHANGELOG.md`.

### Alinhamento Module-First Engineering (documentação)

- `README.md`: atualizado o posicionamento de `ecel-modules` na tabela do ecossistema para catálogo independente de módulos Terraform de padrão enterprise (*Module-First Engineering*), mantendo intactos o Quality Framework, `foundation.rego`, schemas, `metadata.json`, scripts e workflows.
- Finding arquitetural registrado para a Phase 02: avaliar futuramente a generalização de `lab_id` em `validation/quality-project/policy/foundation.rego` para suportar LABs educacionais e projetos enterprise com backward compatibility.

### Escopo do repository-check

- `repository_checks.py` avalia somente arquivos versionáveis (rastreados ou não ignorados) quando há Git; fora do Git, a árvore inteira.
- Registros históricos (`.md`/`.json`) podem ser declarados em `governance/repository.json` (`historical_host_paths.files`) com a contagem preservada de caminhos pessoais; qualquer caminho novo falha. Código e workflows não podem ser declarados.
- Testes em `tests/test_repository_checks.py`, executados por `make repository-check`.

### Homologação inicial do GitHub Actions

- `quality.yml` ativo somente por `workflow_dispatch` no runner `ubuntu-26.04`, sem artifacts, cache, secrets ou OIDC; evidências no job summary.
- Guard do aceite remoto temporário (`scripts/rb002_guard.py`): fora do escopo, prazo ou primeira execução aprovados, TFLint, Trivy e a auditoria de binários bloqueiam.

### Revisão final de engenharia

- Makefile público reduzido aos comandos de consumo (`repository-check`, `bootstrap-quality`, `quality`, `quality-security`), com valores padrão em `local/`; removidos alvos que dependiam da instalação privada.
- Removidos do scaffolding: placeholders de `src/`, `terraform/` e `docs/{architecture,challenges,assessment,finops}`, `metadata.json` e `policy/` duplicados da fixture, `pyproject.toml`/`uv.lock` sem projeto, `AGENTS.md`, `CODEOWNERS.example` e referências curtas a documentos de outros repositórios. A evolução da estrutura está em `docs/USAGE.md`.
- `validate_foundation.py`, `active_quality.py` e `repository_profile.py` deixam de ser distribuídos; `quality_gates.py` só carrega a instalação residente quando nenhum prefixo portável é informado.
- QUALITY_GATES.md incorporado a `docs/FRAMEWORK.md`; README reestruturado.

### Histórico anterior

- Bootstrap inicial e política de documentação preservados no histórico.
- Localização integral da prosa e preservação da terminologia técnica.
- Consolidação de Golden Path, scaffolding e framework reutilizável, com referências às fontes oficiais.
- Framework, pins, locks, licenças e fixtures técnicas preservados. Sem release, Deployment ou ativação de Workflow.
