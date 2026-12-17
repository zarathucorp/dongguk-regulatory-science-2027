## 3단계: CCI 계산 (Indexdate 이전 365일, 당일 포함)
library(parallel)

source("code/2027-01-06-nhis-cohort/datatable-2-inclusion.R")   ## 1~2단계 결과 불러오기


## 과거력 코드 목록 (Quan 2005 ICD-10)
code.cci <- list(
  MI = c("I21", "I22", "I252"),
  CHF = c(paste0("I", c("099", 110, 130, 132, 255, 420, 425:429, 43, 50)), "P290"),
  Peripheral_VD = c(paste0("I", c(70, 71, 731, 738, 739, 771, 790, 792)),
                    paste0("K", c(551, 558, 559)), "Z958", "Z959"),
  Cerebro_VD = c("G45", "G46", "H340", paste0("I", 60:69)),
  Dementia = c(paste0("F0", c(0:3, 51)), "G30", "G311"),
  Chronic_pulmonary_dz = c("I278", "I279", paste0("J", c(40:47, 60:67, 684, 701, 703))),
  Rheumatologic_dz = paste0("M", c("05", "06", 315, 32:34, 351, 353, 360)),
  Peptic_ulcer_dz = paste0("K", 25:28),
  Mild_liver_dz = c("B18", paste0("K", c(700:703, 709, 713:715, 717, 73, 74, 760, 762:764, 768, 769)), "Z944"),
  DM_no_complication = paste0("E", c(100, 101, 106, 108:111, 116, 118:121, 126, 128:131, 136, 138:141, 146, 148, 149)),
  DM_complication = paste0("E", c(102:105, 107, 112:115, 117, 122:125, 127, 132:135, 137, 142:145, 147)),
  Hemi_paraplegia = paste0("G", c("041", 114, 801, 802, 81, 82, 830:834, 839)),
  Renal_dz = c("I120", "I131", paste0("N", c("032", "033", "034", "035", "036", "037",
                                             "052", "053", "054", "055", "056", "057", 18, 19, 250)),
               paste0("Z", c(490:492, 940, 992))),
  Malig_with_Leuk_lymphoma = paste0("C", c(paste0("0", 0:9), 10:26, 30:34, 37:41, 43, 45:58, 60:76, 81:85, 88, 90:97)),
  Moderate_severe_liver_dz = c(paste0("I", c(85, 859, 864, 982)), paste0("K", c(704, 711, 721, 729, 765:767))),
  Metastatic_solid_tumor = paste0("C", 77:80),
  AIDS_HIV = paste0("B", c(20:22, 24))
)


## 질환별 CCI 점수: Quan(2011) 가중치
## Charlson(1987) 원래 가중치: MI 1, CHF 1, PVD 1, CVD 1, Dementia 1, CPD 1, Rheum 1, PUD 1, Mild liver 1, DM 1,
##                             DM comp 2, Hemiplegia 2, Renal 2, Malignancy 2, Mod/severe liver 3, Metastatic 6, AIDS 6
cciscore <- c(
  MI = 0, CHF = 2, Peripheral_VD = 0, Cerebro_VD = 0,
  Dementia = 2, Chronic_pulmonary_dz = 1,
  Rheumatologic_dz = 1, Peptic_ulcer_dz = 0,
  Mild_liver_dz = 2, DM_no_complication = 0,
  DM_complication = 1, Hemi_paraplegia = 2,
  Renal_dz = 1, Malig_with_Leuk_lymphoma = 2,
  Moderate_severe_liver_dz = 4,
  Metastatic_solid_tumor = 6, AIDS_HIV = 4
)


## CCI 계산
info.cci <- mclapply(names(code.cci), function(x){                      # x: 질환 이름, 17개를 하나씩
  data.asd[, MDCARE_STRT_DT := Indexdate]                               # ① 대상자: join 날짜 = Indexdate

  pat <- paste0("^", code.cci[[x]], collapse = "|")                     # ② 질환 x 코드로 시작하는 패턴
  dt <- m40[like(MCEX_SICK_SYM, pat)] %>%                               #    그 상병만 고름
    .[, MDCARE_STRT_DT := as.Date(as.character(MDCARE_STRT_DT),         #    진료 시작일을 Date로
                                  format = "%Y%m%d")] %>%
    .[, .(RN_INDI, MDCARE_STRT_DT, Incidate = MDCARE_STRT_DT)]          #    진단일을 Incidate에 복사

  dt[, .SD[1], keyby = c("RN_INDI", "MDCARE_STRT_DT")] %>%              # ③ 같은 날 중복 제거
    .[data.asd, on = c("RN_INDI", "MDCARE_STRT_DT"), roll = 365] %>%    #    Indexdate 이전 365일 진단 붙임
    .[, ev := as.integer(!is.na(Incidate))] %>% .$ev                    # ④ 과거력 있으면 1, 없으면 0

}, mc.cores = 4) %>%
  do.call(cbind, .)                                                     # 질환 17개를 열로 붙임

colnames(info.cci) <- paste0("Prev_", names(code.cci))
info.cci <- cbind(info.cci, CCI = as.vector(info.cci %*% cciscore))     # ⑤ 과거력 × 점수의 합 = CCI


## CCI 결과
table(info.cci[, "CCI"])   # CCI 분포
