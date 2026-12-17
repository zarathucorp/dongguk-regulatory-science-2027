## 2일차에 만든 코호트(data.final)를 불러와서 사용
source("code/2027-01-06-nhis-cohort/datatable-5-outcome.R")
library(magrittr)
library(tableone)

data.final

## table 1
vars.tb1 <- setdiff(names(data.final), c("RN_INDI", "COD1", "COD2", "Indexdate"))
CreateTableOne(vars = vars.tb1, data = data.final)

CreateTableOne(vars.tb1, strata = "SEX", data = data.final) %>% 
  print(showAllLevels = T, nonnormal = c("Day_FU", "MIday"), exact = "MI", smd = T) %>% write.csv("tb1.csv", row.names = T)


## Matching
library(MatchIt)
vars.mat <- c("Age", "Prev_Glucocorticoids", "Prev_Mild_liver_dz", "Prev_Chronic_pulmonary_dz")
cc <- matchit(as.formula(paste0("SEX ~", paste(vars.mat, collapse = "+"))), data = data.final, ratio = 1)

data.mat <- match.data(cc)
data.final[, ps := cc$distance][, w := ifelse(SEX == "2", 1/ps, 1/(1 - ps))]
data.final[, w := ifelse(w > 10, 10, w)]                                       ## Weight limit 10
data.design <- survey::svydesign(ids = ~1, weights = ~w, data = data.final)

CreateTableOne(vars.tb1, strata = "SEX", data = data.mat) %>% 
  print(showAllLevels = T, nonnormal = c("Day_FU", "MIday"), exact = "MI", smd = T)

svyCreateTableOne(vars.tb1, strata = "SEX", data = data.design) %>% 
  print(showAllLevels = T, nonnormal = c("Day_FU", "MIday"), exact = "MI", smd = T) 



