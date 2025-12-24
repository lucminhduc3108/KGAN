# KGAN Experiments - Quick Reference

## 🚀 Quick Start

```powershell
# 1. Activate environment
conda activate kgan

# 2. Run all Phase 1 experiments (recommended for paper)
.\run_all_experiments.ps1 -Phase 1 -Runs 5

# 3. Collect results
.\collect_results.ps1
```

## 📝 Scripts Overview

### 1. `run_all_experiments.ps1` - Main Training Script
Runs comprehensive experiments in phases.

**Usage**:
```powershell
# Run all phases
.\run_all_experiments.ps1

# Run specific phase
.\run_all_experiments.ps1 -Phase 1
.\run_all_experiments.ps1 -Phase 2
.\run_all_experiments.ps1 -Phase 3

# With 5 runs for statistical significance
.\run_all_experiments.ps1 -Phase 1 -Runs 5

# Skip existing results
.\run_all_experiments.ps1 -Phase all -SkipExisting
```

### 2. `run_single_experiment.ps1` - Single Experiment Runner
Run one experiment with custom parameters.

**Usage**:
```powershell
# Basic usage
.\run_single_experiment.ps1 -Dataset 14semeval_rest -Model KGNN -Embedding GloVe

# With custom parameters
.\run_single_experiment.ps1 -Dataset 14semeval_rest -Model KGNN -Embedding BERT -BatchSize 32 -Epochs 20
```

### 3. `collect_results.ps1` - Results Collector
Collects and summarizes training results.

**Usage**:
```powershell
.\collect_results.ps1
```

## 📊 Recommended Training Plan for Paper

### Week 1: Core Experiments (Phase 1)
```powershell
# Day 1-2: KGNN-GloVe on all datasets (5 runs each)
.\run_all_experiments.ps1 -Phase 1 -Runs 5

# This will train:
# - KGNN-GloVe on 5 datasets (14laptop, 14rest, 15rest, 16rest, Twitter)
# - KGNN-BERT on 2 main datasets (14laptop, 14rest)
```

### Week 2: Baseline Comparison (Phase 2)
```powershell
# Day 1-2: Baseline models (5 runs each)
.\run_all_experiments.ps1 -Phase 2 -Runs 5

# This will train:
# - ASGCN (GloVe + BERT)
# - ATAE_LSTM, GCAE, IAN (GloVe)
```

## 📈 Expected Results

After running Phase 1 with 5 runs, you should have:

| Model | Embedding | Dataset | Expected Accuracy | Expected F1 |
|-------|-----------|---------|-------------------|-------------|
| KGNN | GloVe | 14semeval_laptop | ~78-79% | ~75-76% |
| KGNN | GloVe | 14semeval_rest | ~84-85% | ~77-78% |
| KGNN | GloVe | 15semeval_rest | ~80-82% | ~72-74% |
| KGNN | GloVe | 16semeval_rest | ~82-84% | ~75-77% |
| KGNN | GloVe | Twitter | ~70-75% | ~65-70% |
| KGNN | BERT | 14semeval_rest | ~85-87% | ~78-80% |
| KGNN | BERT | 14semeval_laptop | ~79-81% | ~76-78% |

## ⏱️ Time Estimates

- **Single run**: ~20-30 minutes per experiment
- **5 runs**: ~2-3 hours per experiment
- **Phase 1 (7 experiments × 5 runs)**: ~15-25 hours
- **Phase 2 (5 experiments × 5 runs)**: ~10-15 hours
- **Total (all phases)**: ~25-40 hours

## 💡 Tips

1. **Start with Phase 1 only** - This gives you the core results for the paper
2. **Use 5 runs** - Important for statistical significance in academic papers
3. **Run overnight** - Long experiments can run unattended
4. **Check logs regularly** - Monitor progress and catch errors early
5. **Save frequently** - Model weights are saved automatically

## 🐛 Common Issues

### Out of Memory
Reduce batch size:
```powershell
.\run_single_experiment.ps1 -Dataset 14semeval_rest -Model KGNN -Embedding BERT -BatchSize 32
```

### Missing Embeddings
Check that all embedding files exist in `./embeddings/`:
- `*_840B.pkl` (GloVe embeddings)
- `*_graph_*.pkl` (Knowledge graph embeddings)

### Environment Not Activated
Always activate conda environment:
```powershell
conda activate kgan
```

## 📁 Output Files

All results are saved in `experiment_results/`:
- Model weights: `*.pth` files
- Training logs: `*.log` files
- Results summary: `results_summary_*.csv` (after running collect_results.ps1)

## 📚 More Information

See `EXPERIMENT_GUIDE.md` for detailed documentation.

