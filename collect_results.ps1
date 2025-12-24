# ============================================================================
# KGAN Results Collection Script
# ============================================================================
# Collects and summarizes training results from experiment_results directory
# ============================================================================

param(
    [string]$ResultsDir = "experiment_results"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "KGAN Results Collection" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $ResultsDir)) {
    Write-Host "Error: Results directory not found: $ResultsDir" -ForegroundColor Red
    exit 1
}

# Find all model weight files
$modelFiles = Get-ChildItem -Path $ResultsDir -Recurse -Filter "*.pth" | Where-Object { $_.Name -match "time\d" }

Write-Host "Found $($modelFiles.Count) model files" -ForegroundColor Green
Write-Host ""

# Extract results from log files
$logFiles = Get-ChildItem -Path $ResultsDir -Filter "*.log"

Write-Host "========================================" -ForegroundColor Yellow
Write-Host "Training Results Summary" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
Write-Host ""

$results = @()

foreach ($logFile in $logFiles) {
    $content = Get-Content $logFile -Raw
    
    # Extract experiment name from filename
    $expName = $logFile.BaseName
    
    # Try to extract accuracy and F1 from log
    $accMatch = [regex]::Match($content, "test accuracy:\s*([\d.]+)")
    $f1Match = [regex]::Match($content, "macro-f1:\s*([\d.]+)")
    
    if ($accMatch.Success -or $f1Match.Success) {
        $acc = if ($accMatch.Success) { $accMatch.Groups[1].Value } else { "N/A" }
        $f1 = if ($f1Match.Success) { $f1Match.Groups[1].Value } else { "N/A" }
        
        $results += [PSCustomObject]@{
            Experiment = $expName
            Accuracy = $acc
            F1 = $f1
            LogFile = $logFile.Name
        }
    }
}

# Display results table
if ($results.Count -gt 0) {
    $results | Format-Table -AutoSize
    
    # Save to CSV
    $csvFile = "$ResultsDir/results_summary_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $results | Export-Csv -Path $csvFile -NoTypeInformation
    Write-Host "Results saved to: $csvFile" -ForegroundColor Green
} else {
    Write-Host "No results found in log files" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "Model Files Summary" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
Write-Host ""

$modelSummary = $modelFiles | ForEach-Object {
    $dir = $_.Directory.Name
    $file = $_.Name
    $size = [math]::Round($_.Length / 1MB, 2)
    
    [PSCustomObject]@{
        Directory = $dir
        File = $file
        Size_MB = $size
        Modified = $_.LastWriteTime
    }
}

$modelSummary | Format-Table -AutoSize

Write-Host ""
Write-Host "Total model files: $($modelFiles.Count)" -ForegroundColor Green
Write-Host "Total size: $([math]::Round(($modelFiles | Measure-Object -Property Length -Sum).Sum / 1MB, 2)) MB" -ForegroundColor Green

