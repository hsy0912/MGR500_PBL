#!/bin/bash
set -euo pipefail
cd "$HOME/PBL"

mkdir -p results/comparison

for sample in Am01 Am02 Am03 Am04 Am05; do
    echo "[$(date)] Subtracting WT mutations from $sample"

    gdtools SUBTRACT \
        -o "results/comparison/${sample}_vs_WT.gd" \
        "breseq/${sample}/output/output.gd" \
        breseq/WT/output/output.gd

    test -s "results/comparison/${sample}_vs_WT.gd"

    echo "COMPLETED $sample"
done

echo "ALL WT SUBTRACTIONS COMPLETED"
