# ============================================================================
# KGAN Training Script - Comprehensive Experiments for Paper
# ============================================================================
# This script runs all experiments for the KGAN paper report
# Usage: .\run_all_experiments.ps1 [-Phase <1|2|3|all>] [-Runs <1|5>]
# ============================================================================

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("1", "2", "3", "all")]
    [string]$Phase = "all",
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("1", "5")]
    [int]$Runs = 1,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipExisting = $false
)

# Activate conda environment
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "KGAN Training Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Phase: $Phase" -ForegroundColor Yellow
Write-Host "Runs per experiment: $Runs" -ForegroundColor Yellow
Write-Host "Skip existing results: $SkipExisting" -ForegroundColor Yellow
Write-Host ""

# Check if conda environment is activated
if (-not $env:CONDA_DEFAULT_ENV -or $env:CONDA_DEFAULT_ENV -ne "kgan") {
    Write-Host "Warning: kgan conda environment not detected!" -ForegroundColor Red
    Write-Host "Please run: conda activate kgan" -ForegroundColor Yellow
    Write-Host "Continuing anyway..." -ForegroundColor Yellow
    Write-Host ""
}

# Create results directory
$resultsDir = "experiment_results"
if (-not (Test-Path $resultsDir)) {
    New-Item -ItemType Directory -Path $resultsDir | Out-Null
    Write-Host "Created results directory: $resultsDir" -ForegroundColor Green
}

# Function to run training command
function Run-Experiment {
    param(
        [string]$Name,
        [string]$Command,
        [string]$OutputDir,
        [string]$LogFile
    )
    
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    Write-Host "Running: $Name" -ForegroundColor Cyan
    Write-Host "Output: $OutputDir" -ForegroundColor Gray
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    
    # Check if already exists
    if ($SkipExisting -and (Test-Path $OutputDir)) {
        $pthFiles = Get-ChildItem -Path $OutputDir -Filter "*.pth" -ErrorAction SilentlyContinue
        if ($pthFiles.Count -gt 0) {
            Write-Host "Skipping (already exists): $Name" -ForegroundColor Yellow
            return
        }
    }
    
    # Create output directory
    if (-not (Test-Path $OutputDir)) {
        New-Item -ItemType Directory -Path $OutputDir | Out-Null
    }
    
    # Run command and log output
    $fullCommand = "$Command 2>&1 | Tee-Object -FilePath `"$LogFile`""
    
    $startTime = Get-Date
    try {
        Invoke-Expression $fullCommand
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalMinutes
        
        Write-Host "✓ Completed: $Name (Duration: $([math]::Round($duration, 2)) minutes)" -ForegroundColor Green
        Write-Host ""
        
        return $true
    }
    catch {
        Write-Host "✗ Failed: $Name" -ForegroundColor Red
        Write-Host "Error: $_" -ForegroundColor Red
        Write-Host ""
        return $false
    }
}

# ============================================================================
# PHASE 1: Core KGNN Experiments (GloVe + BERT)
# ============================================================================

if ($Phase -eq "1" -or $Phase -eq "all") {
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "PHASE 1: Core KGNN Experiments" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host ""
    
    # Update main_total.py for multiple runs if needed
    if ($Runs -eq 5) {
        Write-Host "Updating main_total.py for $Runs runs..." -ForegroundColor Yellow
        $mainFile = "main_total.py"
        $content = Get-Content $mainFile -Raw
        $content = $content -replace "for i in range\(1\):", "for i in range($Runs):"
        Set-Content -Path $mainFile -Value $content -NoNewline
        Write-Host "✓ Updated main_total.py for $Runs runs" -ForegroundColor Green
        Write-Host ""
    }
    
    $experiments = @(
        # KGNN-GloVe on all datasets
        @{
            Name = "KGNN-GloVe-14semeval_laptop"
            Command = "python -m main_total -ds_name 14semeval_laptop -bs 32 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 400 -kge analogy -gcn 0 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/KGNN_GloVe_14laptop`""
            OutputDir = "$resultsDir/KGNN_GloVe_14laptop"
        },
        @{
            Name = "KGNN-GloVe-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/KGNN_GloVe_14rest`""
            OutputDir = "$resultsDir/KGNN_GloVe_14rest"
        },
        @{
            Name = "KGNN-GloVe-15semeval_rest"
            Command = "python -m main_total -ds_name 15semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/KGNN_GloVe_15rest`""
            OutputDir = "$resultsDir/KGNN_GloVe_15rest"
        },
        @{
            Name = "KGNN-GloVe-16semeval_rest"
            Command = "python -m main_total -ds_name 16semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/KGNN_GloVe_16rest`""
            OutputDir = "$resultsDir/KGNN_GloVe_16rest"
        },
        @{
            Name = "KGNN-GloVe-Twitter"
            Command = "python -m main_total -ds_name Twitter -bs 32 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/KGNN_GloVe_Twitter`""
            OutputDir = "$resultsDir/KGNN_GloVe_Twitter"
        },
        
        # KGNN-BERT on main datasets
        @{
            Name = "KGNN-BERT-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.00003 -n_epoch 20 -model KGNN -dim_w 768 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 1 -save_dir `"$resultsDir/KGNN_BERT_14rest`""
            OutputDir = "$resultsDir/KGNN_BERT_14rest"
        },
        @{
            Name = "KGNN-BERT-14semeval_laptop"
            Command = "python -m main_total -ds_name 14semeval_laptop -bs 32 -learning_rate 0.00003 -n_epoch 20 -model KGNN -dim_w 768 -dim_k 400 -kge analogy -gcn 0 -is_test 0 -is_bert 1 -save_dir `"$resultsDir/KGNN_BERT_14laptop`""
            OutputDir = "$resultsDir/KGNN_BERT_14laptop"
        }
    )
    
    $successCount = 0
    $totalCount = $experiments.Count
    
    foreach ($exp in $experiments) {
        $logFile = "$resultsDir/$($exp.Name)_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
        if (Run-Experiment -Name $exp.Name -Command $exp.Command -OutputDir $exp.OutputDir -LogFile $logFile) {
            $successCount++
        }
        Start-Sleep -Seconds 2  # Brief pause between experiments
    }
    
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "PHASE 1 Summary: $successCount/$totalCount completed" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host ""
}

