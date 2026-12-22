# AMS2 Monitor do Servidor

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Grava processador, memória, envio de internet e ping do servidor dedicado de Automobilista 2 durante a corrida, uma vez por segundo, para descobrir o que causa uma travada. São dois scripts de PowerShell, sem nada para instalar.

## Como começou

Algumas noites de corrida tinham travadas. Eu hospedo no mesmo PC em que corro, então podia ser o servidor, o jogo, o processador ou a internet, e de dentro do carro tudo isso parece a mesma coisa.

Este script grava uma linha por segundo enquanto o servidor está aberto. Na primeira corrida que medi, com 17 pilotos, o servidor usou 9% de um núcleo do processador e 2,7 Mbps de envio. Estava folgado. A causa das travadas é outra e eu ainda não achei, mas pelo menos o servidor saiu da lista.

Este é o resumo que ele dá depois da corrida: duas noites lado a lado, com o processador do servidor, o envio, o ping, o núcleo mais ocupado e a memória livre. Foi feito com os arquivos simulados de [`amostras`](amostras).

```text
Métrica (segundos com carga)                18/12 20:00  19/12 20:00
CPU do servidor, média (% de 1 núcleo)              8.4         11.6
Upload com carga, média (kbps)                   2560.8       3041.7
Ping internet com carga, p95 (ms)                    29           30
Núcleo mais carregado, média (%)                   75.8         76.1
RAM livre, média (MB)                              4098       4095.3
```

## O que ele faz

| O quê | Por quê |
|---|---|
| **Uma linha por segundo** com o processador e a thread mais pesada do servidor, o núcleo mais ocupado, a memória livre, o envio e o ping | As minhas corridas tinham travadas e eu não sabia se era o servidor, o PC ou a internet. Faltavam números |
| **Começa e termina com o servidor** | Uma coisa a menos para lembrar na noite da corrida |
| **Comparação entre duas corridas** | Mostra o que um ajuste como o `sleepActive` muda de verdade |

O que aprendi com ele, hospedando num PC de casa (Ryzen 5 5600G, 17 pilotos): o servidor usa cerca de 9% de **um** núcleo e 2,7 Mbps de envio. Com `sleepActive` em 20 no lugar de 50, cerca de 11%. Nessas corridas, nem o servidor nem a internet explicaram as travadas.

## O que a Reiza poderia levar para o jogo base

1. Esses números na tela do próprio servidor e na API dele: processador, envio, tempo de cada ciclo e ping por piloto.
2. Na documentação, quanto processador e envio esperar por piloto, e o que mudam o `sleepActive` e as outras opções de tempo.
3. Um aviso no registro quando um ciclo demora demais, com o addon responsável.

## Download

O [Source code (zip)](https://github.com/GabrielForchesatto/ams2-server-monitor/releases/latest) em Releases é o projeto inteiro. Não há .exe: são scripts de PowerShell que dá para ler. Para uma versão com gráficos, use o [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## Como usar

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
