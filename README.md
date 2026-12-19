# ECEL Golden Path

Template para criar novos LABs do Enterprise Cloud Engineering Labs com uma base comum enxuta, versões fixadas e um Quality Framework verificável.

![Licença: Apache 2.0](https://img.shields.io/badge/licen%C3%A7a-Apache%202.0-blue) ![Baseline: 1.0.0 candidate](https://img.shields.io/badge/baseline-1.0.0%20candidate-orange)

## Visão geral

Criar um LAB do zero exige repetir decisões que não fazem parte do aprendizado: como fixar versões de ferramentas, como validar Terraform e Python, como evitar secrets no repositório e como preparar um CI seguro. O Golden Path resolve isso uma única vez. Um novo LAB começa com:

- arquivos de colaboração e licença;
- um **Quality Framework** que instala uma toolchain fixada e verificada por hash em um prefixo isolado e executa Quality Gates para Terraform, Python, Policy as Code e secrets;
- um workflow de CI de disparo somente manual;
- orientação para evoluir a estrutura conforme o LAB amadurece.

O template não impõe uma estrutura única. Um LAB serverless, um LAB Kubernetes e um LAB de redes compartilham a base, mas criam seus próprios diretórios quando precisam deles.

## Ecossistema ECEL

| Repositório | Responsabilidade |
| --- | --- |
| [ecel](https://github.com/RnN90/ecel) | Governança, padrões de engenharia, roadmap e catálogo |
| **ecel-template** (este repositório) | Golden Path para criar LABs e Quality Framework |
| [ecel-modules](https://github.com/RnN90/ecel-modules) | Catálogo independente de módulos Terraform de padrão enterprise (Module-First) |
| [ecel-aws-001-serverless-logistics](https://github.com/RnN90/ecel-aws-001-serverless-logistics) | AWS-001: Enterprise Serverless Logistics Platform |
| [ecel-azure-001-serverless-logistics](https://github.com/RnN90/ecel-azure-001-serverless-logistics) | AZURE-001: Enterprise Serverless Logistics Platform |

## Criar um LAB

1. Clique em **Use this template** e crie o repositório do LAB.
2. Personalize a identidade: README, NOTICE, CHANGELOG, `governance/repository.json` e `.github/CODEOWNERS`.
3. Valide localmente com os comandos abaixo.
4. Cresça a estrutura por etapa, conforme o [guia de uso](docs/USAGE.md).

## Validar localmente

Pré-requisitos: Linux AMD64 com glibc, `make`, Python 3.11.8 ou superior (com `tarfile.data_filter`) e acesso HTTPS às fontes oficiais das ferramentas.

```sh
make repository-check     # arquivos obrigatórios, caminhos privados, pinning de actions e módulos
make bootstrap-quality    # baixa, verifica e instala a toolchain em local/quality
make quality              # executa os Quality Gates
make quality-security     # auditoria dos binários da toolchain
```

`make help` lista os comandos. O Bootstrap recusa sobrescrever um prefixo existente; para reinstalar, remova `local/quality`. Os gates nunca instalam ferramentas implicitamente, e uma ferramenta ausente bloqueia a execução em vez de produzir sucesso. A auditoria de binários mantém exit code não zero enquanto houver findings conhecidos; consulte os [limites da toolchain](docs/TOOLCHAIN_SECURITY.md).

## Estrutura

```text
.github/                    templates de colaboração, CODEOWNERS e workflow manual de qualidade
docs/                       guia de uso, Quality Framework e limites de segurança da toolchain
governance/                 manifesto da toolchain, lockfile Python e configuração do TFLint
scripts/                    Bootstrap, execução dos gates e verificações do repositório
validation/quality-project/ fixture sintética que exercita os 13 Quality Gates
Makefile                    comandos de validação
template-inventory.json     hashes do snapshot distribuído
```

## Documentação

| Documento | Conteúdo |
| --- | --- |
| [Guia de uso](docs/USAGE.md) | Personalização, componentes obrigatórios e opcionais, evolução por etapa |
| [Quality Framework](docs/FRAMEWORK.md) | Funcionamento, gates, integridade e CI |
| [Limites da toolchain](docs/TOOLCHAIN_SECURITY.md) | Findings conhecidos e controles compensatórios |
| [Engineering Standards](https://github.com/RnN90/ecel/blob/main/docs/ENGINEERING_STANDARDS.md) | Padrões oficiais do programa |

## Estado atual

O Quality Framework está na baseline **1.0.0 candidate** e é executável localmente. O workflow `.github/workflows/ci.yml` valida os padrões do repositório em Pull Requests, pushes na `main` e dispatch manual. O workflow da homologação temporária RB-002 fica no histórico Git.

## Contribuição, segurança e licença

Veja [CONTRIBUTING.md](CONTRIBUTING.md) e [SECURITY.md](SECURITY.md). Licenciado sob [Apache License 2.0](LICENSE); consulte também [NOTICE](NOTICE).
