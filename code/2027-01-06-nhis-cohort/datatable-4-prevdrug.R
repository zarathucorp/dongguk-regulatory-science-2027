## Previous drug history
library(parallel)

source("code/2027-01-06-nhis-cohort/datatable-3-CCI.R")   ## 1~3단계 결과 불러오기
data.asd  ## Inclusion data


code.drug <- list(
  Glucocorticoids = c("116401ATB", "140801ATB", "141901ATB", "141903ATB", "160201ATB", "170901ATB", "170906ATB", "193302ATB",
                      "193305ATB", "217034ASY", "217035ASY", "217001ATB", "243201ATB", "243202ATB", "243203ATB"),
  Aspirin = c("110701ATB", "110702ATB", "111001ACE", "111001ATE", "489700ACR", "517900ACE", "517900ATE", "667500ACE"),
  Clopidogrel = c("136901ATB", "492501ATB", "495201ATB", "498801ATB", "501501ATB", "517900ACE", "517900ATE", "667500ACE")
)


# info.prevmed <- mclapply(code.drug, function(x){
#   merge(data.asd,
#         m60[GNL_NM_CD %in% x][order(MDCARE_STRT_DT), .SD[1], keyby = "RN_INDI"][, .(RN_INDI, inidate = MDCARE_STRT_DT)],
#         by = "RN_INDI", all.x = T)[, ev := as.integer(Indexdate >= as.Date(as.character(inidate), format = "%Y%m%d"))][, ev := ifelse(is.na(ev), 0, ev)][]$ev
# }, mc.cores = 3) %>% do.call(cbind, .)
# colnames(info.prevmed) <- paste0("Prev_", names(code.drug))

# rolling merge: 기준일을 index-1로 두고 roll=364 -> index-365 ~ index-1 (당일 제외). 기간 제한 없이 보려면 roll=Inf
info.prevmed <- mclapply(code.drug, function(x){
  data.asd[, MDCARE_STRT_DT := Indexdate - 1]   ## 기준일 전날: index 당일 처방은 과거 복용력에서 제외
  dt <- m60[GNL_NM_CD %in% x][, MDCARE_STRT_DT := as.Date(as.character(MDCARE_STRT_DT), format = "%Y%m%d")][, .(RN_INDI, MDCARE_STRT_DT, inidate = MDCARE_STRT_DT)] 
  dt[, .SD[1], keyby = c("RN_INDI", "MDCARE_STRT_DT")][data.asd, on = c("RN_INDI", "MDCARE_STRT_DT"), roll = 364][, ev := as.integer(!is.na(inidate))][]$ev   ## index-365 ~ index-1
}, mc.cores = 3) %>% do.call(cbind, .)
colnames(info.prevmed) <- paste0("Prev_", names(code.drug))
