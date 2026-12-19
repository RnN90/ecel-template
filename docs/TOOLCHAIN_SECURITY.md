# Limites conhecidos da toolchain

Sucesso funcional dos Quality Gates não significa ausência de vulnerabilidades na toolchain nem proveniência completa de runtimes e bibliotecas nativas.

## Findings conhecidos

### Auditoria histórica (29/11/2026 e 01/12/2026)

A auditoria dos binários realizada em 29/11/2026 retornou oito findings no TFLint 0.66.0 e no Trivy 0.76.2: seis MEDIUM e dois UNKNOWN, nenhum HIGH ou CRITICAL.

| Componente | Finding | Observação |
| --- | --- | --- |
| `go.opentelemetry.io/otel/sdk` e `otel/trace` (quatro instâncias, duas por ferramenta) | CVE-2026-128085 | A correção existe na biblioteca, mas não nos binários fixados das ferramentas |
| `golang.org/x/crypto` (OpenPGP) e `net/http` da stdlib Go (quatro instâncias) | GO-2026-5932, GO-2026-6859 / CVE-2026-97054 | A aplicabilidade depende do código e do modo de uso de cada ferramenta |

Em 01/12/2026 o Trivy foi atualizado para a `0.77.0` (`otel` 1.47.0, `x/crypto` 0.59.0 e Go 1.27.4), eliminando os 4 achados daquela versão na base OSV vigente na data.

### Reavaliação de segurança da toolchain (19/12/2026)

A reavaliação offline em 19/12/2026 via `make quality-security` (`trivy rootfs` sobre `opa 1.23.0`, `terraform-docs 0.25.1`, `tflint 0.66.0` e `trivy 0.77.0`) identificou **35 findings (31 HIGH, 0 CRITICAL)** decorrentes principalmente da evolução de advisories na `stdlib` Go `v1.27.4` (`CVE-2026-97044`, `CVE-2026-97047`, `CVE-2026-97048`, `CVE-2026-97049`, `CVE-2026-97050`, `CVE-2026-97053`, corrigidos em Go `1.27.5`) e `golang.org/x/net v0.62.0` (corrigido em `0.64.0`), além de 3 MEDIUM e 1 UNKNOWN em `tflint 0.66.0`.

### Secret Scanning — Gitleaks (`ECEL-FND-013` / `RS-003`)

O binário `gitleaks 8.24.3` permanece suspenso desde 29/11/2026 (`ECEL-FND-013`, gate `secrets` em `DEFERRED` até `2026-12-28`, sem execução do binário). Auditoria isolada da release mais recente `gitleaks v8.30.1` (publicada em 21/03/2026) realizada em 19/12/2026 sem execução do binário identificou **79 vulnerabilidades (1 CRITICAL `CVE-2025-68121`, 43 HIGH, 31 MEDIUM, 3 LOW, 1 UNKNOWN)** em `stdlib v1.24.11`, `golang.org/x/crypto v0.35.0`, `golang.org/x/text v0.22.0` e `klauspost/compress v1.17.11`, tornando a `v8.30.1` inelegível pelos critérios de segurança do ECEL.

## Controles compensatórios

- Ambiente de execução sanitizado, com SDK e exporters de telemetria desativados (`OTEL_SDK_DISABLED=true`, exporters `none`, `TRIVY_DISABLE_TELEMETRY=true`).
- TFLint restrito ao plugin embutido, com configuração verificada por hash.
- Somente entradas sintéticas avaliadas, sem credenciais cloud.
- Timeouts por ferramenta.
- Para `secrets` (`DEFERRED` até `2026-12-28`): GitHub Secret Scanning, Push Protection, revisão humana do diff e proibição de supressão inline (`ECEL-FND-013`).

Esses controles reduzem a exposição, mas não eliminam os findings nem comprovam isolamento completo.

## Regras de uso

- A auditoria bruta e seu exit code são preservados. Os findings nunca são suprimidos.
- Falta de rede, banco de advisories expirado, scanner indisponível ou cobertura vazia bloqueiam a validação.
- A aceitação de risco para uso local não se estende ao CI remoto, a Pull Requests não confiáveis ou a produção.
- Reavalie antes de mudar versão, modo de execução, entradas, plugins, exporters ou credenciais.
