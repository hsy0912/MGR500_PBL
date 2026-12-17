#!/bin/bash
set -euo pipefail
cd "$HOME/PBL"

while IFS=$'\t' read -r sample srr <&3; do

    if [[ "$sample" == "WT" || -f "results/${sample}.done" ]]; then
        echo "Skipping completed sample: $sample"
        continue
    fi

    echo "[$(date)] START $sample ($srr)"

    available=$(df -BG --output=avail / | tail -1 | tr -dc '0-9')

    if (( available < 150 )); then
        echo "STOP: Available storage below 150 GiB"
        exit 1
    fi

    if [[ "$sample" == "Am02" ]]; then
        echo "Reusing verified Am02 trimmed FASTQ"

        test -s trimmed/Am02_1.fastq.gz
        test -s trimmed/Am02_2.fastq.gz

    else

        prefetch "$srr" -O "$HOME/PBL/sra"

        sra_file=$(find sra -type f -name "${srr}.sra" -print -quit)
        test -s "$sra_file"

        fasterq-dump "$sra_file" \
            --split-files -e 4 -O raw -t tmp -p

        fastp \
            -i "raw/${srr}_1.fastq" \
            -I "raw/${srr}_2.fastq" \
            -o "trimmed/${sample}_1.fastq.gz" \
            -O "trimmed/${sample}_2.fastq.gz" \
            -w 4 \
            -h "results/${sample}_fastp.html" \
            -j "results/${sample}_fastp.json"

        gzip -t "trimmed/${sample}_1.fastq.gz" \
                "trimmed/${sample}_2.fastq.gz"

        rm -f "raw/${srr}_1.fastq" \
              "raw/${srr}_2.fastq"

    fi

    df -h /

    if [[ -e "breseq/${sample}" ]]; then
        echo "STOP: Existing breseq directory requires inspection"
        exit 1
    fi

    { time breseq -j 4 \
        -r reference/AM1_reference_fixed.gbk \
        -o "breseq/${sample}" \
        "trimmed/${sample}_1.fastq.gz" \
        "trimmed/${sample}_2.fastq.gz"; } \
        2>&1 | tee "logs/${sample}_breseq_retry.log"

    test -s "breseq/${sample}/output/output.gd"

    touch "results/${sample}.done"

    echo "[$(date)] COMPLETED $sample"

    df -h /

done 3< samples.tsv

echo "[$(date)] ALL SAMPLES COMPLETED"
