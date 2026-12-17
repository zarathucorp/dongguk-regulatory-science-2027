## 심화: PPI 연속 복용기간
library(parallel)

source("code/2027-01-06-nhis-cohort/datatable-5-outcome.R")   ## 1~5단계 결과 불러오기


## PPI 코드
code.ppi <- c("367201ACH", "367201ATB", "367201ATD", "367202ACH", "367202ATB",
              "367202ATD", "498001ACH", "498002ACH", "509901ACH", "509902ACH",
              "670700ATB", "204401ACE", "204401ATE", "204402ATE", "204403ATE",
              "664500ATB", "640200ATB", "208801ATE", "208802ATE", "656701ATE",
              "519201ATE", "519202ATE", "519203ATE", "222201ATE", "222202ATE",
              "222203ATE", "181301ACE", "181301ATD", "181302ACE", "181302ATD",
              "181302ATE", "621901ACR", "621902ACR", "505501ATE")


## PPI 처방 데이터 추출
m60.drug <- m60[GNL_NM_CD %in% code.ppi][order(MDCARE_STRT_DT, TOT_MCNT), .SD[.N], keyby = "RN_KEY"]

# MDCARE_STRT_DT의 타입을 date로 변경
m60.drug[, MDCARE_STRT_DT := lubridate::ymd(MDCARE_STRT_DT)]

# 코호트 대상자의 Indexdate 이후(당일 포함) 처방만 남김: Indexdate를 붙인 뒤 날짜로 거름
m60.drug <- m60.drug[data.asd[, .(RN_INDI, Indexdate)], on = "RN_INDI", nomatch = 0] %>%
  .[MDCARE_STRT_DT >= Indexdate]


## 복용기간 계산 함수
dur_conti <- function(indi, gap = 30){
  d <- m60.drug[RN_INDI == indi,                                        # ① 이 사람의 처방
                .(start = MDCARE_STRT_DT,                               #    복용 시작일
                  end = MDCARE_STRT_DT + TOT_MCNT - 1)] %>%             #    마지막 복용일
    .[order(start)]                                                     #    날짜순 정렬

  d[, cend := as.Date(cummax(as.numeric(end)))]                         # ② 지금까지 받은 약이 떨어지는 날
  d[, prev := shift(cend)]                                              #    직전 처방까지의 약 소진일

  d[, ep := cumsum(is.na(prev) | start > prev + gap + 1)]               # ③ 약 없는 날 > gap이면 새 에피소드

  d[, add := pmax(0, as.integer(end -                                   # ④ 이 처방이 새로 더한 복용일
                     pmax(start, prev + 1, na.rm = TRUE) + 1))]         #    (겹친 날·공백 제외)

  d[ep == 1, .(RN_INDI = indi, start = min(start),                      # ⑤ 첫 에피소드의
               dur_conti = sum(add))]                                   #    복용일 합 = 연속 복용기간
}

dur_conti(indi = 207927)   # 예시: 7일 처방 4번 → 28일


## 모든 사람에 적용
res.ppi <- mclapply(unique(m60.drug$RN_INDI), dur_conti, mc.cores = 1) %>%
  rbindlist()
res.ppi

summary(res.ppi$dur_conti)
