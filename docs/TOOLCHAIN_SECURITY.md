# Limites conhecidos da toolchain

Sucesso funcional dos Quality Gates não significa ausência de vulnerabilidades na toolchain nem proveniência completa de runtimes e bibliotecas nativas.

## Findings conhecidos

A auditoria dos binários realizada em 29/11/2026 retornou oito findings no TFLint 0.66.0 e no Trivy 0.76.2: seis MEDIUM e dois UNKNOWN, nenhum HIGH ou CRITICAL.

| Componente | Finding | Observação |
| --- | --- | --- |
| `go.opentelemetry.io/otel/sdk` e `otel/trace` (quatro instâncias, duas por ferramenta) | CVE-2026-128085 | A correção existe na biblioteca, mas não nos binários fixados das ferramentas |
| `golang.org/x/crypto` (OpenPGP) e `net/http` da stdlib Go (quatro instâncias) | GO-2026-5932, GO-2026-6859 / CVE-2026-97054 | A aplicabilidade depende do código e do modo de uso de cada ferramenta |

Na mesma data, não havia release oficial do TFLint ou do Trivy que corrigisse esses findings. Em 01/12/2026 o Trivy foi atualizado para a 0.77.0 (Sigstore e SHA-256 oficiais verificados): o binário embute `otel` 1.47.0, `x/crypto` 0.59.0 e Go 1.27.4, e a consulta OSV dos seus 378 módulos e da stdlib não retornou advisories conhecidos. As quatro instâncias restantes pertencem ao TFLint 0.66.0, ainda sem release corrigida. O OPA 1.23.0 não apresentou findings próprios no escopo auditado. O snapshot não cobre vulnerabilidades futuras nem todos os componentes nativos.

## Controles compensatórios

- Ambiente de execução sanitizado, com SDK e exporters de telemetria desativados (`OTEL_SDK_DISABLED=true`, exporters `none`, `TRIVY_DISABLE_TELEMETRY=true`).
- TFLint restrito ao plugin embutido, com configuração verificada por hash.
- Somente entradas sintéticas avaliadas, sem credenciais cloud.
- Timeouts por ferramenta.

Esses controles reduzem a exposição, mas não eliminam os findings nem comprovam isolamento completo.

## Regras de uso

- A auditoria bruta e seu exit code são preservados. Os findings nunca são suprimidos.
- Falta de rede, banco de advisories expirado, scanner indisponível ou cobertura vazia bloqueiam a validação.
- A aceitação de risco para uso local não se estende ao CI remoto, a Pull Requests não confiáveis ou a produção.
- Reavalie antes de mudar versão, modo de execução, entradas, plugins, exporters ou credenciais.
