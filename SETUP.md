# Environment Setup Guide for KGAN

This guide will help you set up the environment to run the KGAN (Knowledge Graph Augmented Network) project.

## Prerequisites

- **Python**: 3.7 (required)
- **CUDA**: 11.0 (for GPU support)
- **cuDNN**: v8.0.4
- **GPU**: NVIDIA GPU with CUDA support (recommended)

## Step-by-Step Setup

### 1. Create a Virtual Environment (Recommended)

```bash
# Using conda (recommended for easier CUDA management)
conda create -n kgan python=3.7
conda activate kgan

# OR using venv
python3.7 -m venv kgan_env
# On Windows:
kgan_env\Scripts\activate
# On Linux/Mac:
source kgan_env/bin/activate
```

### 2. Install PyTorch with CUDA Support

```bash
# For CUDA 11.0 (as specified in the project)
conda install pytorch==1.7.0 torchvision==0.8.0 cudatoolkit=11.0 -c pytorch

# OR using pip (if conda doesn't work)
pip install torch==1.7.0+cu110 torchvision==0.8.0+cu110 -f https://download.pytorch.org/whl/torch_stable.html
```

**Note**: If you have a different CUDA version, adjust accordingly. For CPU-only installation:
```bash
pip install torch==1.7.0 torchvision==0.8.0
```

### 3. Install Python Dependencies

**Important**: Install build tools first to avoid compatibility issues:

```bash
# Step 1: Upgrade pip and install build tools first
# Note: On Windows/conda, use python -m pip instead of pip directly
python -m pip install --upgrade pip setuptools wheel
python -m pip install "cython<3.0"  # Python 3.7 compatible version

# Step 2: Install from requirements.txt (spacy is excluded - see Step 3)
# First, fix urllib3 compatibility issue
python -m pip install "urllib3<2.0"

# Then install requirements
python -m pip install -r requirements.txt

# If safetensors fails, install an older compatible version:
# python -m pip install "safetensors<0.4.0" --no-build-isolation

# Step 3: Install spacy and dependencies (use conda or pre-built wheels)
# Option A: Using conda (RECOMMENDED - avoids build issues)
conda install -c conda-forge spacy=2.2.0

# Option B: Using pip with pre-built wheels (if conda doesn't work)
# Install murmurhash first with a pre-built wheel
python -m pip install --only-binary :all: murmurhash
python -m pip install spacy==2.2.0 --no-build-isolation

# If Option B fails, try installing spacy dependencies individually:
# python -m pip install --only-binary :all: murmurhash cymem preshed
# python -m pip install spacy==2.2.0

# Step 4: Install spacy English model (LARGE model required for RGAT)
# The model is ~828 MB, so download may timeout. Try these options:

# Option A: Increase timeout and retry
python -m pip install --default-timeout=1000 spacy
python -m spacy download en_core_web_lg

# Option B: Use conda to install the model (if available)
# conda install -c conda-forge spacy-model-en_core_web_lg

# Option C: Manual download (if timeout persists)
# 1. Download from: https://github.com/explosion/spacy-models/releases/download/en_core_web_lg-2.2.0/en_core_web_lg-2.2.0.tar.gz
# 2. Extract and install: python -m pip install /path/to/en_core_web_lg-2.2.0.tar.gz
```

**Windows/Conda Note**: When using conda environments on Windows, always use `python -m pip` instead of `pip` directly to avoid permission/modification errors.

**Important**: Spacy installation often fails on Python 3.7 due to build dependencies. Use conda to install spacy if possible, as it provides pre-built binaries.

### 4. Download Required Embeddings and Models

#### GloVe Embeddings
Download **GloVe.840B.300d** embeddings and place them in the `./embeddings/` directory:
- Download from: https://nlp.stanford.edu/projects/glove/
- File: `glove.840B.300d.txt`
- The code expects processed `.pkl` files, which should already be in `./embeddings/`

#### BERT Models
Download the following BERT models:

1. **bert-base-uncased**:
   ```python
   # The code uses pytorch_pretrained_bert, not transformers
   # Download using Python script:
   from pytorch_pretrained_bert import BertModel, BertTokenizer
   
   # This will download and cache the model
   model = BertModel.from_pretrained('bert-base-uncased')
   tokenizer = BertTokenizer.from_pretrained('bert-base-uncased')
   
   # OR manually download from HuggingFace and extract to ./bert-base-uncased/
   # Required files:
   # - config.json
   # - pytorch_model.bin (or model.safetensors)
   # - vocab.txt
   # Download from: https://huggingface.co/bert-base-uncased/tree/main
   ```
   
   **Important**: The code expects the model in `./bert-base-uncased/` directory with `vocab.txt` file.

2. **roberta-base** (optional, for RoBERTa experiments):
   ```python
   # RoBERTa uses transformers library
   from transformers import RobertaModel, RobertaTokenizer
   
   # This will download and cache the model
   model = RobertaModel.from_pretrained('roberta-base')
   tokenizer = RobertaTokenizer.from_pretrained('roberta-base')
   
   # OR manually download from HuggingFace
   # https://huggingface.co/roberta-base
   # Place in ./roberta-base/ directory
   ```

