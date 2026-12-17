## 3일차: 의학연구 위한 기초통계 (Table 1)
library(magrittr);library(ggpubr)
set.seed(42)


## 예제 데이터: data.t
data.t <- data.frame(
  sex = sample(c("Male", "Female"),
               30, replace = T),
  tChol = round(rnorm(30, mean = 150,
                      sd = 30))
)
rownames(data.t) <- paste("person", 1:30)

## Welch t-test: 등분산 가정 없음
nev.ttest <- t.test(tChol ~ sex, data = data.t,
                    var.equal = F)
nev.ttest

## Student t-test: 등분산 가정
ev.ttest <- t.test(tChol ~ sex, data = data.t,
                   var.equal = T)
ev.ttest

## 그림: 상자그림과 막대그림
library(ggpubr)
ggarrange(
  ggboxplot(data.t, "sex", "tChol", fill = "sex"),
  ggbarplot(data.t, "sex", "tChol", fill = "sex", add = "mean_sd")
)

## 그림: 점 그림과 Welch t-test p-value
ggboxplot(data.t, "sex", "tChol",
          fill = "sex", add = "dotplot") +
  stat_compare_means(
    method = "t.test",
    method.args = list(var.equal = F)
  )

## 그림: 바이올린 그림과 Student t-test p-value
ggviolin(data.t, "sex", "tChol",
         fill = "sex", add = "boxplot") +
  stat_compare_means(
    method = "t.test",
    method.args = list(var.equal = T),
    label.y = 250
  )

## Wilcoxon test 실행
res.wilcox <- wilcox.test(tChol ~ sex, data = data.t)
res.wilcox

ggboxplot(data.t, "sex", "tChol", fill = "sex") +
  stat_compare_means(method = "wilcox.test")

## 예제 데이터: data.aov
data.aov <- data.frame(
  group = sample(c("A", "B", "C"),
                 30, replace = T),
  tChol = round(rnorm(30, mean = 150,
                      sd = 30))
)
rownames(data.aov) <- paste("person", 1:30)

## One-way ANOVA 실행
res.aov1 <- oneway.test(tChol ~ group, data = data.aov,
                        var.equal = F)
res.aov1

res.aov2 <- oneway.test(tChol ~ group, data = data.aov,
                        var.equal = T)
res.aov2

## 그림: ANOVA p-value
ggboxplot(data.aov, "group", "tChol",
          fill = "group",
          order = c("A", "B", "C")) +
  stat_compare_means(method = "anova")

## 그림: 사후 비교(pairwise t-test)
ggboxplot(data.aov, "group", "tChol",
          fill = "group",
          order = c("A", "B", "C")) +
  stat_compare_means(method = "anova",
                     label.y = 250) +
  stat_compare_means(
    method = "t.test",
    comparisons = list(c("A", "B"),
                       c("B", "C"),
                       c("C", "A"))
  )

## 3그룹 이상: Kruskal–Wallis ANOVA
res.kruskal <- kruskal.test(tChol ~ group,
                            data = data.aov)
res.kruskal

## 그림: Kruskal–Wallis p-value
ggboxplot(data.aov, "group", "tChol",
          fill = "group",
          order = c("A", "B", "C")) +
  stat_compare_means(
    method = "kruskal.test"
  )

## 예제 데이터: data.chi
set.seed(222)
data.chi <- data.frame(
  HTN_medi = round(rbinom(50, 1, 0.4)),
  DM_medi = round(rbinom(50, 1, 0.4))
)
rownames(data.chi) <-
  paste("person", 1:50)

## Chi-square test 실행
tb.chi <- table(data.chi)
tb.chi

res.chi <- chisq.test(tb.chi)
res.chi

## 예제 데이터: data.fisher
set.seed(222)
data.fisher <- data.frame(
  HTN_medi = round(rbinom(50, 1, 0.2)),
  DM_medi = round(rbinom(50, 1, 0.2))
)
rownames(data.fisher) <-
  paste("person", 1:50)

## 작은 칸이 있을 때 Chi-square test
tb.fisher <- table(data.fisher)
tb.fisher

chisq.test(tb.fisher)

## Fisher's exact test 실행
res.fisher <- fisher.test(tb.fisher)
res.fisher

## 예제 데이터: data.pt
data.pt <- data.frame(
  SBP_hand = round(rnorm(30, mean = 125,
                         sd = 5)),
  SBP_machine = round(rnorm(30, mean = 125,
                            sd = 5))
)
rownames(data.pt) <- paste("person", 1:30)

## t-test vs paired t-test
pt.ttest <- t.test(data.pt$SBP_hand,
                   data.pt$SBP_machine)
pt.ttest

pt.ttest.pair <- t.test(data.pt$SBP_hand,
                        data.pt$SBP_machine,
                        paired = TRUE)
pt.ttest.pair

## t-test vs paired t-test: 해석
ggpaired(data.pt, cond1 = "SBP_hand",
         cond2 = "SBP_machine",
         fill = "condition", palette = "jco") +
  stat_compare_means(method = "t.test",
                     paired = T)

## 비모수 버전: Wilcoxon signed rank test
pt.wilcox.pair <- wilcox.test(data.pt$SBP_hand,
                              data.pt$SBP_machine,
                              paired = T)
pt.wilcox.pair

ggpaired(data.pt, cond1 = "SBP_hand",
         cond2 = "SBP_machine",
         fill = "condition", palette = "jco") +
  stat_compare_means(method = "wilcox.test",
                     paired = T)

## 2그룹: McNemar test
data.mc <- data.frame(
  Pain_before = round(rbinom(30, 1, 0.5)),
  Pain_after = round(rbinom(30, 1, 0.5))
)
rownames(data.mc) <- paste("person", 1:30)

## 2×2 표와 Chi-square test
table.mc <- table(data.mc)
table.mc

mc.chi <- chisq.test(table.mc)
mc.chi

## McNemar test 실행
mc.mcnemar <- mcnemar.test(table.mc)
mc.mcnemar

## 3그룹 이상: Symmetry test
library(rcompanion)
data(AndersonRainGarden)
AndersonRainGarden

## Symmetry test 실행
nominalSymmetryTest(AndersonRainGarden)

## RStudio Addins
# install.packages("jsmodule")   # 기초통계 앱: RStudio Addins 메뉴에서 실행
