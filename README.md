# 2027 동국대학교 규제정책학과 R 의학통계 교육

강의자료 페이지: https://zarathucorp.github.io/dongguk-regulatory-science-2027

동국대학교 규제정책학과 2027 겨울 R 의학통계 교육(2027년 1월 5일–7일) 강의자료 페이지입니다. 수업 중에는 이 페이지에서 일정과 강의자료를 확인하면 됩니다. 링크가 있는 항목을 누르면 해당 강의자료로 이동합니다.

> 강의자료는 추후 업데이트 예정입니다.

## 수업 전 준비

1. [Posit Cloud](https://posit.cloud)에 가입하거나 개인 노트북에 [R](https://www.r-project.org/)과 [RStudio](https://posit.co/download/rstudio-desktop/)를 설치합니다.
2. Posit Cloud 사용 시: **New Project → New Project from Git Repository** 에서 `https://github.com/zarathucorp/dongguk-regulatory-science-2027` 입력
3. 아래 패키지를 미리 설치합니다.

```r
install.packages(c("data.table", "magrittr", "tidyverse", "lubridate", "haven", "readxl",
                   "fst", "reshape2", "writexl", "ggpubr", "cowplot",
                   "survival", "jstable", "jskm", "jsmodule", "tableone",
                   "mgcv", "rcompanion", "MatchIt", "survey"))
```

4. R 데이터분석 참고자료: [r-skku-biohrs](https://github.com/jinseob2kim/r-skku-biohrs)

## 1일차: 1/5 (화) 배경지식

| 교육주제 | 교육세부내용 | 강사 |
|---|---|---|
| 공단데이터 소개 | [공단 데이터 소개: 표본코호트 DB 구조](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-05-nhis-intro/index.html) | 김진섭 |
| R 데이터 매니지먼트 | [R 기본(base) 스타일](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-05-r-basic-style/index.html), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-05-r-basic-style.R) | 김진섭 |
| R 데이터 매니지먼트 | [tidyverse 스타일](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-05-tidyverse-style/index.html), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-05-tidyverse-style.R) | 김진섭 |
| R 데이터 매니지먼트 | [data.table 스타일](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-05-data-table-style/index.html), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-05-data-table-style.R) | 김진섭 |

## 2일차: 1/6 (수) 실습

| 교육주제 | 교육세부내용 | 강사 |
|---|---|---|
| 공단 예시데이터로 코호트 만들기 | [data.table 실전: 코호트 구축](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-06-nhis-cohort/index.html), code: [1. 파일 불러오기](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-06-nhis-cohort/datatable-1-file.R), [2. 포함/제외기준](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-06-nhis-cohort/datatable-2-inclusion.R), [3. CCI](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-06-nhis-cohort/datatable-3-CCI.R), [4. 과거 약물력](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-06-nhis-cohort/datatable-4-prevdrug.R), [5. Outcome](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-06-nhis-cohort/datatable-5-outcome.R), [6. 심화: PPI 복용기간](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-06-nhis-cohort/datatable-6-ppi.R) | 김진섭 |

## 3일차: 1/7 (목) 통계

| 교육주제 | 교육세부내용 | 강사 |
|---|---|---|
| 통계이론 | [가능도/정규분포](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-07-likelihood-normal/index.html) | 김진섭 |
| Table 1 용 기초통계 | [의학연구 위한 기초통계(Table 1)](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-07-basic-statistics-table1/index.html), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-07-basic-statistics-table1.R) | 김진섭 |
| 회귀분석, 로지스틱회귀분석, 생존분석 | [회귀/생존분석](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-07-regression-survival/index.html), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-07-regression-survival.R) | 김진섭 |
| 비선형모델 | [Generalized Additive Model(GAM)](https://zarathucorp.github.io/dongguk-regulatory-science-2027/2027-01-07-gam/index.html), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-07-gam.R) | 김진섭 |
| Propensity score | [성향점수 매칭, 가중치](https://jinseob2kim.github.io/lecture-general/KSIC2025), [code](https://github.com/zarathucorp/dongguk-regulatory-science-2027/blob/main/code/2027-01-07-propensity-score.R) | 김진섭 |

## 실습 데이터

- `data/example_g1e.*`: 공단 건강검진 예시데이터 (csv, sas7bdat, sav, xlsx)
- 2일차 코호트 실습용 표본코호트 예시데이터(`nsc2_*_1000`)는 용량 문제로 저장소에 포함하지 않았습니다. [실습데이터 다운로드](https://1drv.ms/u/s!AvwFxLQIpBXdhf0B_wedH9jP7D6sHg?e=YXzS0e) 후 `data/` 폴더에 넣어 사용합니다.

## 참고

AI agent를 이용한 분석 코드 작성은 분석 경험이 어느 정도 쌓인 후 하는 게 좋아 이번 강의에서는 제외했습니다.
