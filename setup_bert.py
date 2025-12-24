#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Script to set up BERT model in project root directory
Run this with: conda activate kgan && python setup_bert.py
"""
import os
import shutil
from pathlib import Path

print("=" * 60)
print("BERT Model Setup Script")
print("=" * 60)

# Project root directory
project_root = Path(__file__).parent.absolute()
bert_dir = project_root / "bert-base-uncased"

print(f"\nProject root: {project_root}")
print(f"Target BERT directory: {bert_dir}")

# Create directory if it doesn't exist
bert_dir.mkdir(exist_ok=True)
print(f"✓ Created directory: {bert_dir}")

print("\n" + "=" * 60)
print("INSTRUCTIONS:")
print("=" * 60)
print("\nThe BERT model was downloaded to cache, but you need to")
print("manually set it up in your project directory.")
print("\nOption 1 - Manual Download (Recommended):")
print("  1. Go to: https://huggingface.co/bert-base-uncased/tree/main")
print("  2. Download these 3 files:")
print("     - config.json")
print("     - pytorch_model.bin")
print("     - vocab.txt")
print(f"  3. Place them in: {bert_dir}")
print("\nOption 2 - Copy from cache:")
print("  The cache is at: C:\\Users\\admin\\.pytorch_pretrained_bert")
print("  But files are stored with hash names, so manual download is easier.")
print("\n" + "=" * 60)

