# Quality Framework

O Quality Framework executa os Quality Gates do ECEL com uma toolchain fixada e verificada, sem depender de ferramentas instaladas no host.

## Como funciona

```mermaid
flowchart LR
    M["governance/<br/>manifesto e lockfiles"] --> B["make bootstrap-quality<br/>download e verificação"]
    B --> P["local/quality<br/>prefixo isolado + receipt"]
    P --> Q["make quality<br/>Quality Gates"]
    P --> S["make quality-security<br/>auditoria dos binários"]
```

1. `governance/portable-toolchain.lock.json` fixa versões, URLs oficiais e hashes de cada ferramenta. `governance/quality-requirements.lock` fixa as dependências Python com hashes. `governance/tflint-builtin.hcl` restringe o TFLint ao plugin embutido.
2. `make bootstrap-quality` baixa os artefatos, verifica os hashes antes de executá-los e instala tudo em um prefixo novo. O receipt gerado inventaria todos os arquivos instalados.
3. Antes de cada execução, `make quality` confere o prefixo contra o receipt. Arquivo alterado, ausente ou extra bloqueia os gates.
4. Caches mutáveis ficam fora do prefixo, em `local/cache`. Evidências de execução ficam em `local/evidence`.

Hashes sob a mesma ownership comprovam continuidade, mas não constituem uma trust anchor independente.

## Quality Gates

| Gate | Ferramenta | Verifica |
| --- | --- | --- |
| `terraform-fmt` | Terraform | Formatação |
| `terraform-validate` | Terraform | Validade da configuração |
| `terraform-lint` | TFLint | Boas práticas, somente com o plugin embutido |
| `terraform-security` | Trivy | Misconfigurations HIGH e CRITICAL |
| `policy` | OPA | Regras Rego aplicadas a `metadata.json` |
| `secrets` | Gitleaks | Secrets no diretório validado |
| `python-format` | Ruff | Formatação |
| `python-lint` | Ruff | Lint |
| `python-types` | mypy | Tipagem estrita |
| `python-tests` | pytest | Testes |
| `dependency-lock` | uv | Consistência do `uv.lock` |
| `python-vulnerabilities` | pip-audit | Advisories das dependências travadas |
| `documentation` | terraform-docs | README sincronizado com o código Terraform |

Exit code 0 indica que todos passaram, 1 indica falha em algum gate e 3 indica que um pré-requisito bloqueou a execução. N/A nunca é PASS, e a cobertura da fixture não equivale a teste de integração cloud.

No template, os gates exercitam a fixture sintética `validation/quality-project`. Ela valida o framework, não uma aplicação.

## Auditoria de binários

`make quality-security` audita os binários instalados contra um banco de advisories e é separada dos gates funcionais. Seu exit code permanece não zero enquanto houver findings; os findings conhecidos estão em [TOOLCHAIN_SECURITY.md](TOOLCHAIN_SECURITY.md).

## CI

`.github/workflows/ci.yml` executa `make repository-check` em runner GitHub-hosted com `contents: read` e checkout fixado por SHA. Os Quality Gates completos continuam disponíveis via `make quality` com a toolchain verificada. O workflow manual da homologação RB-002 permanece no histórico Git. O guard de scanners remotos mantém o comportamento fail-closed.

## Atualizar o framework

Pins e lockfiles mudam somente em Pull Request dedicado, com revisão das versões oficiais e dos findings. Ao alterar o framework, atualize `template-inventory.json` e o CHANGELOG. Repositórios que usam o framework atualizam sua cópia a partir de uma revisão específica deste template.
