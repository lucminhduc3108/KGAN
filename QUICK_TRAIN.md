# Quick Training Guide (5 Epochs, <1 Hour)

## Adjusted Training Command

For a quick training run (5 epochs, approximately 30-60 minutes):

```powershell
python -m main_total -ds_name 14semeval_rest -bs 64 -learning_rate 0.001 -dropout_rate 0.5 -n_epoch 5 -model KGNN -dim_w 300 -dim_k 200 -kge distmult -gcn 0 -is_test 0 -is_bert 0
```

## Time Estimate

- **First run**: ~5-15 minutes (generates dataset_npy files if needed)
- **Per epoch**: ~2-5 minutes
- **5 epochs × 5 runs** = 25 total training epochs
- **Total time**: ~30-60 minutes (depending on GPU speed)

## Note

The code runs **5 times** by default (5-fold validation). If you want even faster training, you can modify the code to run fewer times, or just let it run once.

## Alternative: Single Run (Even Faster)

If you want just one run instead of 5, you can modify `main_total.py` line 491:
- Change `for i in range(5):` to `for i in range(1):`
- This will reduce total time to ~10-15 minutes

## Monitor Progress

The training will show:
- Loss, accuracy, and F1 score during training
- Test results after each epoch
- Best model will be saved automatically

