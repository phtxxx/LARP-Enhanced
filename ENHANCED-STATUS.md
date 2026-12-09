# LARP Enhanced 1.4.0 — estado inicial

## Base preservada
- Projeto-base: LarpCity / LARP
- Commit de origem: `f2d29fea48a920b608c2e750d25ebfe06e0288c2`
- Licença herdada: GPL-3.0-or-later (manter avisos, créditos e obrigações da licença)
- Esta pasta é uma cópia independente. O pacote original e a extração de auditoria permanecem intactos.

## Estado
- Fork local criado a partir do código-fonte fornecido.
- Primeira otimização de código aplicada em `apps/larp/src/translate.rs`: o thread que percorre os arquivos também processa jobs; para arquivos com um único shader, deixa de criar um thread de sistema de vida curta. O número total de workers permanece igual ao limite solicitado.
- Adicionado teste unitário para garantir que um job não gere thread adicional e que o paralelismo total continue limitado.
- Adicionado build experimental específico para Ryzen Zen 3 (`-C target-cpu=znver3`) em pasta separada; não substitui o build genérico e ainda precisa de comparação de desempenho no PC do usuário.
- Auditoria estática e testes auxiliares Python executados; testes Rust e build ainda pendentes porque `rustc`/`cargo` não estão instalados neste ambiente. A otimização ainda não tem benchmark antes/depois.

## Regras de desenvolvimento
1. Uma mudança por vez, em commits separados.
2. Não alterar cache de shaders, chaves de cache ou escopo de PSO sem testes específicos e revisão das invariantes existentes.
3. Não aceitar micro-otimizações sem medição antes/depois.
4. Preservar precisão/resultado visual; comparar DXIL e capturas quando houver alteração no tradutor.
5. Medir FPS médio, 1% low, frametime p95/p99, RAM e VRAM em cenas reproduzíveis.
6. Manter o comportamento NVIDIA Windows; qualquer ajuste AMD/Linux deve permanecer condicionado à plataforma apropriada.
7. Não adicionar novas variáveis `LARP_*` ou opções persistentes sem justificativa e plano de remoção/promoção.

## Próximo bloqueio técnico
Instalar a toolchain Rust exigida pelo projeto (Rust 1.88 ou superior, conforme `rust-toolchain.toml`) e compilar/testar em Windows com DirectX 12. O build Linux/CI pode validar partes do código, mas não substitui testes gráficos em hardware Windows.

## Perfil de benchmark do usuário

PC de referência confirmado: Ryzen 7 5700X (8C/16T), RTX 3060 12 GB, 32 GB RAM, Full HD (1920×1080). Ver `docs/benchmark/PC-REFERENCE-RYZEN-5700X-RTX3060-1080P.md` para o cálculo atual de workers e o protocolo de baseline. Nenhum resultado de FPS foi medido ainda.