#### Knowledge Graph Embeddings
Download knowledge graph embeddings from the [Google Drive link](https://drive.google.com/drive/folders/1JFh16NNac5KUHOy4Hd3GKLH6_hghhbHC?usp=sharing) mentioned in the README and place them in the `./embeddings/` directory.

### 5. Verify Installation

Test your installation:

```bash
python -c "import torch; print(f'PyTorch version: {torch.__version__}'); print(f'CUDA available: {torch.cuda.is_available()}')"
python -c "import numpy; print(f'NumPy version: {numpy.__version__}')"
python -c "import spacy; nlp = spacy.load('en_core_web_lg'); print('spaCy model loaded successfully')"
```

### 6. Directory Structure

Ensure your directory structure looks like this:

```
KGAN/
├── dataset/              # Raw datasets
│   ├── 14semeval_laptop/
│   ├── 14semeval_rest/
│   ├── 15semeval_rest/
│   ├── 16semeval_rest/
│   └── Twitter/
├── dataset_npy/          # Processed datasets
├── embeddings/           # Word and graph embeddings (.pkl files)
│   ├── *_840B.pkl
│   └── *_graph_*.pkl
├── bert-base-uncased/    # BERT model files
├── roberta-base/         # RoBERTa model files (optional)
├── model_weight/         # Model checkpoints
└── ...
```

## Running the Code

### Training Example (GloVe-based)

```bash
python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 20 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0
```

### Training Example (BERT-based)

```bash
python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.00003 -n_epoch 20 -model KGNN -dim_w 768 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 1
```

### Testing Example

```bash
python -m main_total -ds_name 14semeval_rest -bs 64 -model KGNN -dim_w 300 -dim_k 200 -is_test 1
```

## Troubleshooting

### Common Issues

1. **Cython build errors with murmurhash/spacy** (ERROR: No matching distribution found for cython>=3.1):
   - **Root cause**: `murmurhash` (spacy dependency) tries to build from source and requires cython>=3.1, which isn't available for Python 3.7
   - **Solution 1 (RECOMMENDED)**: Use conda to install spacy: `conda install -c conda-forge spacy=2.2.0`
   - **Solution 2**: Install pre-built wheels: 
     ```powershell
     python -m pip install --only-binary :all: murmurhash
     python -m pip install spacy==2.2.0 --no-build-isolation
     ```
   - **Solution 3**: Install compatible cython first: `python -m pip install "cython<3.0"` then try again
   - Make sure you're using Python 3.7

2. **pip upgrade/modification errors on Windows**:
   - Error: "To modify pip, please run the following command"
   - Solution: Always use `python -m pip` instead of `pip` directly on Windows/conda environments

3. **CUDA out of memory**: Reduce batch size (`-bs` parameter)

4. **Module not found errors**: Ensure all dependencies are installed and virtual environment is activated

5. **spaCy model errors**: Run `python -m spacy download en_core_web_lg` (note: the code uses the large model, not the small one)

6. **BERT model not found**: Ensure BERT models are downloaded to the correct directory

7. **Version conflicts**: Use Python 3.7 exactly as specified

8. **safetensors build errors** (ERROR: Could not find a version that satisfies the requirement puccinialin):
   - Solution: Install older safetensors version: `python -m pip install "safetensors<0.4.0" --no-build-isolation`
   - Or skip safetensors if not critical: `python -m pip install transformers --no-deps` then install dependencies manually

9. **urllib3 ImportError** (urllib3 v2 only supports OpenSSL 1.1.1+):
   - Solution: Downgrade urllib3: `python -m pip install "urllib3<2.0"`
   - This is required for Python 3.7 which uses OpenSSL 1.1.0

10. **spaCy model download timeout** (Read timed out downloading en_core_web_lg):
   - **Solution 1**: Increase pip timeout: `python -m pip install --default-timeout=1000 spacy` then retry download
   - **Solution 2**: Download manually from https://github.com/explosion/spacy-models/releases/download/en_core_web_lg-2.2.0/en_core_web_lg-2.2.0.tar.gz
   - **Solution 3**: Use a download manager or browser to download, then install: `python -m pip install en_core_web_lg-2.2.0.tar.gz`
   - **Solution 4**: Try downloading at a different time (network congestion)
   - **Note**: The model is ~828 MB, so ensure stable internet connection

11. **pip install fails with build errors**: Try installing packages one by one, or use conda instead of pip for problematic packages

### Windows-Specific Notes

- Use PowerShell or Command Prompt for running commands
- Path separators in the code use forward slashes, which should work on Windows
- If you encounter path issues, check the hardcoded paths in `utils.py` and `main_total.py`

### Important Code Notes

- **Hardcoded path warning**: In `main_total.py` line 415, there's a hardcoded path for BERT model in the `inference()` function. If you use that function, you may need to update it to `r'./bert-base-uncased'` to match your local setup.
- The code expects BERT models to be in `./bert-base-uncased/` directory (relative to project root)

## Additional Resources

- Original paper: [IEEE TKDE 2023](https://ieeexplore.ieee.org/document/10056277)
- Knowledge graph embeddings: [Google Drive](https://drive.google.com/drive/folders/1JFh16NNac5KUHOy4Hd3GKLH6_hghhbHC?usp=sharing)
- BERT models: [HuggingFace](https://huggingface.co/bert-base-uncased)

## Support

For issues related to the codebase, refer to the original repository or the paper authors.

