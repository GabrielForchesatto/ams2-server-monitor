# AMS2 Monitor do Servidor

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Grava processador, memória, envio de internet e ping do servidor dedicado de Automobilista 2 durante a corrida, uma vez por segundo, para descobrir o que causa uma travada. São dois scripts de PowerShell, sem nada para instalar.

## O que resolve

Quando uma corrida trava, a causa pode estar no servidor, no PC ou na internet. O monitor grava os números de cada um durante a corrida.

Este é o resumo que ele dá depois da corrida: duas noites lado a lado, com o processador do servidor, o envio, o ping, o núcleo mais ocupado e a memória livre. Foi feito com os arquivos simulados de [`amostras`](amostras).

```text
Métrica (segundos com carga)                18/12 20:00  19/12 20:00
CPU do servidor, média (% de 1 núcleo)              8.4         11.6
Upload com carga, média (kbps)                   2560.8       3041.7
Ping internet com carga, p95 (ms)                    29           30
Núcleo mais carregado, média (%)                   75.8         76.1
RAM livre, média (MB)                              4098       4095.3
```

## Recursos

| Recurso | Descrição |
|---|---|
| **Uma linha por segundo** | Processador e thread mais pesada do servidor, núcleo mais ocupado, memória livre, envio de internet e ping |
| **Início e fim automáticos** | Começa quando o servidor abre e para quando ele fecha |
| **Comparação entre corridas** | Duas corridas lado a lado, para avaliar o efeito de um ajuste como o `sleepActive` |

Medição num PC doméstico (Ryzen 5 5600G, 17 pilotos): cerca de 9% de **um** núcleo do processador e 2,7 Mbps de envio. Com `sleepActive` em 20 no lugar de 50, cerca de 11%. Nessas corridas, nem o servidor nem a internet explicaram as travadas.

## Sugestões para o jogo base

1. Esses números na tela do próprio servidor e na API dele: processador, envio, tempo de cada ciclo e ping por piloto.
2. Na documentação, quanto processador e envio esperar por piloto, e o que mudam o `sleepActive` e as outras opções de tempo.
3. Um aviso no registro quando um ciclo demora demais, com o addon responsável.

## Download

O [Source code (zip)](https://github.com/GabrielForchesatto/ams2-server-monitor/releases/latest) em Releases é o projeto inteiro. Não há .exe: são scripts de PowerShell que dá para ler. Para uma versão com gráficos, use o [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## Como usar

O monitor acompanha o **Automobilista 2 - Dedicated Server**, um aplicativo separado do jogo. Para instalar: na Steam, abra a **Biblioteca**, troque **Jogos** por **Ferramentas** no filtro da lista e procure por ele.

1. Antes da corrida, abra o `iniciar.bat`. Ele espera o servidor, grava em `dados` e para quando o servidor fecha.
2. Depois, abra o `resumo.bat`.
3. Para parar antes, abra o `parar.bat`.

Se o servidor não está na pasta padrão da Steam: `.\monitor.ps1 -Servidor "<pasta>"`.

Com as amostras:

```powershell
.\resumo.ps1 -Arquivo .\amostras\2026-12-19_2000_sleep20.csv -Comparar .\amostras\2026-12-18_2000_sleep50.csv
```

## Licença

[MIT](LICENSE). Projeto da comunidade, sem ligação com a Reiza Studios. Automobilista 2 e as suas marcas pertencem aos seus donos.
