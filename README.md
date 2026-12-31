
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
![](https://www.r-pkg.org/badges/version/matuR)
![](http://cranlogs.r-pkg.org/badges/grand-total/matuR)
[![R-CMD-check](https://github.com/josedv82/matuR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/josedv82/matuR/actions/workflows/R-CMD-check.yaml)
[![](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active)

# {matuR}
### Athlete Maturation and Biobanding

<img src="man/images/maturlogo.png" align="right" width="300" />

## Intro
Maturity profiling in young athletes is paramount for talent identification. The concept of [biobanding,](https://www.collinsdictionary.com/es/diccionario/ingles/biobanding) or grouping of athletes based on their biological development as opposed to their chronological age, has also been widely researched to enable comparison of physical attributes across young athletes as well as better adjustment of the training and competition demands athletes are exposed to. 
  
The goal of this repository is to showcase **{matuR}**, a package that provides a simple framework for professionals working with young athletes to calculate and visualize common maturation metrics using not invasive methods. The two main methods are:

**Prediction of age at Peak Height Velocity (PHV):** This method is based on research from Mirlwald et al and uses the following parameters:

* gender  
* date of birth  
* date of measurement  
* height (cms)  
* sitting height (cms)  
* weight (kgs)  
  
**Predicted Adult Height (PAH):** This is based on the Khamis-Roche method and uses the following parameters:  

* age
* gender
* height (cms)  
* weight (kgs)  
* mother height (cms)  
* father height (cms)  
  
For further details about these two methods, their protocols and calculations see the reference section at the bottom of this page.  


## Installation

```
#Install from CRAN 
install.packages("matuR")

  
#Install the development version from GitHub  
install.packages("devtools")
devtools::install_github("josedv82/matuR")
```

## Data

#### User Data

Use this template for data collection. Ensure that all fields have information. Some fields require a double measurement to calculate the average.

**{matuR}** runs both (age @ PHV and Khamis-Roche) methods together on the same dataset.

[Data Template](https://github.com/josedv82/matuR/blob/master/man/images/template.xlsx)

#### Demo Data

**{matuR}** comes with three sample datasets for users to familiarize with the package. The athletes are not real. `data_sample` has one row per athlete, `data_visits` has several visits for each, and `data_academy` is a larger squad with test results.

```
library(matuR)

data_sample
data_visits
data_academy
```

## Usage

For a full guide with examples and plots, install the package with its guide and open it:

```
devtools::install_github("josedv82/matuR", build_vignettes = TRUE)
vignette("guide", package = "matuR")
```

#### Data Frames:

The two main functions within the package are *`maturation_cm()`* and *`maturation_in()`*. Both functions perform the same calculations and return the same data. Users can choose one or the other one depending on which units they wish to explore the results. The function takes the raw data from the template and performs the Khamis-Roche and Mirwarld calculations returning a dataframe that users can manipulate for further analysis.

```
library(matuR)

maturation_cm(data_sample)
```

The first five athletes:

| Athlete | Gender | Testing Date | Birth Year | Quarter | Age | Height (CM) | Estimated Adult Height (CM) | % Adult Height | Remaining Growth (CM) | Maturity Offset (years) | Age @ PHV | Maturity Category |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Athlete 01 | Male | 2025-09-15 | 2014 | Q2 | 11.3 | 148.6 | 181.1 | 82.1 | 32.4 | -2.3 | 13.6 | Pre-Pubertal |
| Athlete 02 | Male | 2025-09-15 | 2013 | Q3 | 12.1 | 171.1 | 191.1 | 89.5 | 20.0 | -0.4 | 12.5 | Early Pubertal |
| Athlete 03 | Male | 2025-09-15 | 2013 | Q1 | 12.6 | 159.6 | 185.7 | 85.9 | 26.1 | -1.0 | 13.6 | Early Pubertal |
| Athlete 04 | Male | 2025-09-15 | 2012 | Q3 | 13.0 | 153.4 | 177.1 | 86.6 | 23.7 | -1.3 | 14.3 | Early Pubertal |
| Athlete 05 | Male | 2025-09-15 | 2012 | Q2 | 13.4 | 152.8 | 171.1 | 89.3 | 18.3 | -1.1 | 14.5 | Early Pubertal |

#### Plots

**{matuR}** provides a few plotting options:

Predicted Adult Height Plot (note the two options depending on cms or inches)

```
plot_predicted_height_cm(data_sample)
plot_predicted_height_in(data_sample)
```
<img src="man/images/estimated_adult_height.png" width="600" />

Time to PHV Dumbell Plot

```
plot_time_phv(data_sample)
```
<img src="man/images/time_to_phv.png" width="600" />

Maturity Offset Plot

```
plot_maturity_offset(data_sample)
```
<img src="man/images/maturity_offset.png" width="600" />

Plot the current and predicted height for one athlete against normal growth curves. The same function is available for females.
```
plot_growth_male(data_sample, "Athlete 08")
plot_growth_female(data_sample, "Athlete 18")
```
<img src="man/images/plot_growth.png" width="600" />

Plot % of Adult Height highlighted by Maturity Stages

```
plot_puberty_stages(data_sample)
```
<img src="man/images/puberty_stages.png" width="600" />

#### Comparing PHV Methods

`maturity_offset()` estimates age at PHV with up to four methods: Mirwald, Moore 1 (sitting height), Moore 2 (standing height) and the Fransen maturity ratio. Moore 1 and Fransen are for males only. Fransen is very sensitive to sitting height, so check that measurement if it is far from the others.

```
maturity_offset(data_sample)
plot_phv_methods(data_sample)
```
<img src="man/images/phv_methods.png" width="600" />

#### Biological Age and Timing

`maturity_timing()` compares each athlete with the average child of the same age: biological age, early, on time or late maturation, and height percentile.

```
maturity_timing(data_sample)
plot_biological_age(data_sample)
```
<img src="man/images/biological_age.png" width="600" />

#### Bio-Banding

`bio_bands()` groups athletes by % of adult height. Choose a published set of bands or use your own cut-offs. Borderline athletes are marked, because the error in predicted height could move them to the next band.

```
bio_bands(data_sample, bands = "phv")
bio_bands(data_sample, bands = c(87, 93))
plot_bio_bands(data_sample)
```
<img src="man/images/bio_bands.png" width="600" />

#### Growth Over Time

With several visits per athlete, `growth_rate()` calculates growth in cms and kgs per year, and marks fast and slow growth. `sitar_phv()` estimates age at PHV from the athlete's own heights, and needs at least 3 visits over 1 year. It is best for confirming when PHV happened: before PHV it is no more accurate than the methods above.

```
growth_rate(data_visits)
sitar_phv(data_visits)
plot_growth_rate(data_visits)
```
<img src="man/images/growth_rate.png" width="600" />

The other functions expect one row per athlete. Use `latest_visit()` to keep the most recent.

```
maturation_cm(latest_visit(data_visits))
```

#### Parents' Heights

People tend to say they are taller than they are. If parents' heights were reported instead of measured, correct them first:

```
maturation_cm(adjust_parent_heights(data_sample))
```

#### Athlete Report

`athlete_report()` puts the main results for one athlete on a single page, ready to print or share.

```
athlete_report(data_visits, "Athlete 05", file = "athlete_05.pdf")
```
<img src="man/images/athlete_report.png" width="500" />

#### Selection Bias

`selection_bias()` shows whether a squad has more athletes born early in the selection year, or more early maturers, than expected.

```
selection_bias(data_academy)
plot_selection_bias(data_academy)
```
<img src="man/images/selection_bias.png" width="600" />

#### Test Scores Adjusted for Maturity

`adjusted_scores()` compares test scores with what is expected for the athlete's age, and for their age and maturity. It needs at least 20 athletes of the same gender.

```
tests <- c("Jump (CM)", "Sprint 30 M (S)")
adjusted_scores(data_academy, tests, lower_is_better = "Sprint 30 M (S)")
plot_adjusted_scores(data_academy, tests, lower_is_better = "Sprint 30 M (S)")
```
<img src="man/images/adjusted_scores.png" width="600" />

## Considerations

It is beyond the scope of this package to discuss some of the pros and cons of using these methods. However, users should be aware of aspects regarding validity and reliability to better interpret results. Likewise, these methods have been validated in very specific populations, therefore professionals using it with athletes from different countries and ethnicities should be cautious when interpreting results. 

Finally, please ensure accuracy of the athlete's height, weight, sitting height and their parent's height for better results. 

## Acknowledgement

I'd like to thank [Jorge Arede](https://www.researchgate.net/profile/Jorge_Arede) for his contribution and valuable feedback.

## References
The methods behind the calculations implemented as part of the functions in this package rely heavily on the following research:

* Khamis, H. J., & Roche, A. F, 1994. Predicting adult height without using skeletal age: The Khamis-Roche method. Pediatrics, 94, 504–507 [Link](https://pubmed.ncbi.nlm.nih.gov/7936860/). Weight coefficients as corrected in the erratum: Pediatrics, 1995, 95(3), 457  

* Mirwald, R.L., Baxter-Jones, A.D.G., Bailey, D.A., & Beunen, G.P., 2002. An assessment of maturity from anthropometric measurements. Medicine and Science Sports Exercise, 34,4, pp. 689–694. [Link](https://pubmed.ncbi.nlm.nih.gov/11932580/)

* Moore, S.A., McKay, H.A., Macdonald, H., Nettlefold, L., Baxter-Jones, A.D.G., Cameron, N., & Brasher, P.M.A., 2015. Enhancing a somatic maturity prediction model. Medicine and Science in Sports and Exercise, 47(8), 1755-1764.

* Fransen, J., et al., 2018. Improving the prediction of maturity from anthropometric variables using a maturity ratio. Pediatric Exercise Science, 30(2), 296-307. [Link](https://doi.org/10.1123/pes.2017-0009)

* Cole, T.J., Donaldson, M.D.C., & Ben-Shlomo, Y., 2010. SITAR: a useful instrument for growth curve analysis. International Journal of Epidemiology, 39(6), 1558-1566.

* Tuddenham, R.D., & Snyder, M.M., 1954. Physical growth of California boys and girls from birth to eighteen years. University of California Publications in Child Development, 1, 183-364.

* Epstein, L.H., Valoski, A.M., Kalarchian, M.A., & McCurley, J., 1995. Do children lose and maintain weight easier than adults: a comparison of child and parent weight changes from six months to ten years. Obesity Research, 3(5), 411-417. [Link](https://doi.org/10.1002/j.1550-8528.1995.tb00170.x)

* Hill, M., Scott, S., Malina, R.M., McGee, D., & Cumming, S.P., 2020. Relative age and maturation selection biases in academy football. Journal of Sports Sciences, 38(11-12), 1359-1367. [Link](https://doi.org/10.1080/02640414.2019.1649524)

* Owen, C., Till, K., Phibbs, P., et al., 2023. A multidimensional approach to identifying the physical qualities of male English regional academy rugby union players. European Journal of Sport Science, 23(2), 178-188. [Link](https://doi.org/10.1080/17461391.2021.2023658)

* Sean P. Cumming, Rhodri S. Lloyd, John L. Oliver, Joey C. Eisenmann & Robert M. Malina, 2017. Bio-banding in Sport: Applications to competition, talent identification and strength and conditioning of youth athletes, National Strength and Conditioning Association, vol.39, 2 [Link](https://journals.lww.com/nsca-scj/Abstract/2017/04000/Bio_banding_in_Sport__Applications_to_Competition,.6.aspx)

* Johnson DM, Williams S, Bradley B, Sayer S, Fisher JM. Growing pains : Maturity associated variation in injury risk in academy football. Eur J Sport Sci . 2019:1–9. [Link](https://www.tandfonline.com/doi/abs/10.1080/17461391.2019.1633416)

## Cite

```
citation("matuR")

To cite package ‘matuR’ in publications use:

  Jose Fernandez (2020). matuR: Athlete Maturation and Biobanding. R package version 0.0.0.9000.
  https://github.com/josedv82/matuR

A BibTeX entry for LaTeX users is

  @Manual{,
    title = {matuR: Athlete Maturation and Biobanding},
    author = {Jose Fernandez},
    year = {2020},
    note = {R package version 0.0.0.9000},
    url = {https://github.com/josedv82/matuR},
  }
```

