library(ggplot2)
library(dplyr)
set.seed(2019 - 07 - 23 - 1835)
gg_facet_strata <- ggplot(
  heights,
  aes(x = year, y = height_cm, group = country)
) +
  geom_line() +
  facet_strata()

set.seed(2019 - 07 - 23 - 1836)
gg_facet_strata_along <- wages %>%
  sample_frac_keys(0.1) %>%
  key_slope(ln_wages ~ xp) %>%
  right_join(wages, ., by = "id") %>%
  ggplot(aes(x = xp, y = ln_wages)) +
  geom_line(aes(group = id)) +
  geom_smooth(method = "lm") +
  facet_strata(along = .slope_xp)

test_that("facet_strata works without along", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("gg_facet_strata", gg_facet_strata)
})


test_that("facet_strata works with along", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("gg_facet_strata_along", gg_facet_strata_along)
})

test_that("facet_strata adjusts when fewer keys than n_strata", {
  for (n_keys_sub in c(2L, 10L)) {
    sub_heights <- sample_n_keys(heights, n_keys_sub)
    p <- ggplot(
      sub_heights,
      aes(x = year, y = height_cm, group = country)
    ) +
      geom_line() +
      facet_strata()

    built <- ggplot2::ggplot_build(p)
    expect_equal(nrow(built$layout$layout), n_keys_sub)
    expect_s3_class(ggplot2::ggplot_gtable(built), "gtable")

    p_along <- ggplot(
      sub_heights,
      aes(x = year, y = height_cm, group = country)
    ) +
      geom_line() +
      facet_strata(along = height_cm)

    built_along <- ggplot2::ggplot_build(p_along)
    expect_equal(nrow(built_along$layout$layout), n_keys_sub)
    expect_s3_class(ggplot2::ggplot_gtable(built_along), "gtable")
  }
})

test_that("facet_strata handles layer data with fewer keys than plot data", {
  sub_10 <- sample_n_keys(heights, 10)
  sub_3 <- sample_n_keys(sub_10, 3)
  p <- ggplot(sub_10, aes(x = year, y = height_cm, group = country)) +
    geom_line() +
    geom_point(data = sub_3) +
    facet_strata()

  built <- ggplot2::ggplot_build(p)
  expect_equal(nrow(built$layout$layout), 10L)
  expect_s3_class(ggplot2::ggplot_gtable(built), "gtable")
})
