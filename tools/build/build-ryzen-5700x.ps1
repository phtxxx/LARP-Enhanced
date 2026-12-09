$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$targetTriple = 'x86_64-pc-windows-msvc'
$targetDir = Join-Path $repoRoot 'target\ryzen-5700x'

if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    throw 'Cargo não encontrado. Instale a toolchain Rust definida em rust-toolchain.toml e o Visual Studio Build Tools (MSVC).'
}
if (-not (Get-Command rustc -ErrorAction SilentlyContinue)) {
    throw 'rustc não encontrado. Instale a toolchain Rust definida em rust-toolchain.toml.'
}

$rustVersion = (& rustc --version)
Write-Host "Toolchain: $rustVersion"
Write-Host 'Perfil: Ryzen 5000 / Zen 3 (znver3).'
Write-Host 'ATENÇÃO: o executável resultante é específico para CPUs compatíveis com Zen 3 e não deve substituir a versão genérica.'

$oldRustFlags = $env:RUSTFLAGS
$oldTargetDir = $env:CARGO_TARGET_DIR
try {
    $env:RUSTFLAGS = '-C target-cpu=znver3'
    $env:CARGO_TARGET_DIR = $targetDir
    Push-Location $repoRoot
    try {
        cargo build --locked --release --target $targetTriple -p larp
        if ($LASTEXITCODE -ne 0) {
            throw "Compilação falhou com código $LASTEXITCODE."
        }
    }
    finally {
        Pop-Location
    }
}
finally {
    $env:RUSTFLAGS = $oldRustFlags
    $env:CARGO_TARGET_DIR = $oldTargetDir
}

$exe = Join-Path $targetDir "$targetTriple\release\larp.exe"
if (-not (Test-Path $exe)) {
    throw "Compilação terminou, mas o executável esperado não foi encontrado: $exe"
}
Write-Host "Executável criado: $exe" -ForegroundColor Green
