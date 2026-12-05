# Política de segurança

## Como relatar

Relate vulnerabilidades de forma privada pelo [GitHub private vulnerability reporting](https://github.com/RnN90/ecel-template/security/advisories/new) deste repositório. Não publique detalhes, credenciais ou evidências sensíveis em Issues ou Pull Requests.

## Escopo

Golden Path e Quality Framework: scripts de Bootstrap e execução dos gates, manifestos de versões e workflow de exemplo. As limitações conhecidas da toolchain estão em [docs/TOOLCHAIN_SECURITY.md](docs/TOOLCHAIN_SECURITY.md).

## Princípios

- Somente dados sintéticos.
- Credenciais, Terraform state e plans com secrets nunca são versionados.
- Findings e exit codes brutos permanecem visíveis; exceções exigem aprovação explícita, escopo e prazo.
- A baseline **1.0.0 candidate** não constitui suporte de produção.

Consulte os [Security Standards do ECEL](https://github.com/RnN90/ecel/blob/main/docs/ENGINEERING_STANDARDS.md#security-standards).
