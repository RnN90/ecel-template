# Contribuir com o Golden Path

Este repositório mantém o scaffolding de novos LABs e o Quality Framework. Conteúdo de domínio de um LAB e cópias da governança não pertencem a ele.

## Fluxo

1. Abra uma Issue descrevendo o requisito concreto, o consumidor e o critério de aceite.
2. Trabalhe em uma branch curta (`feat/`, `fix/`, `docs/` ou `refactor/`).
3. Abra um Pull Request preenchendo o template: motivação, validação, segurança, custos e Rollback.
4. A integração em `main` é feita por squash merge, com mensagem no padrão Conventional Commits.

## Validação

Execute `make repository-check` e `make quality` com uma toolchain verificada (veja [docs/FRAMEWORK.md](docs/FRAMEWORK.md)). Mudanças no framework atualizam `template-inventory.json` e o CHANGELOG. Pins e lockfiles mudam somente em Pull Request dedicado. Exit codes e findings nunca são alterados ou suprimidos.

## Padrões

Siga os [Engineering Standards](https://github.com/RnN90/ecel/blob/main/docs/ENGINEERING_STANDARDS.md) e a [política de documentação](https://github.com/RnN90/ecel/blob/main/docs/LANGUAGE_POLICY.md): prosa em PT-BR com terminologia técnica em inglês. Nunca versione credenciais, Terraform state, dados reais ou evidências privadas.
