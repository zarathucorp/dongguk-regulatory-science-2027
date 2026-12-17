## 5단계: Outcome (Indexdate 이후 심근경색)

source("code/2027-01-06-nhis-cohort/datatable-4-prevdrug.R")   ## 1~4단계 결과 불러오기


## 심근경색(MI) 발생: Indexdate 이후 가장 가까운 MI 진단일
data.asd[, MDCARE_STRT_DT := Indexdate]
info.MI <- m40 %>%
  .[like(MCEX_SICK_SYM, paste0("^", code.cci[["MI"]], collapse = "|")),
    .(RN_INDI, MDCARE_STRT_DT = as.Date(as.character(MDCARE_STRT_DT), format = "%Y%m%d"),
      MIdate = as.Date(as.character(MDCARE_STRT_DT), format = "%Y%m%d"))] %>%
  .[data.asd, on = c("RN_INDI", "MDCARE_STRT_DT"), roll = -Inf] %>%
  .[Indexdate <= MIdate] %>%
  .[order(MIdate), .(MI = 1, MIday = as.integer(MIdate - Indexdate)[1]), keyby = "RN_INDI"]
info.MI


## 최종 분석 데이터 합치기
data.final <- cbind(data.asd, info.cci, info.prevmed) %>%
  merge(info.MI, by = "RN_INDI", all.x = T) %>%
  .[, `:=`(MI = as.integer(!is.na(MI)),
           MIday = pmin(Day_FU, MIday, na.rm = T))] %>% .[]

var.factor <- c("COD1", "COD2", "SEX", "Death", grep("Prev_", names(data.final), value = T), "MI")
data.final[, (var.factor) := lapply(.SD, factor), .SDcols = var.factor]

data.final[, .(RN_INDI, Indexdate, SEX, Age,
               Death, Day_FU, CCI, MI, MIday)]
