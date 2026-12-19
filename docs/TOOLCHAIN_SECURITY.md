# Limites conhecidos da toolchain

Sucesso funcional dos Quality Gates não significa ausência de vulnerabilidades na toolchain nem proveniência completa de runtimes e bibliotecas nativas.

## Findings conhecidos

### Auditoria histórica (29/11/2026 e 01/12/2026)

A auditoria dos binários realizada em 29/11/2026 retornou oito findings no TFLint 0.66.0 e no Trivy 0.76.2: seis MEDIUM e dois UNKNOWN, nenhum HIGH ou CRITICAL. Em 01/12/2026 o Trivy foi atualizado para a `0.77.0`, eliminando os 4 achados daquela versão na base OSV vigente na data.

### Reavaliação de segurança da toolchain (19/12/2026)

A reavaliação offline em 19/12/2026 via `make quality-security` (`trivy rootfs` sobre `opa 1.23.0`, `terraform-docs 0.25.1`, `tflint 0.66.0` e `trivy 0.77.0`) identificou **35 findings (31 HIGH, 0 CRITICAL)** correspondentes a **9 CVEs/advisories distintos**:

| Ferramenta e versão | CVEs / Advisories cobertos | Componente & severidade | Aplicabilidade e risco residual |
| --- | --- | --- | --- |
| `opa 1.23.0`, `terraform-docs 0.25.1`, `trivy 0.77.0`, `tflint 0.66.0` | `CVE-2026-97044`, `CVE-2026-97047`, `CVE-2026-97048`, `CVE-2026-97049`, `CVE-2026-97050`, `CVE-2026-97053` | `stdlib` (`v1.26.10`/`v1.27.4` → `1.26.12`/`1.27.5`), `golang.org/x/net v0.62.0` (`→ 0.64.0`) — `HIGH` | Baixa/Mitigada: execução CLI offline/local, sem servidor HTTP exposto, sem credenciais cloud e sem telemetria |
| `tflint 0.66.0` | `CVE-2026-128085`, `CVE-2026-97054`, `GO-2026-5932` | `otel/sdk`, `otel/trace v1.45.0` (`MEDIUM`), `stdlib v1.26.10` (`MEDIUM`), `x/crypto v0.58.0` (`UNKNOWN`) | Mitigada: `OTEL_SDK_DISABLED=true`, exporters `none`, plugin bundled-only (`tflint-builtin.hcl`) |

### Secret Scanning — Gitleaks (`ECEL-FND-013` / `RS-003`)

O binário `gitleaks 8.24.3` permanece suspenso (`ECEL-FND-013`, gate `secrets` em `DEFERRED`, sem execução do binário). Auditoria isolada da release `gitleaks v8.30.1` (`21/03/2026`) em 19/12/2026 identificou **79 vulnerabilidades (1 CRITICAL `CVE-2025-68121`, 43 HIGH, 31 MEDIUM, 3 LOW, 1 UNKNOWN)**, tornando-a inelegível. O `detect-secrets` fica registrado como candidato complementar futuro (sem substituir integralmente o Gitleaks sem homologação) e eventual uso futuro do TruffleHog exige avaliação de licença (`AGPL-3.0`) e auditabilidade do binário.

## Aceitação temporária formalizada (validade até 19/03/2027 UTC)

- **Responsável:** Owner ECEL (`RnN90`), aprovada em `2026-12-19` com validade máxima até **`2027-03-19` (UTC)** e revisões intermediárias em **`2027-01-19`** e **`2027-02-19`** (sem renovação automática).
- **Escopo restrito:** cobre exclusivamente os binários e versões acima (`opa 1.23.0`, `terraform-docs 0.25.1`, `tflint 0.66.0`, `trivy 0.77.0`) e os 9 CVEs listados, bem como a suspensão do Gitleaks (`ECEL-FND-013`). **Não** abrange novas vulnerabilidades, novos artefatos, novas versões ou alterações no contexto de execução.
- **Critérios de revisão antecipada / revogação:** publicação de versões corrigidas (Go `>= 1.27.5`, `x/net >= 0.64.0`), novos CVEs relevantes, falha nos controles compensatórios ou alteração da superfície de exposição.

## Controles compensatórios (CI e local)

- Ambiente de execução sanitizado, com SDK e exporters de telemetria desativados (`OTEL_SDK_DISABLED=true`, exporters `none`, `TRIVY_DISABLE_TELEMETRY=true`, `CHECKPOINT_DISABLE=1`).
- TFLint restrito ao plugin embutido (`tflint-builtin.hcl`), com configuração verificada por hash.
- Somente entradas sintéticas versionadas avaliadas, sem credenciais cloud (`AWS_*`/`AZURE_*`/`ARM_*` bloqueadas) e com timeouts por ferramenta.
- **Validação por ambiente:** no GitHub Actions (`ubuntu-26.04` efêmero, `contents: read`, sem `id-token` ou secrets) e no host local `linux-lab03` (prefixo isolado `local/quality` verificado por SHA-256 em `receipt.json`, sem credenciais no ambiente do gate).
- Para `secrets` (`DEFERRED` até `2027-03-19` UTC): GitHub Secret Scanning, Push Protection, revisão humana obrigatória e proibição de supressão inline.

## Regras de uso

- A auditoria bruta e seu exit code são preservados. Os findings nunca são suprimidos.
- Falta de rede, banco de advisories expirado, scanner indisponível ou cobertura vazia bloqueiam a validação (fail-closed).
- A aceitação de risco não autoriza executar artefatos classificados como inelegíveis (`gitleaks 8.24.3`/`8.30.1`).
