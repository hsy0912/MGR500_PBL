# MGR500_PBL

## 1. 연구 주제
적응 진화를 수행한 Methylorubrum extorquens AM1 균주의
전장 유전체 재분석을 통한 적응 관련 변이 후보 탐색

## 2. 분석 대상 및 데이터 출처
- Parental WT 및 적응 진화 균주 5종 (Am01-Am05)
- NCBI BioProject: PRJNA1304672
- Reference genome: GCF_000022685.1
- https://doi.org/10.1186/s13036-025-00557-1

## 3. 분석 환경
- Cloud: KakaoCloud
- Instance: m2a.xlarge
- OS: Ubuntu 24.04 LTS
- CPU: 4 vCPU
- RAM: 16 GiB
- Storage: 100 GiB → 300 GiB

## 4. 분석 프로그램
| Tool | Version |
|---|---|
| Conda | 26.10.0 |
| SRA Toolkit | 3.4.1 |
| fastp | 1.4.0 |
| breseq | 0.40.2 |
| gdtools | 0.40.2 |
| Bowtie2 | 2.5.5 |
| R | 4.5.3 |

## 5. 분석 파이프라인
1. SRA Toolkit을 이용한 WGS 데이터 다운로드 및 FASTQ 변환
2. fastp를 이용한 데이터 품질 확인 및 전처리
3. breseq를 이용한 read mapping 및 변이 검출
4. gdtools SUBTRACT를 이용한 WT 공통 변이 제거
5. gdtools COMPARE를 이용한 균주 간 변이 비교
6. 선행 연구 결과와 비교

## 6. 주요 분석 결과
- WT 공통 변이 11개 제거
- 중복된 변이를 제외한 총 26개의 변이 후보 확인
- metY, kefB 및 intergenic region의 주요 변이 확인

## 7. 생성형 AI 활용
ChatGPT를 분석 코드 초안 작성, 오류 해결에 활용하였다.

## 8. 분석 재현 방법

기존 scripts 폴더에는 실제 분석 과정에서 사용한 스크립트를
보존하였다. 아래 명령어는 수동으로 수행한 단계를 포함하여
전체 분석을 처음부터 수행할 수 있도록 정리한 것이다.

### 8-1. 분석 환경 구축

```bash
conda env create -n pbl -f environment.yml
conda activate pbl

mkdir -p sra raw tmp trimmed breseq logs results/comparison
```

### 8-2. WGS 데이터 다운로드, 전처리 및 변이 검출

```bash
set -euo pipefail

while IFS=$'\t' read -r sample srr <&3; do

    prefetch "$srr" -O "$(pwd)/sra"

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

    breseq -j 4 \
        -r reference/AM1_reference_fixed.gbk \
        -o "breseq/${sample}" \
        "trimmed/${sample}_1.fastq.gz" \
        "trimmed/${sample}_2.fastq.gz"

    test -s "breseq/${sample}/output/output.gd"

    rm -f "raw/${srr}_1.fastq" "raw/${srr}_2.fastq"

done 3< samples.tsv
```

### 8-3. WT 공통 변이 제거

```bash
for sample in Am01 Am02 Am03 Am04 Am05; do
    gdtools SUBTRACT \
        -o "results/comparison/${sample}_vs_WT.gd" \
        "breseq/${sample}/output/output.gd" \
        breseq/WT/output/output.gd
done
```

### 8-4. 적응 진화 균주 간 변이 비교

```bash
gdtools COMPARE \
    -r reference/AM1_reference_fixed.gbk \
    -f HTML \
    -o results/comparison/ALE_mutation_comparison.html \
    results/comparison/Am*_vs_WT.gd

gdtools COMPARE \
    -r reference/AM1_reference_fixed.gbk \
    -f TSV \
    -o results/comparison/ALE_mutation_comparison.tsv \
    results/comparison/Am*_vs_WT.gd
```

### 실행 시 참고 사항

- Linux 환경에서 저장소의 최상위 폴더를 기준으로 실행한다.
- 분석에는 충분한 저장 공간이 필요하다.
- 기존 결과를 보존하기 위해 별도의 작업 디렉터리에서 실행한다.
- 위 명령어는 기존 분석 기록을 기반으로 재구성하였으며,
  전체 파이프라인을 다시 실행하여 검증하지는 않았다.
