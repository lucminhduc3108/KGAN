# ============================================================================
# KGAN Single Experiment Runner
# ============================================================================
# Run a single experiment with custom parameters
# Usage: .\run_single_experiment.ps1 -Dataset <name> -Model <name> [options]
# ============================================================================

param(
    [Parameter(Mandatory=$true)]
    [string]$Dataset,
    
    [Parameter(Mandatory=$true)]
    [ValidateSet("KGNN", "ASGCN", "ATAE", "GCAE", "IAN", "TNet", "RGAT", "BERT_vanilla")]
    [string]$Model,
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("GloVe", "BERT")]
    [string]$Embedding = "GloVe",
    
    [Parameter(Mandatory=$false)]
    [int]$BatchSize = 64,
    
    [Parameter(Mandatory=$false)]
    [int]$Epochs = 20,
    
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "experiment_results"
)

# Set parameters based on dataset
$dim_w = if ($Embedding -eq "BERT") { 768 } else { 300 }
$dim_k = if ($Dataset -match "laptop") { 400 } else { 200 }
$kge = if ($Dataset -match "laptop") { "analogy" } else { "distmult" }
$bs = if ($Dataset -match "laptop") { 32 } else { 64 }
$learning_rate = if ($Embedding -eq "BERT") { 0.00003 } else { 0.001 }
$is_bert = if ($Embedding -eq "BERT") { 1 } else { 0 }
$dropout = if ($Embedding -eq "BERT") { 0.0 } else { 0.5 }

# Override batch size if provided
if ($BatchSize -ne 64) {
    $bs = $BatchSize
}

# Build command
$saveDir = "$OutputDir/${Model}_${Embedding}_${Dataset}"
$expName = "${Model}-${Embedding}-${Dataset}"

$command = "python -m main_total -ds_name $Dataset -bs $bs -learning_rate $learning_rate -n_epoch $Epochs -model $Model -dim_w $dim_w -dim_k $dim_k -kge $kge -gcn 0 -is_test 0 -is_bert $is_bert -save_dir `"$saveDir`""

if ($Embedding -eq "GloVe") {
    $command += " -dropout_rate $dropout"
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Running Single Experiment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Experiment: $expName" -ForegroundColor Yellow
Write-Host "Command: $command" -ForegroundColor Gray
Write-Host ""

# Create output directory
if (-not (Test-Path $saveDir)) {
    New-Item -ItemType Directory -Path $saveDir | Out-Null
}

# Run command
$logFile = "$OutputDir/${expName}_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
$fullCommand = "$command 2>&1 | Tee-Object -FilePath `"$logFile`""

$startTime = Get-Date
try {
    Invoke-Expression $fullCommand
    $endTime = Get-Date
    $duration = ($endTime - $startTime).TotalMinutes
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "✓ Experiment completed!" -ForegroundColor Green
    Write-Host "Duration: $([math]::Round($duration, 2)) minutes" -ForegroundColor Green
    Write-Host "Results saved to: $saveDir" -ForegroundColor Green
    Write-Host "Log file: $logFile" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
}
catch {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "✗ Experiment failed!" -ForegroundColor Red
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
}

