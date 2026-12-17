## 3일차: 회귀분석, 로지스틱 회귀, 생존분석
library(jskm);library(magrittr)
data(veteran, package = "survival")   # Time-dependent Cox 예제


## 실습 데이터
library(survival); library(writexl)
data(colon)
colon
write_xlsx(colon, path = "data/colon.xlsx")
colon <- na.omit(colon)   # 이후 분석은 결측을 뺀 데이터 (슬라이드 결과와 동일)

## 선형회귀 = 상관분석
cor.test(colon$age, colon$nodes)

summary(lm(nodes ~ age, data = colon))$coefficients
summary(glm(age ~ nodes, data = colon))$coefficients

## 선형회귀 = 등분산 t-test
t.test(time ~ sex, data = colon, var.equal = T)

summary(lm(time ~ sex, data = colon))$coefficients

## 3범주 이상의 독립변수
levels(colon$rx)

tail(model.matrix(time ~ rx, data = colon))

## 회귀계수와 ANOVA
summary(lm(time ~ rx, data = colon))$coefficients

anova(lm(time ~ rx, data = colon))

## 다중 선형회귀 (Multiple)
summary(lm(time ~ sex + age + rx, data = colon))$coefficients

## 로지스틱 회귀 in R
summary(glm(status ~ sex + age + rx,
            data = colon,
            family = binomial))

## Time to event를 하나의 변수로
with(colon, Surv(time, status))

## Kaplan-Meier plot
jskm(survfit(Surv(time, status) ~ rx, data = colon),
     table = T, pval = T, marks = F)

## 시점별 생존율
summary(survfit(Surv(time, status) ~ rx, data = colon), times = c(0, 1000, 2000, 3000))

## Logrank test
survdiff(Surv(time, status) ~ rx, data = colon)

## Cox model in R
summary(coxph(Surv(time, status) ~
              sex + age + rx,
              data = colon))

## Time-dependent Cox: 데이터 나누기
vet2 <- survSplit(
  Surv(time, status) ~ ., data = veteran,
  cut = c(90, 180),
  episode = "tgroup", id = "id")

## Time-dependent Cox: 구간별 HR
coxph(Surv(tstart, time, status) ~
        trt + prior +
        karno:strata(tgroup),
      data = vet2)
