#!/bin/bash
set -euo pipefail
cd "$HOME/PBL"

while IFS=$'\t' read -r sample srr; do

    if [[ "$sample" == "WT" ]]; then
        continue
    fi

    if [[ -f "results/${sample}.done" ]]; then
        echo "Skipping completed sample: $sample"
        continue
    fi

    echo "[$(date)] START $sample ($srr)"

    prefetch "$srr" -O "$HOME/PBL/sra"

    sra_file=$(find "$HOME/PBL/sra" -type f -name "${srr}.sra" -print -quit)

    if [[ ! -s "$sra_file" ]]; then
        echo "ERROR: SRA file not found"
        exit 1
    fi

    fasterq-dump "$sra_file" \
        --split-files -e 4 \
        -O raw -t tmp -p

    fastp \
        -i "raw/${srr}_1.fastq" \
        -I "raw/${srr}_2.fastq" \
        -o "trimmed/${sample}_1.fastq.gz" \
        -O "trimmed/${sample}_2.fastq.gz" \
        -w 4 \
        -h "results/${sample}_fastp.html" \
        -j "results/${sample}_fastp.json"

    { time breseq -j 4 \
        -r reference/AM1_reference_fixed.gbk \
        -o "breseq/${sample}" \
        "trimmed/${sample}_1.fastq.gz" \
        "trimmed/${sample}_2.fastq.gz"; } \
        2>&1 | tee "logs/${sample}_breseq.log"

    test -s "breseq/${sample}/output/output.gd"

    touch "results/${sample}.done"

    rm -f "raw/${srr}_1.fastq"
    rm -f "raw/${srr}_2.fastq"

    echo "[$(date)] COMPLETED $sample"

    df -h /

done < samples.tsv

echo "[$(date)] ALL SAMPLES COMPLETED"
