# RoBERTa Setup Check Script
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RoBERTa Setup Check" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allOK = $true

# 1. Check conda environment
Write-Host "1. Checking conda environment..." -ForegroundColor Yellow
if ($env:CONDA_DEFAULT_ENV -eq "kgan") {
    Write-Host "   OK: kgan environment is active" -ForegroundColor Green
} else {
    Write-Host "   ERROR: kgan environment is NOT active" -ForegroundColor Red
    Write-Host "     Current: $env:CONDA_DEFAULT_ENV" -ForegroundColor Yellow
    Write-Host "     Run: conda activate kgan" -ForegroundColor Yellow
    $allOK = $false
}
Write-Host ""

# 2. Check transformers library
Write-Host "2. Checking transformers library..." -ForegroundColor Yellow
$result = python -c "from transformers import RobertaModel, RobertaTokenizer; print('OK')" 2>&1
if ($LASTEXITCODE -eq 0 -and $result -match "OK") {
    Write-Host "   OK: transformers library is installed" -ForegroundColor Green
} else {
    Write-Host "   ERROR: transformers library not found" -ForegroundColor Red
    Write-Host "     Install: pip install transformers" -ForegroundColor Yellow
    $allOK = $false
}
Write-Host ""

# 3. Check roberta-base directory
Write-Host "3. Checking roberta-base directory..." -ForegroundColor Yellow
if (Test-Path "roberta-base") {
    Write-Host "   OK: roberta-base directory exists" -ForegroundColor Green
    
    $requiredFiles = @("config.json", "pytorch_model.bin", "vocab.json", "merges.txt")
    $missingFiles = @()
    
    foreach ($file in $requiredFiles) {
        $filePath = Join-Path "roberta-base" $file
        if (Test-Path $filePath) {
            $size = (Get-Item $filePath).Length / 1MB
            Write-Host "     OK: $file exists ($([math]::Round($size, 2)) MB)" -ForegroundColor Green
        } else {
            Write-Host "     ERROR: $file is missing" -ForegroundColor Red
            $missingFiles += $file
        }
    }
    
    if ($missingFiles.Count -gt 0) {
        Write-Host "   WARNING: Missing files: $($missingFiles -join ', ')" -ForegroundColor Yellow
        $allOK = $false
    }
} else {
    Write-Host "   ERROR: roberta-base directory does NOT exist" -ForegroundColor Red
    Write-Host "     Expected: roberta-base folder in project root" -ForegroundColor Yellow
    $allOK = $false
}
Write-Host ""

# 4. Check RoBERTa embeddings
Write-Host "4. Checking RoBERTa graph embeddings..." -ForegroundColor Yellow
$robertaEmbeddings = @(
    "embeddings\14semeval_rest_graph_distmult_roberta.pkl",
    "embeddings\14semeval_laptop_graph_distmult_roberta.pkl"
)

foreach ($emb in $robertaEmbeddings) {
    if (Test-Path $emb) {
        Write-Host "   OK: $emb exists" -ForegroundColor Green
    } else {
        Write-Host "   ERROR: $emb is missing" -ForegroundColor Red
        $allOK = $false
    }
}
Write-Host ""

# Summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if ($allOK) {
    Write-Host "SUCCESS: All checks passed! RoBERTa is ready." -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now run:" -ForegroundColor Yellow
    Write-Host "  .\train_bert_roberta.ps1" -ForegroundColor Gray
} else {
    Write-Host "FAILED: Some checks failed. Please fix the issues above." -ForegroundColor Red
    Write-Host ""
    Write-Host "To download RoBERTa model:" -ForegroundColor Yellow
    Write-Host "  1. Go to: https://huggingface.co/roberta-base/tree/main" -ForegroundColor Gray
    Write-Host "  2. Download: config.json, pytorch_model.bin, vocab.json, merges.txt" -ForegroundColor Gray
    Write-Host "  3. Create folder: mkdir roberta-base" -ForegroundColor Gray
    Write-Host "  4. Place all files in roberta-base folder" -ForegroundColor Gray
}
Write-Host ""
