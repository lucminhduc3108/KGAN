# ============================================================================
# KGAN Training Script: BERT + RoBERTa on 2 Main Datasets
# ============================================================================
# Train KGNN with BERT and RoBERTa on 2 main datasets
# 10 epochs per experiment
# ============================================================================

param(
    [Parameter(Mandatory=$false)]
    [int]$Epochs = 10
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "KGAN: BERT + RoBERTa Training" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Models: KGNN-BERT, KGNN-RoBERTa" -ForegroundColor Yellow
Write-Host "Datasets: 14semeval_rest, 14semeval_laptop" -ForegroundColor Yellow
Write-Host "Epochs: $Epochs" -ForegroundColor Yellow
Write-Host "Total experiments: 4" -ForegroundColor Yellow
Write-Host "Estimated time: 1.5-3 hours" -ForegroundColor Yellow
Write-Host ""

# Check conda environment
if (-not $env:CONDA_DEFAULT_ENV -or $env:CONDA_DEFAULT_ENV -ne "kgan") {
    Write-Host "Warning: kgan conda environment not detected!" -ForegroundColor Red
    Write-Host "Please run: conda activate kgan" -ForegroundColor Yellow
    Write-Host ""
}

# Create results directory
$resultsDir = "experiment_results"
if (-not (Test-Path $resultsDir)) {
    New-Item -ItemType Directory -Path $resultsDir | Out-Null
    Write-Host "Created results directory: $resultsDir" -ForegroundColor Green
}

# Define experiments
$experiments = @(
    # 14semeval_rest experiments
    @{
        Name = "KGNN-BERT-14semeval_rest"
        Dataset = "14semeval_rest"
        BatchSize = 64
        DimW = 768
        DimK = 200
        KGE = "distmult"
        IsBERT = 1
        LearningRate = 0.00003
        SaveDir = "$resultsDir/KGNN_BERT_14rest"
    },
    @{
        Name = "KGNN-RoBERTa-14semeval_rest"
        Dataset = "14semeval_rest"
        BatchSize = 64
        DimW = 768
        DimK = 200
        KGE = "distmult"
        IsBERT = 2
        LearningRate = 0.00003
        SaveDir = "$resultsDir/KGNN_RoBERTa_14rest"
    },
    
    # 14semeval_laptop experiments
    @{
        Name = "KGNN-BERT-14semeval_laptop"
        Dataset = "14semeval_laptop"
        BatchSize = 32
        DimW = 768
        DimK = 400
        KGE = "analogy"
        IsBERT = 1
        LearningRate = 0.00003
        SaveDir = "$resultsDir/KGNN_BERT_14laptop"
    },
    @{
        Name = "KGNN-RoBERTa-14semeval_laptop"
        Dataset = "14semeval_laptop"
        BatchSize = 32
        DimW = 768
        DimK = 400
        KGE = "analogy"
        IsBERT = 2
        LearningRate = 0.00003
        SaveDir = "$resultsDir/KGNN_RoBERTa_14laptop"
    }
)

$successCount = 0
$totalCount = $experiments.Count
$startTime = Get-Date

Write-Host "Starting $totalCount experiments..." -ForegroundColor Green
Write-Host ""

foreach ($exp in $experiments) {
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    Write-Host "Running: $($exp.Name)" -ForegroundColor Cyan
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    
    # Create output directory
    if (-not (Test-Path $exp.SaveDir)) {
        New-Item -ItemType Directory -Path $exp.SaveDir | Out-Null
    }
    
    # Build command
    $command = "python -m main_total -ds_name $($exp.Dataset) -bs $($exp.BatchSize) -learning_rate $($exp.LearningRate) -n_epoch $Epochs -model KGNN -dim_w $($exp.DimW) -dim_k $($exp.DimK) -kge $($exp.KGE) -gcn 0 -is_test 0 -is_bert $($exp.IsBERT) -save_dir `"$($exp.SaveDir)`""
    
    # Log file
    $logFile = "$resultsDir/$($exp.Name)_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
    
    Write-Host "Command: $command" -ForegroundColor Gray
    Write-Host "Output: $($exp.SaveDir)" -ForegroundColor Gray
    Write-Host "Log: $logFile" -ForegroundColor Gray
    Write-Host ""
    
    # Run experiment
    $expStartTime = Get-Date
    try {
        Invoke-Expression "$command 2>&1 | Tee-Object -FilePath `"$logFile`""
        $expEndTime = Get-Date
        $duration = ($expEndTime - $expStartTime).TotalMinutes
        
        Write-Host ""
        Write-Host "✓ Completed: $($exp.Name)" -ForegroundColor Green
        Write-Host "  Duration: $([math]::Round($duration, 2)) minutes" -ForegroundColor Green
        Write-Host ""
        
        $successCount++
    }
    catch {
        Write-Host ""
        Write-Host "✗ Failed: $($exp.Name)" -ForegroundColor Red
        Write-Host "  Error: $_" -ForegroundColor Red
        Write-Host ""
    }
    
    # Brief pause between experiments
    Start-Sleep -Seconds 2
}

$endTime = Get-Date
$totalDuration = ($endTime - $startTime).TotalHours

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Training Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Completed: $successCount/$totalCount experiments" -ForegroundColor $(if ($successCount -eq $totalCount) { "Green" } else { "Yellow" })
Write-Host "Total time: $([math]::Round($totalDuration, 2)) hours" -ForegroundColor Green
Write-Host ""
Write-Host "Results saved in: $resultsDir" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Check results: Get-ChildItem -Path $resultsDir -Recurse -Filter '*.pth'" -ForegroundColor Gray
Write-Host "  2. Collect results: .\collect_results.ps1" -ForegroundColor Gray
Write-Host ""

