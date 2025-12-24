# BERT Model Setup Guide

## Where the BERT Model Should Be Located

The code expects the BERT model in this **exact location**:

```
C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN\bert-base-uncased\
```

This is the **project root directory**, same level as `main_total.py`, `utils.py`, etc.

## Why This Location?

Looking at the code:
- `utils.py` line 10: `BertTokenizer.from_pretrained(r'./bert-base-uncased/vocab.txt')`
- `main_total.py` line 205: `BertModel.from_pretrained(r'./bert-base-uncased')`

The `./` means "current directory" (project root), not a cache directory.

## Setup Methods

### Method 1: Manual Download (Easiest)

1. **Create the folder**:
   ```powershell
   cd C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN
   mkdir bert-base-uncased
   ```

2. **Download files from HuggingFace**:
   - Go to: https://huggingface.co/bert-base-uncased/tree/main
   - Download these 3 files:
     - `config.json`
     - `pytorch_model.bin` (or `model.safetensors`)
     - `vocab.txt`

3. **Place files in the folder**:
   ```
   KGAN/
   └── bert-base-uncased/
       ├── config.json
       ├── pytorch_model.bin
       └── vocab.txt
   ```

### Method 2: Download via Python and Copy

1. **Download to cache** (this will download to a cache directory):
   ```powershell
   python -c "from pytorch_pretrained_bert import BertModel, BertTokenizer; BertModel.from_pretrained('bert-base-uncased'); BertTokenizer.from_pretrained('bert-base-uncased')"
   ```

2. **Find the cache location**:
   - Usually in: `C:\Users\admin\.pytorch_pretrained_bert\`
   - Or check: `C:\Users\admin\AppData\Local\pytorch_pretrained_bert\`
   - Or run this to find it:
     ```powershell
     python -c "from pytorch_pretrained_bert.file_utils import PYTORCH_PRETRAINED_BERT_CACHE; print(PYTORCH_PRETRAINED_BERT_CACHE)"
     ```

3. **Copy to project root**:
   ```powershell
   # Copy the entire bert-base-uncased folder from cache to project root
   xcopy /E /I "CACHE_PATH\bert-base-uncased" "C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN\bert-base-uncased"
   ```

### Method 3: Use Git LFS (if available)

```powershell
cd C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN
git lfs clone https://huggingface.co/bert-base-uncased bert-base-uncased
```

## Verify Setup

After setup, verify the folder structure:

```powershell
cd C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN
dir bert-base-uncased
```

You should see:
- `config.json`
- `pytorch_model.bin` (or `model.safetensors`)
- `vocab.txt`

## Test It Works

```powershell
python -c "from pytorch_pretrained_bert import BertModel; model = BertModel.from_pretrained(r'./bert-base-uncased'); print('BERT model loaded successfully!')"
```

If you see "BERT model loaded successfully!", you're good to go!

## Troubleshooting

**Error: "No such file or directory: './bert-base-uncased/vocab.txt'"**
- The folder is not in the project root
- Make sure you're running commands from the project root directory
- Check the folder exists: `dir bert-base-uncased`

**Error: "Model not found"**
- The model files are incomplete
- Make sure all 3 files (config.json, pytorch_model.bin, vocab.txt) are present
- Re-download if needed

