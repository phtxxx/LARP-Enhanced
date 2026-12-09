# LARP Enhanced — changelog

## 1.4.0 — primeira alteração experimental

### Otimização de processamento offline de shaders
- `apps/larp/src/translate.rs`: o thread chamador agora participa do processamento dos shaders em cada arquivo.
- Para um arquivo com um único job, a implementação não cria mais um thread de sistema adicional.
- Para vários jobs, mantém o mesmo número total de workers (`min(threads, jobs)`), mas cria apenas `total - 1` threads auxiliares.
- O nome do thread principal não é alterado quando o Tracy está ativo; somente os threads auxiliares recebem nomes `larp-translate-*`.
- Teste unitário adicionado para os limites de threads auxiliares.

### Limitações de validação
- Ainda não compilado com Rust nesta sessão (toolchain ausente).
- Ainda não executado no Windows nem medido em arquivos reais de jogo.
- Esta mudança otimiza a ferramenta de tradução offline; não deve ser anunciada como aumento de FPS no jogo.

### Build experimental para Ryzen 7 5700X
- Adicionado `tools/build/build-ryzen-5700x.ps1`, que gera um binário separado com `-C target-cpu=znver3`.
- O build é opcional e específico para Zen 3; o build genérico permanece preservado.
- Não há ganho de FPS declarado antes da comparação em hardware real.
