# Auditoria técnica inicial — LARP Enhanced 1.4.0

Data da auditoria: 2026-12-08
Base: commit `f2d29fea48a920b608c2e750d25ebfe06e0288c2`

## 1. Integridade e estrutura
- Arquivo-fonte recebido: `larp-f2d29fea48a920b608c2e750d25ebfe06e0288c2.zip`
- SHA-256 do ZIP: `44044fcf63a58ebade50b185548be4976578b6c38b06f4c25cb8d4ce4edda2d3`
- Teste do ZIP: sem erros de integridade.
- Conteúdo extraído: 594 arquivos, incluindo 341 arquivos Rust.
- Workspace Rust com `apps/larp` e crates separados para GPU, shader, pipeline, HLE, formatos, loader e core.
- Licença: GPL-3.0-or-later. Preservar licença, créditos e avisos.

## 2. Sistemas existentes que não devem ser duplicados

### Cache de shaders
`crates/larp-gpu/src/shader_cache.rs` já usa cache de conteúdo e inclui na identidade da tradução o hash BLAKE3 das fontes/configurações, modo wave32, modo diagnostics, regras aplicáveis e conteúdo do shader. Entradas passam pelo cache endereçado por conteúdo de `larp-pipeline`, com escrita atômica e nova tradução se a leitura falhar.

**Decisão:** não reescrever nem alterar chaves/invalidação do cache na primeira rodada. Qualquer mudança exige testes de compatibilidade e invalidação.

### Compilação de pipelines
`crates/larp-gpu/src/pipeline/make.rs` já mantém fila e workers para criação de pipelines, dimensionando workers com base em processadores lógicos e RAM; o código documenta medições históricas de diferentes quantidades de workers.

**Decisão:** não aumentar workers por padrão sem medir tempo de compilação, RAM privada/pico, CPU e impacto no jogo em execução.

### Tradução de shaders
`apps/larp/src/translate.rs` já oferece execução paralela e opção explícita de quantidade de jobs. A árvore `crates/larp-shader` contém parser/IR/emissão e testes extensos.

**Decisão:** preservar equivalência de saída e precisão. Otimizações do tradutor precisam medir tempo, tamanho/bytes DXIL e validar wave32 (NVIDIA) e wave64 (AMD).

### Diagnóstico e medição
O repositório inclui builds `diag` e `tracy`, ferramentas para relatório de frames e um analisador de medições PresentMon que redige caminhos e dados pessoais. A documentação define evidências de FPS/frametime e medições reproduzíveis.

**Decisão:** aproveitar esses instrumentos antes de implementar alterações de performance.

## 3. Testes executados neste ambiente

- `tools/measure/tests`: 60 testes Python — aprovados.
- `tools/frame-report`: 8 testes Python — aprovados.
- `tools/pr-groups`: 15 testes Python — aprovados.
- Total: 83 testes Python aprovados.
- `rustc` e `cargo` não estão instalados neste ambiente; portanto, nenhum teste Rust, `cargo check` ou build do executável foi executado.
- Não há GPU/Windows/DirectX 12 neste ambiente para medir FPS, frametime, VRAM ou validar imagens.

## 4. Prioridades para a próxima fase

1. **P0 — Toolchain e baseline:** instalar Rust 1.88+ (ver `rust-toolchain.toml`), compilar e executar `cargo test --workspace`, `cargo check --workspace --features diagnostics` e `cargo build --release -p larp` em Windows.
2. **P1 — Baseline real:** medir cenas repetíveis com cache frio e quente; FPS médio, 1% low, frametime p95/p99, tempo de shader/pipeline, RAM e VRAM.
3. **P2 — Frame pacing:** usar Tracy/PresentMon e logs para localizar o maior custo real (CPU, GPU, espera, pipeline, streaming ou cópia). Só então escolher uma alteração.
4. **P3 — Memória/streaming:** auditar alocadores, residency, staging, copyback e budgets com dados de VRAM/RAM e eventos de device removal.
5. **P4 — Qualidade visual/compatibilidade:** comparar capturas e validar wave32/wave64 antes de qualquer alteração no shader IR/emissão.
6. **P5 — Distribuição:** criar identidade/versionamento Enhanced, changelog e empacotamento separado, sem substituir os arquivos do LARP original.

## 5. Restrições de engenharia herdadas

- Uma alteração funcional por commit; evitar mega-refactors.
- Sem micro-otimizações sem números antes/depois.
- Não enfraquecer o escopo de PSO por adaptador/driver/PIX.
- Workarounds AMD e Linux devem permanecer condicionados à plataforma.
- Evitar novas variáveis `LARP_*` e opções persistentes sem justificativa concreta.
- Não incluir executáveis, DLLs, SDKs proprietários ou arquivos do jogo no repositório.

## 6. Conclusão

O código-fonte está disponível e o fork local independente foi criado. A auditoria confirma que o projeto já possui infraestrutura madura para cache, compilação paralela, diagnóstico e medição. Ainda não há evidência suficiente para afirmar que uma alteração específica aumentará FPS ou reduzirá stuttering. O próximo passo correto é obter build/testes Rust e uma baseline em Windows com GPU, e então implementar a primeira melhoria orientada por medição.
