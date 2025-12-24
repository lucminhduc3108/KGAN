# Required Files to Download from Google Drive

## Missing Files

Based on the error, you need to download these files from the Google Drive link and place them in the `embeddings/` folder:

### Required `.txt` Files (for generating .pkl files):

1. **`entity_embeddings_distmult_200.txt`** (174.6 MB) ⚠️ **REQUIRED NOW**
   - This is the file causing the current error
   - Place in: `C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN\embeddings\`

2. **`entity_embeddings_analogy_400.txt`** (350.1 MB) - Optional (only if using analogy KGE)
   - Needed if you use `-kge analogy`

3. **`entity_embeddings_complex_200.txt`** (176.2 MB) - Optional (only if using complex KGE)
   - Needed if you use `-kge complex`

4. **`entity_embeddings_transe_300.txt`** (247.2 MB) - Optional (only if using transe KGE)
   - Needed if you use `-kge transe`

### Already Have (from your image):
- ✅ `14semeval_laptop_graph_analogy.pkl` (5.6 MB)
- ✅ `14semeval_rest_graph_dismult.pkl` (3.5 MB) - Note: filename has "dismult" not "distmult"

## Quick Fix

**For your current test command** (`-kge distmult`), you only need:

1. Download: `entity_embeddings_distmult_200.txt` (174.6 MB)
2. Place it in: `C:\Users\admin\Desktop\ABSA2025\kgan101\KGAN\embeddings\`

## Note on Filename Mismatch

You have `14semeval_rest_graph_dismult.pkl` but the code expects `14semeval_rest_graph_distmult.pkl`. 

**Solution**: Either:
- Rename the file: `14semeval_rest_graph_dismult.pkl` → `14semeval_rest_graph_distmult.pkl`
- OR the code will regenerate it from the `.txt` file once you download it

## After Downloading

Once you place `entity_embeddings_distmult_200.txt` in the `embeddings/` folder, the code will:
1. Read the `.txt` file
2. Generate `14semeval_rest_graph_distmult.pkl` automatically
3. Use the `.pkl` file for faster loading in future runs

## File Structure After Download

```
embeddings/
├── entity_embeddings_distmult_200.txt  ← Download this (174.6 MB)
├── 14semeval_rest_840B.pkl             ✅ Already have
├── 14semeval_rest_graph_distmult.pkl   ← Will be auto-generated
└── ... (other files)
```

