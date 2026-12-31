
<!-- README.md is made from this file and vignettes/guide.Rmd. Edit those, then run rmarkdown::render("README.Rmd") -->

<img src="man/images/banner.png" width="100%" alt="matuR: athlete maturation and biobanding in R. Same age, different stage. Growth rate curves of an early, an on time and a late maturer, compared at the same age." />

[![CRAN
version](https://www.r-pkg.org/badges/version/matuR)](https://cran.r-project.org/package=matuR)
[![Downloads](https://cranlogs.r-pkg.org/badges/grand-total/matuR)](https://cran.r-project.org/package=matuR)
[![R-CMD-check](https://github.com/josedv82/matuR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/josedv82/matuR/actions/workflows/R-CMD-check.yaml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/license/mit)

Who is early, who is late, and who is about to grow? **matuR** turns
simple measurements, such as height, weight and the height of the
parents, into maturation metrics, plots and reports that coaches,
athletes and parents can read.

<table>
<tr>
<td width="50%">
<a href="#3-get-the-main-results"><img src="man/images/guide-gallery-1.png" alt="Growth chart with the predicted adult height" /></a>
</td>
<td width="50%">
<a href="#6-group-athletes-by-maturity"><img src="man/images/guide-gallery-2.png" alt="Athletes grouped by maturity" /></a>
</td>
</tr>
<tr>
<td width="50%">
<a href="#7-follow-growth-over-time"><img src="man/images/guide-gallery-3.png" alt="Growth rate over time" /></a>
</td>
<td width="50%">
<a href="#5-find-early-and-late-maturers"><img src="man/images/guide-gallery-4.png" alt="Biological age compared with age" /></a>
</td>
</tr>
</table>

## Quick start

``` r
install.packages("matuR")
library(matuR)

maturation_cm(data_sample)                  # main results
plot_bio_bands(data_sample, bands = "phv")  # maturity groups
athlete_report(data_visits, "Athlete 05")   # one-page report
```

For the development version, use
`devtools::install_github("josedv82/matuR")`.

**Jump to:** [Which function do I need?](#which-function-do-i-need) ·
[Load your data](#2-load-your-data) · [Growth
spurt](#4-find-the-growth-spurt) ·
[Bio-banding](#6-group-athletes-by-maturity) ·
[Injuries](#8-know-which-injuries-to-watch-for) ·
[Reports](#10-share-the-results) · [Limits](#what-these-methods-cant-do)
· [References](#references)

# A practical guide

Two athletes of the same age can be years apart in physical development.
This guide shows how to use `matuR` to measure that, and what to do with
the results. All the athletes in the examples are invented.

``` r
library(matuR)
```

## Which function do I need?

| Question                                                | Function                             | Plot                                                                       |
|---------------------------------------------------------|--------------------------------------|----------------------------------------------------------------------------|
| How tall will they be, and how close are they?          | `maturation_cm()`, `maturation_in()` | `plot_predicted_height_cm()`, `plot_growth_male()`, `plot_growth_female()` |
| When is their growth spurt?                             | `maturity_offset()`                  | `plot_phv_methods()`, `plot_time_phv()`, `plot_maturity_offset()`          |
| Are they early or late for their age?                   | `maturity_timing()`                  | `plot_biological_age()`                                                    |
| Who should train or play together?                      | `bio_bands()`                        | `plot_bio_bands()`, `plot_puberty_stages()`                                |
| How fast are they growing now?                          | `growth_rate()`, `sitar_phv()`       | `plot_growth_rate()`                                                       |
| Which injuries should I watch for?                      | `bio_bands()` with `growth_rate()`   |                                                                            |
| Does our squad favour older or early maturing athletes? | `selection_bias()`                   | `plot_selection_bias()`                                                    |
| What do I show to the athlete, parents or coaches?      | `athlete_report()`                   |                                                                            |

## 1. Measure well

Every result depends on the measurements, and small errors matter.

- Take height, sitting height and weight twice each time. The package
  uses the average.
- Measure at the same time of day. People are shorter in the evening.
- For sitting height, enter the height of the bench too, or 0 if the
  athlete sits on the floor.
- Measure the parents if you can. If they told you their height instead,
  correct it first with `adjust_parent_heights()`, because people tend
  to say they are taller than they are.
- Repeat every 3 to 6 months, and use exactly the same name for the
  athlete each time.

## 2. Load your data

Fill in the [Excel
template](https://github.com/josedv82/matuR/blob/master/man/images/template.xlsx)
with one row per athlete, and read it into R:

``` r
squad <- readxl::read_excel("my_squad.xlsx")
```

The names of the columns must stay the same. Extra columns are ignored.
These are the ones needed:

``` r
names(data_sample)
 [1] "Athlete"              "Date of Birth"        "Testing Date"        
 [4] "Gender"               "Weight1 (KG)"         "Weight2 (KG)"        
 [7] "Height1 (CM)"         "Height2 (CM)"         "Sitting Height1 (CM)"
[10] "Sitting Height2 (CM)" "Bench Height (CM)"    "Mothers Height (CM)" 
[13] "Fathers Height (CM)" 
```

The package has three sample datasets with these columns, used in the
examples below:

- `data_sample`: 20 athletes, one row each.
- `data_visits`: six of the same athletes, measured every 6 months.
- `data_academy`: a larger squad of 90 athletes.

If your data has several visits per athlete, like `data_visits`, use
`latest_visit()` first to keep the most recent. Only the functions in
section 7 and `athlete_report()` use all the visits.

## 3. Get the main results

``` r
results <- maturation_cm(data_sample)
head(results, 5)
```

<div class="kable-table">

| Athlete    | Gender | Testing Date | Birth Year | Quarter |  Age | Height (CM) | Estimated Adult Height (CM) | % Adult Height | Remaining Growth (CM) | Maturity Offset (years) | Age @ PHV | Maturity Category |
|:-----------|:-------|:-------------|-----------:|:--------|-----:|------------:|----------------------------:|---------------:|----------------------:|------------------------:|----------:|:------------------|
| Athlete 01 | Male   | 2025-09-15   |       2014 | Q2      | 11.3 |       148.6 |                       181.1 |           82.1 |                  32.4 |                    -2.3 |      13.6 | Pre-Pubertal      |
| Athlete 02 | Male   | 2025-09-15   |       2013 | Q3      | 12.1 |       171.1 |                       191.1 |           89.5 |                  20.0 |                    -0.4 |      12.5 | Early Pubertal    |
| Athlete 03 | Male   | 2025-09-15   |       2013 | Q1      | 12.6 |       159.6 |                       185.7 |           85.9 |                  26.1 |                    -1.0 |      13.6 | Early Pubertal    |
| Athlete 04 | Male   | 2025-09-15   |       2012 | Q3      | 13.0 |       153.4 |                       177.1 |           86.6 |                  23.7 |                    -1.3 |      14.3 | Early Pubertal    |
| Athlete 05 | Male   | 2025-09-15   |       2012 | Q2      | 13.4 |       152.8 |                       171.1 |           89.3 |                  18.3 |                    -1.1 |      14.5 | Early Pubertal    |

</div>

The two most useful numbers are:

- **% Adult Height:** how much of their predicted adult height they have
  reached. This is the usual way to group athletes.
- **Age @ PHV:** the age at peak height velocity, the fastest point of
  the growth spurt.

Both are estimates. The predicted adult height can be wrong by about 5
cm for an athlete, and the age at PHV by a year or more.

`maturation_in()` gives the same results in inches.

``` r
plot_predicted_height_cm(data_sample)
```

<img src="man/images/guide-predicted-height-1.png" width="100%" />

To see one athlete on the growth chart, use `plot_growth_male()` or
`plot_growth_female()`:

``` r
plot_growth_male(data_sample, "Athlete 08")
```

<img src="man/images/guide-growth-chart-1.png" width="100%" />

## 4. Find the growth spurt

These plots show how far each athlete is from PHV with the Mirwald
method:

``` r
plot_time_phv(data_sample)
```

<img src="man/images/guide-time-to-phv-1.png" width="100%" />

``` r
plot_maturity_offset(data_sample)
```

<img src="man/images/guide-maturity-offset-1.png" width="100%" />

No method is exact, so compare several. Moore 1 and Fransen are for
males only.

``` r
plot_phv_methods(data_sample)
```

<img src="man/images/guide-phv-methods-1.png" width="100%" />

If one method is far from the others, check the measurements first,
above all sitting height.

## 5. Find early and late maturers

``` r
plot_biological_age(data_sample)
```

<img src="man/images/guide-biological-age-1.png" width="100%" />

Athletes above the shaded area are early and those below are late. Late
maturers are easily overlooked, because they compete against more
developed athletes of the same age. For girls, the results are about 0.2
to 0.5 years too low: see `?maturity_timing`.

## 6. Group athletes by maturity

``` r
plot_bio_bands(data_sample, bands = "phv")
```

<img src="man/images/guide-bio-bands-1.png" width="100%" />

Hollow points are borderline: they could belong to the next group.
Bio-banding works best as an addition to age groups, not to replace
them.

`plot_puberty_stages()` shows the same groups together with the distance
to PHV:

``` r
plot_puberty_stages(data_sample)
```

<img src="man/images/guide-puberty-stages-1.png" width="100%" />

There is no agreed set of bands. See `?bio_bands` for the published
ones, or use your own cut-offs.

## 7. Follow growth over time

``` r
plot_growth_rate(data_visits)
```

<img src="man/images/guide-growth-rate-1.png" width="100%" />

``` r
sitar_phv(data_visits)
```

<div class="kable-table">

| Athlete    | Gender | Visits | First Age | Last Age | Age @ PHV | Lower Age @ PHV | Upper Age @ PHV | Peak Growth Rate (CM/year) | Maturity Offset (years) | PHV Status |
|:-----------|:-------|-------:|----------:|---------:|----------:|----------------:|----------------:|---------------------------:|------------------------:|:-----------|
| Athlete 05 | Male   |      6 |      10.9 |     13.4 |      13.2 |            12.7 |            13.6 |                        8.6 |                     0.2 | Around     |
| Athlete 06 | Male   |      6 |      11.2 |     13.7 |      12.6 |            12.3 |            13.0 |                        9.3 |                     1.1 | After      |
| Athlete 08 | Male   |      6 |      11.9 |     14.4 |      14.8 |            14.3 |            15.3 |                        7.2 |                    -0.4 | Around     |
| Athlete 10 | Male   |      6 |      12.7 |     15.2 |      13.1 |            12.9 |            13.2 |                        9.5 |                     2.1 | After      |
| Athlete 15 | Female |      6 |       9.3 |     11.8 |       9.7 |             9.5 |             9.8 |                        9.4 |                     2.1 | After      |
| Athlete 18 | Female |      6 |      11.0 |     13.5 |      11.1 |            11.0 |            11.2 |                        8.0 |                     2.4 | After      |

</div>

Fast growth, above about 7.2 cm per year, is a good moment to look at
training load: see section 8.

`sitar_phv()` is best to confirm the growth spurt once it has passed.
Before that it is no more accurate than the other methods.

## 8. Know which injuries to watch for

The type of injury changes with growth. This is the usual pattern in
boys in football academies ([Monasterio et al.,
2021](https://doi.org/10.1016/j.jsams.2020.08.004); [Hall et al.,
2022](https://doi.org/10.1016/j.ptsp.2022.03.006); [Monasterio et al.,
2024](https://doi.org/10.5114/biolsport.2024.129472)):

| Stage      | % of adult height | Injuries to watch for                                                                                               |
|------------|-------------------|---------------------------------------------------------------------------------------------------------------------|
| Before PHV | Below 88          | Fewest injuries. Growth-related pain at the heel (Sever’s) and knee (Osgood-Schlatter)                              |
| Around PHV | 88 to 95          | Growth-related injuries peak, and move up towards the hip and pelvis                                                |
| After PHV  | Above 95          | Muscle injuries, above all the hamstrings, knee and ankle ligament injuries, and stress fractures of the lower back |

Growth rate matters too. Around PHV, boys growing faster than 7.2 cm per
year had 2.8 times more growth-related injuries than those growing at a
moderate rate. Below is how you can see the stage and the latest growth
rate together:

``` r
latest <- latest_visit(data_visits)
stage <- bio_bands(latest, bands = "phv")[, c("Athlete", "% Adult Height", "Band")]
growth <- merge(latest[, c("Athlete", "Testing Date")], growth_rate(data_visits))

merge(stage, growth[, c("Athlete", "Growth Rate (CM/year)", "Growth Status")])
```

<div class="kable-table">

| Athlete    | % Adult Height | Band      | Growth Rate (CM/year) | Growth Status |
|:-----------|---------------:|:----------|----------------------:|:--------------|
| Athlete 05 |           89.3 | Circa-PHV |                   9.0 | Fast          |
| Athlete 06 |           90.6 | Circa-PHV |                   6.8 | Moderate      |
| Athlete 08 |           90.5 | Circa-PHV |                   6.0 | Moderate      |
| Athlete 10 |           96.6 | Post-PHV  |                   3.3 | Slow          |
| Athlete 15 |           94.7 | Circa-PHV |                   2.7 | Slow          |
| Athlete 18 |           97.9 | Post-PHV  |                   1.6 | Slow          |

</div>

Some injuries are also linked to later ones:

- Any previous injury: youth soccer players with one had 2.6 times the
  injury rate of those with none ([Kucera et al.,
  2005](https://doi.org/10.1136/bjsm.2004.013672)).
- Osgood-Schlatter: more fractures of the same part of the shin bone,
  although these are still rare ([Milner et al.,
  2024](https://doi.org/10.1097/BPO.0000000000002757)). One exploratory
  study also found more stress fractures of the lower back ([Blanchard
  et al., 2026](https://doi.org/10.1016/j.jsams.2026.01.020)).
- Sever’s: Osgood-Schlatter later on, in a study of only 37 boys
  ([Watanabe et al., 2018](https://doi.org/10.1177/2325967118792192)).

Don’t use this to predict injuries, but to know what to look out for at
different growth stages:

- These are not proof of cause. Older players also train more and have
  had more time to get injured.
- There is little research on girls ([Zoellner et al.,
  2026](https://doi.org/10.1016/j.ptsp.2025.08.007)).
- In one academy, none of the formulas tested, including Mirwald, Moore,
  Fransen and Khamis-Roche, linked the growth spurt to growth-related
  injuries ([Laukhardt et al.,
  2026](https://doi.org/10.1038/s41598-026-69051-y)).

## 9. Look at your squad

``` r
plot_selection_bias(data_academy)
```

<img src="man/images/guide-selection-bias-1.png" width="100%" />

``` r
selection_bias(data_academy)
```

<div class="kable-table">

| Gender | Birth Quarter | Athletes | % Athletes | Lower % | Upper % | Early | On time | Late | Mature | Biological - Chronological Age |
|:-------|:--------------|---------:|-----------:|--------:|--------:|------:|--------:|-----:|-------:|-------------------------------:|
| Female | Q1            |       12 |       40.0 |      10 |    40.0 |     0 |      10 |    0 |      2 |                           -0.4 |
| Female | Q2            |       10 |       33.3 |      10 |    40.0 |     0 |       8 |    0 |      2 |                            0.0 |
| Female | Q3            |        6 |       20.0 |      10 |    40.0 |     0 |       5 |    1 |      0 |                           -0.7 |
| Female | Q4            |        2 |        6.7 |      10 |    40.0 |     0 |       2 |    0 |      0 |                           -0.2 |
| Female | All           |       30 |      100.0 |      NA |      NA |     0 |      25 |    1 |      4 |                           -0.3 |
| Male   | Q1            |       21 |       35.0 |      15 |    36.7 |     2 |      19 |    0 |      0 |                            0.1 |
| Male   | Q2            |       19 |       31.7 |      15 |    36.7 |     2 |      17 |    0 |      0 |                            0.3 |
| Male   | Q3            |       11 |       18.3 |      15 |    36.7 |     2 |       9 |    0 |      0 |                            0.5 |
| Male   | Q4            |        9 |       15.0 |      15 |    36.7 |     3 |       6 |    0 |      0 |                            0.6 |
| Male   | All           |       60 |      100.0 |      NA |      NA |     9 |      51 |    0 |      0 |                            0.3 |

</div>

In this invented academy, more athletes were born early in the year than
late, and the boys are on average ahead in maturity. These are two
separate problems. If your selection year starts in September, use
`season_start = 9`.

## 10. Share the results

`athlete_report()` puts the main results on one page:

``` r
athlete_report(data_visits, "Athlete 05")
```

<img src="man/images/guide-athlete-report-1.png" width="75%" />

Give a file name to save it as a PDF. To make one for every athlete:

``` r
for (name in unique(data_visits$Athlete)) {
  athlete_report(data_visits, name, file = paste0(name, ".pdf"))
}
```

Height, weight and maturity are personal data about children, so you may
need to get consent before sharing. Check what applies to your
environment.

## What these methods can’t do

- They were developed with small groups of mostly Caucasian children in
  North America, some of them many decades ago. Expect larger errors in
  other groups.
- They give an estimate for one athlete, not a diagnosis.
- They should never be the only reason to select or release an athlete.

## Acknowledgement

I’d like to thank [Jorge
Arede](https://www.researchgate.net/profile/Jorge_Arede) for his
contribution and valuable feedback.

## References

The methods behind the calculations implemented as part of the functions
in this package rely heavily on the following research:

- Khamis, H. J., & Roche, A. F, 1994. Predicting adult height without
  using skeletal age: The Khamis-Roche method. Pediatrics, 94, 504–507
  [Link](https://doi.org/10.1542/peds.94.4.504). Weight coefficients as
  corrected in the erratum: Pediatrics, 1995, 95(3), 457

- Mirwald, R.L., Baxter-Jones, A.D.G., Bailey, D.A., & Beunen,
  G.P., 2002. An assessment of maturity from anthropometric
  measurements. Medicine and Science Sports Exercise, 34,4, pp. 689–694.
  [Link](https://doi.org/10.1097/00005768-200204000-00020)

- Moore, S.A., McKay, H.A., Macdonald, H., Nettlefold, L., Baxter-Jones,
  A.D.G., Cameron, N., & Brasher, P.M.A., 2015. Enhancing a somatic
  maturity prediction model. Medicine and Science in Sports and
  Exercise, 47(8), 1755-1764.

- Fransen, J., et al., 2018. Improving the prediction of maturity from
  anthropometric variables using a maturity ratio. Pediatric Exercise
  Science, 30(2), 296-307. [Link](https://doi.org/10.1123/pes.2017-0009)

- Cole, T.J., Donaldson, M.D.C., & Ben-Shlomo, Y., 2010. SITAR: a useful
  instrument for growth curve analysis. International Journal of
  Epidemiology, 39(6), 1558-1566.

- Tuddenham, R.D., & Snyder, M.M., 1954. Physical growth of California
  boys and girls from birth to eighteen years. University of California
  Publications in Child Development, 1, 183-364.

- Epstein, L.H., Valoski, A.M., Kalarchian, M.A., & McCurley, J., 1995.
  Do children lose and maintain weight easier than adults: a comparison
  of child and parent weight changes from six months to ten years.
  Obesity Research, 3(5), 411-417.
  [Link](https://doi.org/10.1002/j.1550-8528.1995.tb00170.x)

- Hill, M., Scott, S., Malina, R.M., McGee, D., & Cumming, S.P., 2020.
  Relative age and maturation selection biases in academy football.
  Journal of Sports Sciences, 38(11-12), 1359-1367.
  [Link](https://doi.org/10.1080/02640414.2019.1649524)

- Sean P. Cumming, Rhodri S. Lloyd, John L. Oliver, Joey C. Eisenmann &
  Robert M. Malina, 2017. Bio-banding in Sport: Applications to
  competition, talent identification and strength and conditioning of
  youth athletes, National Strength and Conditioning Association,
  vol.39, 2
  [Link](https://journals.lww.com/nsca-scj/Abstract/2017/04000/Bio_banding_in_Sport__Applications_to_Competition,.6.aspx)

- Johnson DM, Williams S, Bradley B, Sayer S, Fisher JM. Growing pains :
  Maturity associated variation in injury risk in academy football. Eur
  J Sport Sci . 2019:1–9.
  [Link](https://www.tandfonline.com/doi/abs/10.1080/17461391.2019.1633416)

## Cite

    citation("matuR")
