# Build experimental otimizado para Ryzen 7 5700X

O script `tools/build/build-ryzen-5700x.ps1` compila o binário Windows com `-C target-cpu=znver3`, habilitando ao compilador Rust o conjunto de instruções e o ajuste de CPU da arquitetura Zen 3.

## Como executar no Windows

Abra PowerShell na pasta do projeto e execute:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\tools\build\build-ryzen-5700x.ps1
```

O executável será gerado em:

```text
target\ryzen-5700x\x86_64-pc-windows-msvc\release\larp.exe
```

## Compatibilidade e segurança

- Este é um build experimental específico para CPUs AMD Zen 3 compatíveis, como o Ryzen 7 5700X.
- Não substitui o build genérico e não deve ser distribuído como versão universal.
- O script usa uma pasta `CARGO_TARGET_DIR` separada para não misturar artefatos com outros perfis.
- O script restaura `RUSTFLAGS` e `CARGO_TARGET_DIR` ao terminar.
- É necessário ter Rust/MSVC e o SDK do Windows instalados.

## O que precisa ser medido

Comparar build genérico e build Zen 3 com o mesmo jogo, mesma cena, mesmos ajustes e cache equivalente. Registrar FPS médio, 1% low, frametime p95/p99, uso de CPU, RAM e VRAM. A compilação direcionada pode acelerar trechos CPU-bound, mas não garante aumento de FPS: o ganho precisa ser medido e pode ser nulo quando o limite estiver na GPU ou no driver.
