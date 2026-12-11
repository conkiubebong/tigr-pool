param([string]$Daomai = 'daomai')
Set-Location (Split-Path -Parent $PSScriptRoot)
& $Daomai run --path . tests/test_pool.tg
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED'; exit 1 }
Write-Host 'tigr-pool: all tests passed'