# ============================================================================
# PHASE 2: Baseline Models Comparison
# ============================================================================

if ($Phase -eq "2" -or $Phase -eq "all") {
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "PHASE 2: Baseline Models Comparison" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host ""
    
    $baselines = @(
        # ASGCN
        @{
            Name = "ASGCN-GloVe-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model ASGCN -dim_w 300 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/ASGCN_GloVe_14rest`""
            OutputDir = "$resultsDir/ASGCN_GloVe_14rest"
        },
        @{
            Name = "ASGCN-BERT-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.00003 -n_epoch 20 -model ASGCN -dim_w 768 -is_test 0 -is_bert 1 -save_dir `"$resultsDir/ASGCN_BERT_14rest`""
            OutputDir = "$resultsDir/ASGCN_BERT_14rest"
        },
        
        # ATAE_LSTM
        @{
            Name = "ATAE_LSTM-GloVe-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model ATAE -dim_w 300 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/ATAE_GloVe_14rest`""
            OutputDir = "$resultsDir/ATAE_GloVe_14rest"
        },
        
        # GCAE
        @{
            Name = "GCAE-GloVe-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model GCAE -dim_w 300 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/GCAE_GloVe_14rest`""
            OutputDir = "$resultsDir/GCAE_GloVe_14rest"
        },
        
        # IAN
        @{
            Name = "IAN-GloVe-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model IAN -dim_w 300 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/IAN_GloVe_14rest`""
            OutputDir = "$resultsDir/IAN_GloVe_14rest"
        }
    )
    
    $successCount = 0
    $totalCount = $baselines.Count
    
    foreach ($exp in $baselines) {
        $logFile = "$resultsDir/$($exp.Name)_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
        if (Run-Experiment -Name $exp.Name -Command $exp.Command -OutputDir $exp.OutputDir -LogFile $logFile) {
            $successCount++
        }
        Start-Sleep -Seconds 2
    }
    
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "PHASE 2 Summary: $successCount/$totalCount completed" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host ""
}

# ============================================================================
# PHASE 3: Advanced Experiments (Optional)
# ============================================================================

if ($Phase -eq "3" -or $Phase -eq "all") {
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "PHASE 3: Advanced Experiments" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host ""
    
    $advanced = @(
        # KGNN with SenticNet5 (gcn=1)
        @{
            Name = "KGNN-GloVe-GCN1-14semeval_rest"
            Command = "python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 1 -is_test 0 -is_bert 0 -save_dir `"$resultsDir/KGNN_GloVe_GCN1_14rest`""
            OutputDir = "$resultsDir/KGNN_GloVe_GCN1_14rest"
        }
    )
    
    $successCount = 0
    $totalCount = $advanced.Count
    
    foreach ($exp in $advanced) {
        $logFile = "$resultsDir/$($exp.Name)_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
        if (Run-Experiment -Name $exp.Name -Command $exp.Command -OutputDir $exp.OutputDir -LogFile $logFile) {
            $successCount++
        }
        Start-Sleep -Seconds 2
    }
    
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "PHASE 3 Summary: $successCount/$totalCount completed" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host ""
}

# ============================================================================
# Final Summary
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "All Experiments Completed!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Results saved in: $resultsDir" -ForegroundColor Green
Write-Host ""
Write-Host "To view results, check:" -ForegroundColor Yellow
Write-Host "  - Model weights: $resultsDir/*/KGNN_*.pth" -ForegroundColor Gray
Write-Host "  - Training logs: $resultsDir/*.log" -ForegroundColor Gray
Write-Host ""

