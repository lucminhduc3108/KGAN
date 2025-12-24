#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Download BERT model files directly to project directory
"""
import os
import requests
from pathlib import Path
from tqdm import tqdm

# Project root directory
project_root = Path(__file__).parent.absolute()
bert_dir = project_root / "bert-base-uncased"
bert_dir.mkdir(exist_ok=True)

print("=" * 60)
print("Downloading BERT model files...")
print("=" * 60)
print(f"Target directory: {bert_dir}\n")

# URLs for BERT base uncased files
files_to_download = {
    'vocab.txt': 'https://huggingface.co/bert-base-uncased/resolve/main/vocab.txt',
    'config.json': 'https://huggingface.co/bert-base-uncased/resolve/main/config.json',
    'pytorch_model.bin': 'https://huggingface.co/bert-base-uncased/resolve/main/pytorch_model.bin'
}

def download_file(url, filepath):
    """Download a file with progress bar"""
    response = requests.get(url, stream=True)
    total_size = int(response.headers.get('content-length', 0))
    
    with open(filepath, 'wb') as f, tqdm(
        desc=filepath.name,
        total=total_size,
        unit='B',
        unit_scale=True,
        unit_divisor=1024,
    ) as bar:
        for chunk in response.iter_content(chunk_size=8192):
            if chunk:
                f.write(chunk)
                bar.update(len(chunk))

# Download each file
for filename, url in files_to_download.items():
    filepath = bert_dir / filename
    if filepath.exists():
        print(f"✓ {filename} already exists, skipping...")
    else:
        print(f"Downloading {filename}...")
        try:
            download_file(url, filepath)
            print(f"✓ {filename} downloaded successfully\n")
        except Exception as e:
            print(f"✗ Error downloading {filename}: {e}")
            print(f"  Please download manually from: {url}")

print("=" * 60)
print("Verification:")
print("=" * 60)
all_files = ['vocab.txt', 'config.json', 'pytorch_model.bin']
missing = []
for filename in all_files:
    filepath = bert_dir / filename
    if filepath.exists():
        size_mb = filepath.stat().st_size / (1024 * 1024)
        print(f"✓ {filename} ({size_mb:.2f} MB)")
    else:
        print(f"✗ {filename} - MISSING")
        missing.append(filename)

if missing:
    print(f"\n⚠ Missing files: {', '.join(missing)}")
    print("Please download them manually from:")
    print("https://huggingface.co/bert-base-uncased/tree/main")
else:
    print("\n✓ All BERT model files are ready!")
    print(f"Location: {bert_dir}")

