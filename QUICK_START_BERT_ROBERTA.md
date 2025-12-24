# Quick Start: Train BERT + RoBERTa

## 🚀 Cách sử dụng

### Bước 1: Kích hoạt môi trường
```powershell
conda activate kgan
```

### Bước 2: Chạy script
```powershell
# Chạy với 10 epochs (mặc định)
.\train_bert_roberta.ps1

# Hoặc chỉ định số epochs khác
.\train_bert_roberta.ps1 -Epochs 10
```

## 📊 Script sẽ train

1. **KGNN-BERT-14semeval_rest** (~25-40 phút)
2. **KGNN-RoBERTa-14semeval_rest** (~25-40 phút)
3. **KGNN-BERT-14semeval_laptop** (~25-40 phút)
4. **KGNN-RoBERTa-14semeval_laptop** (~25-40 phút)

**Tổng thời gian**: ~1.5-3 giờ (với 10 epochs)

## 📁 Kết quả

Sau khi chạy xong, kết quả sẽ được lưu trong:
- `experiment_results/KGNN_BERT_14rest/`
- `experiment_results/KGNN_RoBERTa_14rest/`
- `experiment_results/KGNN_BERT_14laptop/`
- `experiment_results/KGNN_RoBERTa_14laptop/`

Mỗi thư mục chứa:
- Model weights: `KGNN_*_time0_bert.pth` hoặc `KGNN_*_time0.pth`
- Training logs: `*.log` files

## 📈 Thu thập kết quả

Sau khi training xong, chạy:
```powershell
.\collect_results.ps1
```

## ⚠️ Lưu ý

1. **Đảm bảo có BERT và RoBERTa models**:
   - BERT: `./bert-base-uncased/` (đã có)
   - RoBERTa: `./roberta-base/` (cần download nếu chưa có)

2. **GPU**: Script cần GPU để chạy hiệu quả

3. **Thời gian**: Mỗi experiment mất ~25-40 phút với 10 epochs

## 🔍 Kiểm tra tiến độ

Script sẽ hiển thị:
- Tên experiment đang chạy
- Thời gian đã chạy
- Kết quả sau mỗi experiment

## 📝 Kết quả mong đợi

Sau khi hoàn thành, bạn sẽ có thể so sánh:
- **BERT vs RoBERTa** trên dataset 14semeval_rest
- **BERT vs RoBERTa** trên dataset 14semeval_laptop
- Performance metrics (Accuracy, F1) cho mỗi model

