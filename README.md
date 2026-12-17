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
