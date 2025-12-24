# Next Steps - KGAN Setup Checklist

## ✅ Completed Steps
- [x] Created conda environment (kgan)
- [x] Installed PyTorch 1.7.0
- [x] Installed Python dependencies from requirements.txt
- [x] Fixed urllib3 compatibility
- [x] Installed safetensors

## 🔄 Remaining Steps

### 1. Complete spaCy Installation
**Status**: Model download timed out (~828 MB)

**Option A - Manual Download (Recommended)**:
```powershell
# 1. Download manually from browser:
# https://github.com/explosion/spacy-models/releases/download/en_core_web_lg-2.2.0/en_core_web_lg-2.2.0.tar.gz

# 2. Install from downloaded file:
python -m pip install C:\path\to\en_core_web_lg-2.2.0.tar.gz
```

**Option B - Retry with Increased Timeout**:
```powershell
python -m pip install --default-timeout=1000 spacy
python -m spacy download en_core_web_lg
```

**Option C - Use Conda**:
```powershell
conda install -c conda-forge spacy-model-en_core_web_lg
```

### 2. Download BERT Model
**IMPORTANT**: The code expects `bert-base-uncased/` folder in the **project root directory**:
```
C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN\bert-base-uncased\
```

**Option A - Manual Download (Recommended)**:
1. Go to: https://huggingface.co/bert-base-uncased/tree/main
2. Download these files:
   - `config.json`
   - `pytorch_model.bin` (or `model.safetensors`)
   - `vocab.txt`
3. Create folder `bert-base-uncased/` in your project root:
   ```powershell
   mkdir bert-base-uncased
   ```
4. Place all downloaded files in `C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN\bert-base-uncased\`

**Option B - Download and Copy from Cache**:
```powershell
# This downloads to cache first
python -c "from pytorch_pretrained_bert import BertModel, BertTokenizer; BertModel.from_pretrained('bert-base-uncased'); BertTokenizer.from_pretrained('bert-base-uncased')"

# Then find the cache location (usually in your user directory)
# Look in: C:\Users\admin\.pytorch_pretrained_bert\ or similar
# Copy the bert-base-uncased folder to your project root
```

**Note**: `pytorch_pretrained_bert` downloads to a cache directory by default, NOT your project folder. You need to manually copy it or download directly to the project folder.

### 3. Download Knowledge Graph Embeddings
Required for KGNN model to work.

1. Go to: https://drive.google.com/drive/folders/1JFh16NNac5KUHOy4Hd3GKLH6_hghhbHC?usp=sharing
2. Download the graph embedding files (`.pkl` files)
3. Place them in `./embeddings/` directory
4. Files should match pattern: `*_graph_*.pkl`

### 4. Verify Installation
Run these commands to verify everything is set up:

```powershell
# Test PyTorch
python -c "import torch; print(f'PyTorch: {torch.__version__}'); print(f'CUDA: {torch.cuda.is_available()}')"

# Test NumPy
python -c "import numpy; print(f'NumPy: {numpy.__version__}')"

# Test spaCy
python -c "import spacy; nlp = spacy.load('en_core_web_lg'); print('spaCy OK')"

# Test BERT
python -c "from pytorch_pretrained_bert import BertModel; print('BERT OK')"

# Test transformers
python -c "from transformers import RobertaModel; print('Transformers OK')"
```

### 5. Verify Directory Structure
Ensure your project has this structure:

```
KGAN/
├── dataset/              ✅ (should exist)
│   ├── 14semeval_laptop/
│   ├── 14semeval_rest/
│   ├── 15semeval_rest/
│   ├── 16semeval_rest/
│   └── Twitter/
├── dataset_npy/          ✅ (should exist)
├── embeddings/           ⚠️ (needs graph embeddings)
│   ├── *_840B.pkl        ✅ (should exist)
│   └── *_graph_*.pkl     ❌ (download from Google Drive)
├── bert-base-uncased/    ❌ (create and add BERT files)
│   ├── config.json
│   ├── pytorch_model.bin
│   └── vocab.txt
└── model_weight/         ✅ (should exist)
```

### 6. Test Run
Once everything is set up, try a quick test:

```powershell
# Quick test with existing model weights (if available)
python -m main_total -ds_name 14semeval_rest -bs 64 -model KGNN -dim_w 300 -dim_k 200 -is_test 1
```

Or start training:

```powershell
# Training example (GloVe-based)
python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0
```

## Priority Order

1. **High Priority** (Required to run):
   - ✅ Dependencies installed
   - ⚠️ spaCy model (needed for RGAT model)
   - ❌ BERT model (needed for BERT-based training)
   - ❌ Knowledge graph embeddings (needed for KGNN)

2. **Medium Priority** (Optional):
   - RoBERTa model (only if using RoBERTa experiments)

3. **Low Priority** (Nice to have):
   - Pre-trained model weights (for quick testing)

## Quick Start Commands

Once everything is downloaded, you can start with:

```powershell
# Verify installation
python -c "import torch, numpy, spacy; print('All core packages OK')"

# Test with a small dataset
python -m main_total -ds_name 14semeval_rest -bs 32 -n_epoch 1 -model KGNN -dim_w 300 -dim_k 200 -is_test 0 -is_bert 0
```

## Need Help?

- Check `SETUP.md` for detailed troubleshooting
- Check `readme.md` for original project documentation
- Verify all file paths match the expected structure

