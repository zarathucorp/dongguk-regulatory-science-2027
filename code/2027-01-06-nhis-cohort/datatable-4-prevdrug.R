## 4단계: 과거 약 복용력 (Indexdate 이전 365일, 당일 포함)
library(parallel)

source("code/2027-01-06-nhis-cohort/datatable-3-CCI.R")   ## 1~3단계 결과 불러오기


## 확인할 약 목록
code.drug <- list(
  Glucocorticoids = c("116401ATB", "140801ATB", "141901ATB", "141903ATB", "160201ATB", "170901ATB",
                      "170906ATB", "193302ATB", "193305ATB", "217034ASY", "217035ASY", "217001ATB",
                      "243201ATB", "243202ATB", "243203ATB"),
  Aspirin = c("110701ATB", "110702ATB", "111001ACE", "111001ATE", "489700ACR", "517900ACE",
              "517900ATE", "667500ACE"),
  Clopidogrel = c("136901ATB", "492501ATB", "495201ATB", "498801ATB", "501501ATB", "517900ACE",
                  "517900ATE", "667500ACE")
)


## 계산 원리: 가상 대상자 3명으로 rolling join 확인
# 처방 기록 (X): 처방일을 inidate에도 복사
rx <- data.table(
  RN_INDI = c(1, 1, 2, 3),
  MDCARE_STRT_DT = as.Date(c("2009-09-15", "2010-07-01",
                             "2008-12-01", "2010-06-01"))
)
rx[, inidate := MDCARE_STRT_DT]

# 대상자 (Y): 날짜 열에 Indexdate
pt <- data.table(RN_INDI = 1:3,
                 Indexdate = as.Date("2010-06-01"))
pt[, MDCARE_STRT_DT := Indexdate]

rx[pt, on = c("RN_INDI", "MDCARE_STRT_DT"), roll = 365] %>%
  .[, ev := as.integer(!is.na(inidate))] %>% .[]


## 과거 약 복용력 계산
info.prevmed <- mclapply(code.drug, function(x){                        # x: 약 하나의 코드 묶음
  data.asd[, MDCARE_STRT_DT := Indexdate]                               # ① 대상자: join 날짜 = Indexdate

  dt <- m60[GNL_NM_CD %in% x] %>%                                       # ② 코드가 정확히 같은 처방만
    .[, MDCARE_STRT_DT := as.Date(as.character(MDCARE_STRT_DT),         #    처방일을 Date로
                                  format = "%Y%m%d")] %>%
    .[, .(RN_INDI, MDCARE_STRT_DT, inidate = MDCARE_STRT_DT)]           #    처방일을 inidate에 복사

  dt[, .SD[1], keyby = c("RN_INDI", "MDCARE_STRT_DT")] %>%              # ③ 같은 날 중복 제거
    .[data.asd, on = c("RN_INDI", "MDCARE_STRT_DT"), roll = 365] %>%    #    Indexdate 이전 365일 처방 붙임
    .[, ev := as.integer(!is.na(inidate))] %>% .$ev                     # ④ 있으면 1, 없으면 0

}, mc.cores = 3) %>%
  do.call(cbind, .)                                                     # 약 3개를 열로 붙임

colnames(info.prevmed) <- paste0("Prev_", names(code.drug))


## 과거 약 복용력 결과
head(info.prevmed, 3)

colSums(info.prevmed)   # 약별 복용자 수
