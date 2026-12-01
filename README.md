# Presença Ativa

App de barra de menus para macOS que evita o status "Ausente" no Discord e no Microsoft Teams.

Funciona de segunda a sexta, das 9h às 15h. Após 2 minutos sem atividade, move o cursor 1 ponto e o devolve. Não clica, não digita e não usa a rede. Enquanto está ativo, mantém a tela acesa, inclusive na bateria.

## Uso

```sh
swift run --build-system native Verificacoes  # testes
./scripts/montar.sh             # gera dist/PresencaAtiva.app
open dist/PresencaAtiva.app
```

O build nativo é usado porque o padrão falhou neste ambiente só com Command Line Tools (Swift 6.4.2).

Conceda a permissão em Ajustes do Sistema > Privacidade e Segurança > Acessibilidade.

A assinatura é local (ad hoc): depois de recompilar, pode ser preciso remover o app dessa lista e adicioná-lo de novo.

## Estrutura

```text
presenca-ativa/
├── Package.swift          # alvos do Swift Package Manager
├── Resources/
│   └── Info.plist         # metadados do app
├── Sources/
│   ├── PresencaAtiva/     # app de barra de menus e acesso ao macOS
│   ├── PresencaCore/      # regras de horário e atividade
│   └── Verificacoes/      # testes executáveis, sem Xcode
└── scripts/
    └── montar.sh          # gera dist/PresencaAtiva.app
```

## Limites

- Não age com a tela bloqueada, com a tampa fechada ou com o Mac dormindo.
- Não altera um status definido manualmente no Discord ou no Teams.
- O Mac fica desbloqueado enquanto o app está ativo. Bloqueie a tela ao se afastar.
- Verifique a política da sua empresa antes de usar em equipamento ou conta corporativa.

Para mudar o horário, edite os valores padrão de `Horario` em `Sources/PresencaCore/Regras.swift`.
