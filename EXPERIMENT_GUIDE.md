# KGAN Experiments Guide

## 📋 Overview

This guide explains how to run comprehensive experiments for the KGAN paper report.

## 🚀 Quick Start

### Basic Usage

```powershell
# Activate conda environment first
conda activate kgan

# Run all experiments (Phase 1, 2, 3)
.\run_all_experiments.ps1

# Run only Phase 1 (Core KGNN experiments)
.\run_all_experiments.ps1 -Phase 1

# Run with 5 runs per experiment (for statistical significance)
.\run_all_experiments.ps1 -Phase 1 -Runs 5

# Skip experiments that already have results
.\run_all_experiments.ps1 -Phase all -SkipExisting
```

## 📊 Experiment Phases

### Phase 1: Core KGNN Experiments (Required)

**Purpose**: Train KGNN model on all datasets with GloVe and BERT embeddings

**Experiments**:
1. KGNN-GloVe on 14semeval_laptop
2. KGNN-GloVe on 14semeval_rest
3. KGNN-GloVe on 15semeval_rest
4. KGNN-GloVe on 16semeval_rest
5. KGNN-GloVe on Twitter
6. KGNN-BERT on 14semeval_rest
7. KGNN-BERT on 14semeval_laptop

**Estimated Time**: ~3-5 hours (1 run each) or ~15-25 hours (5 runs each)

### Phase 2: Baseline Models Comparison (Recommended)

**Purpose**: Compare KGNN with baseline models

**Experiments**:
1. ASGCN-GloVe on 14semeval_rest
2. ASGCN-BERT on 14semeval_rest
3. ATAE_LSTM-GloVe on 14semeval_rest
4. GCAE-GloVe on 14semeval_rest
5. IAN-GloVe on 14semeval_rest

**Estimated Time**: ~2-3 hours (1 run each)

### Phase 3: Advanced Experiments (Optional)

**Purpose**: Explore advanced configurations

**Experiments**:
1. KGNN with SenticNet5 (gcn=1) on 14semeval_rest

**Estimated Time**: ~30 minutes (1 run)

## ⚙️ Script Parameters

### -Phase
- `1`: Run only Phase 1 (Core KGNN)
- `2`: Run only Phase 2 (Baselines)
- `3`: Run only Phase 3 (Advanced)
- `all`: Run all phases (default)

### -Runs
- `1`: Single run per experiment (default, faster)
- `5`: Five runs per experiment (for statistical significance)

**Note**: When using `-Runs 5`, the script automatically modifies `main_total.py` to run 5 times. Remember to revert this if needed.

### -SkipExisting
- Skip experiments that already have model weights saved
- Useful for resuming interrupted training sessions

## 📁 Output Structure

```
experiment_results/
├── KGNN_GloVe_14laptop/
│   └── KGNN_14semeval_laptop_time0.pth
├── KGNN_GloVe_14rest/
│   └── KGNN_14semeval_rest_time0.pth
├── KGNN_BERT_14rest/
│   └── KGNN_14semeval_rest_time0_bert.pth
├── ASGCN_GloVe_14rest/
│   └── ASGCN_14semeval_rest_time0.pth
└── *.log (training logs)
```

## 📈 Collecting Results

After running experiments, you can collect results using:

```powershell
# List all trained models
Get-ChildItem -Path experiment_results -Recurse -Filter "*.pth"

# View a specific log
Get-Content experiment_results/KGNN_GloVe_14rest_*.log | Select-Object -Last 50
```

## 🔧 Manual Training (Alternative)

If you prefer to run experiments manually:

### Phase 1 Examples

```powershell
# KGNN-GloVe on 14semeval_rest
python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0 -save_dir "experiment_results/KGNN_GloVe_14rest"

# KGNN-BERT on 14semeval_rest
python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.00003 -n_epoch 20 -model KGNN -dim_w 768 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 1 -save_dir "experiment_results/KGNN_BERT_14rest"
```

## 📊 Results Table Template

After running experiments, create a results table:

| Model | Embedding | Dataset | Accuracy | F1 | Std Dev | Notes |
|-------|-----------|---------|----------|----|---------|----|
| KGNN | GloVe | 14semeval_laptop | ? | ? | ? | 5 runs |
| KGNN | GloVe | 14semeval_rest | ? | ? | ? | 5 runs |
| KGNN | BERT | 14semeval_rest | ? | ? | ? | 5 runs |
| ASGCN | GloVe | 14semeval_rest | ? | ? | ? | Baseline |

## ⚠️ Important Notes

1. **Multiple Runs**: For statistical significance, use `-Runs 5`. This modifies `main_total.py` automatically.

2. **Environment**: Always activate `kgan` conda environment before running:
   ```powershell
   conda activate kgan
   ```

3. **GPU Memory**: If you encounter OOM errors, reduce batch size:
   - Laptop datasets: `-bs 16` instead of `-bs 32`
   - Rest datasets: `-bs 32` instead of `-bs 64`

4. **Interrupted Training**: Use `-SkipExisting` to resume from where you left off.

5. **Time Estimation**:
   - Single run: ~20-30 minutes per experiment
   - 5 runs: ~2-3 hours per experiment
   - Full Phase 1 (5 runs): ~15-25 hours
   - Full Phase 2 (5 runs): ~10-15 hours

## 🐛 Troubleshooting

### Error: "No module named 'torch'"
**Solution**: Activate conda environment: `conda activate kgan`

### Error: "CUDA out of memory"
**Solution**: Reduce batch size in the script or command

### Error: "File not found" for embeddings
**Solution**: Check that all embedding files are in `./embeddings/` directory

### Script modifies main_total.py
**Solution**: The script automatically modifies line 522 for multiple runs. You can revert manually if needed.

## 📝 Next Steps

1. Run Phase 1 experiments (Core KGNN)
2. Collect and analyze results
3. Run Phase 2 if time permits (Baseline comparison)
4. Create results table for paper
5. Generate visualizations (accuracy/F1 comparisons)

