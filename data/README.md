# ClaimCheck — Data Directory

## Frozen files (do not edit)
- `atomberg_demo.csv` — canonical demo dataset for Atomberg Renesa+.
  This is the source of the M1→M18 noise decay curve. Do not modify.

## Naming convention for new files
Use your name prefix: `atomberg_cleaned_<yourname>.csv`
Never overwrite another person's file.

## What goes here
- Raw scraped review CSVs (gitignored if >1MB)
- Cleaned/processed CSVs for model input
- Seed datasets for testing

## What does NOT go here
- Model weights (.bin, .pt, .safetensors) — store locally or use HuggingFace Hub
- API keys or credentials — use .env
