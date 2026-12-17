#!/bin/bash
set -euo pipefail
cd "$HOME/PBL"

while IFS=$'\t' read -r sample srr; do
    echo "[$(date)] Downloading $sample ($srr)"

    urls=$(awk -F '\t' -v id="$srr" '$1==id {print $5}' results/ena_metadata.tsv)
    IFS=';' read -r url1 url2 <<< "$urls"

    wget -c --tries=5 -O "raw/${sample}_1.fastq.gz" "https://${url1}"
    wget -c --tries=5 -O "raw/${sample}_2.fastq.gz" "https://${url2}"

    echo "[$(date)] Completed $sample"
done < samples.tsv

echo "[$(date)] All downloads completed"
