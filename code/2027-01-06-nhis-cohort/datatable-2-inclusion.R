## 2단계: 대상자 선정
library(data.table);library(magrittr)
setDTthreads(0)   # 코어 수 지정 (0: 전부)

## 1단계에서 만든 csv 읽기
inst <- fread("data/nsc2_inst_1000.csv")
bnc <- fread("data/nsc2_bnc_1000.csv")
bnd <- fread("data/nsc2_bnd_1000.csv")
m20 <- fread("data/nsc2_m20_1000.csv")
m30 <- fread("data/nsc2_m30_1000.csv")
m40 <- fread("data/nsc2_m40_1000.csv")
m60 <- fread("data/nsc2_m60_1000.csv")
g1e_0915 <- fread("data/nsc2_g1e_0915_1000.csv")


## 전처리: 사망일 만들기 (사망 월의 마지막 날)
bnd <- bnd[, Deathdate := (lubridate::ym(DTH_YYYYMM) %>% lubridate::ceiling_date(unit = "month") - 1)][]


## 전처리: 배제된 상병 빼기
# 1: 주상병, 2: 부상병, 3: 배제된 상병
m40 <- m40[SICK_CLSF_TYPE %in% c(1, 2, NA)]   # exclude 3

m40[, .N, keyby = SICK_CLSF_TYPE]


## Inclusion: 2006년 이후 주상병 고혈압(I10-I15) 첫 진단일
code.HTN <- paste(paste0("I", 10:15), collapse = "|")
code.HTN

data.start <- m20[like(SICK_SYM1, code.HTN) & (MDCARE_STRT_DT >= 20060101),
                  .(Indexdate = min(MDCARE_STRT_DT)), keyby = "RN_INDI"]   # 사람별 첫 진단일
data.start


## Exclusion: 2006년 이전 고혈압 진단자 (전체 상병 기준), anti join으로 제외
excl <- m40[(MCEX_SICK_SYM %like% code.HTN) &
              (MDCARE_STRT_DT < 20060101),
            .SD[1], .SDcols = c("MDCARE_STRT_DT"),
            keyby = "RN_INDI"]
excl

data.incl <- data.start[!excl, on = "RN_INDI"] %>%
  .[, Indexdate := as.Date(as.character(Indexdate),
                           format = "%Y%m%d")] %>% .[]
data.incl


## 나이, 성별, 사망 붙이기
data.asd <- merge(bnd, bnc[, .(SEX = SEX[1]), keyby = "RN_INDI"], by = "RN_INDI") %>%
  merge(data.incl, by = "RN_INDI") %>%
  .[, `:=`(Age = year(Indexdate) - as.integer(substr(BTH_YYYY, 1, 4)),
           Death = as.integer(!is.na(DTH_YYYYMM)),
           Day_FU = as.integer(pmin(as.Date("2015-12-31"), Deathdate, na.rm = T) - Indexdate))] %>%
  .[, -c("BTH_YYYY", "DTH_YYYYMM", "Deathdate")]   # 변수 제거
