# Plano de benchmark — PC de referência LARP Enhanced 1.4.0

## Hardware confirmado pelo usuário

- CPU: AMD Ryzen 7 5700X (8 núcleos / 16 threads)
- GPU: NVIDIA GeForce RTX 3060 12 GB
- RAM: 32 GB
- Resolução-alvo: Full HD, 1920 × 1080

A configuração acima é a máquina de referência para planejar e comparar testes. Frequência/limite de potência da GPU, versão do driver, armazenamento, Windows, jogo/título e configurações gráficas ainda precisam ser registrados antes de qualquer benchmark conclusivo.

## O que o código atual já faz nesta classe de hardware

### Workers de compilação de pipelines

Em `crates/larp-gpu/src/pipeline/make.rs`, o padrão é calculado como três quartos dos processadores lógicos, limitado por um teto de memória. Com 16 threads lógicas e 32 GiB de RAM (ou 31 GiB reportados pelo Windows), o cálculo atual resulta em:

- Durante execução normal: `min(16 × 3 / 4, 12) = 12` workers.
- Enquanto o título está retido no menu: `min(16, 12) = 12` workers.

Portanto, o PC de referência já atinge o teto de memória documentado para 32 GiB. Não há justificativa técnica para elevar o número padrão de workers antes de medir memória privada/pico, tempo total de compilação e impacto no jogo.

### Tradução offline de shaders

Em `apps/larp/src/translate.rs`, o padrão usa `available_parallelism()`, o que normalmente resulta em até 16 threads lógicas neste processador. A auditoria futura deve medir se o custo de criar grupos de threads por arquivo/container é relevante antes de propor um pool persistente ou outro escalonador.

## Protocolo de comparação

Executar o mesmo jogo, versão, save, rota/cena e configurações no LARP 1.3.0 original e no Enhanced, sem alterar simultaneamente driver, resolução ou opções gráficas.

1. Registrar Windows, driver NVIDIA, versão do jogo, build do LARP, CPU/GPU clocks, plano de energia e dispositivo de armazenamento.
2. Capturar uma passagem com cache frio (primeira execução após limpar apenas os caches de teste identificados e respaldados).
3. Capturar pelo menos três passagens com cache quente, sem limpar caches entre elas.
4. Medir com PresentMon: FPS médio, 1% low calculado de forma consistente, frametime p50/p95/p99, duração da captura e quedas/hitches.
5. Registrar CPU total e por núcleo, uso/clock/potência da GPU, VRAM dedicada/compartilhada, RAM e memória privada do processo.
6. Guardar logs e relatórios redigidos pelo `tools/measure/analyze.py`; classificar crash/device removal como falha e evidência incompleta como inconclusiva.
7. Repetir exatamente o mesmo procedimento após cada alteração isolada.

## Critérios para aceitar uma otimização

- Reproduzível em múltiplas execuções, não apenas em uma passagem.
- Melhora o indicador-alvo sem regressão relevante em 1% low ou p95/p99 frametime.
- Sem crashes, device removal, corrupção visual, regressão de compatibilidade ou crescimento descontrolado de RAM/VRAM.
- Cache frio e cache quente avaliados separadamente: não confundir ganho de cache com ganho de FPS durante o jogo.

## Primeira hipótese a investigar (ainda não comprovada)

A prioridade não é aumentar workers. O primeiro alvo de diagnóstico é separar tempo gasto em tradução de shader, compilação D3D12 do driver, espera por pipeline e streaming/cópias durante o jogo. Só os eventos/logs/PresentMon poderão indicar qual desses caminhos limita o desempenho no cenário real.

## Estado

Este documento define o perfil de referência e o protocolo. Não representa benchmark executado: ainda não há medições do PC, nem build/teste Rust/DirectX realizado neste ambiente.
