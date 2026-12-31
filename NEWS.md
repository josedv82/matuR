# matuR 0.1.0

Results differ from 0.0.1.0. Please recalculate any stored predictions.

## Corrected calculations

* Khamis-Roche: the weight coefficients now use the corrected values (Pediatrics, 1995, 95(3), 457). Most were 10 times too small, and the one for males aged 5 had the wrong sign. Predicted adult heights were generally too high, and % adult height too low, most of all for younger girls. Some athletes will change maturity category.
* Mirwald: the leg length by sitting height coefficient for males is now 0.0002708 (was 0.0002728).
* Maturity offset and age at PHV now use exact age. Age was previously rounded to the nearest half year, which is only needed for the Khamis-Roche coefficients. The `Age` column is now shown to one decimal.
* Values are no longer rounded between steps, only in the final table.
* `plot_predicted_height_cm()` and `plot_predicted_height_in()` now draw the full reported error (2.1 inches either side for males, 1.7 for females). It was previously halved.

## Plots

* All plots and the athlete report have a new design, with clearer labels, legends and colours that are easier to tell apart with colour blindness. They are still `ggplot` objects, so you can change them.
* Plots of predicted height and maturity offset now show each value. The growth chart shows the likely range of the predicted adult height.
* `plot_biological_age()` and `plot_puberty_stages()` name fewer athletes when there are more than 30, so the points can be read.
* `plot_puberty_stages()` names every athlete in squads of up to 30. Most names were previously missing.
* Axes widen when an athlete falls outside the default range, instead of hiding them.
* `plot_growth_male()` and `plot_growth_female()` give an error if the athlete is not in the data or is of the other gender.

## New functions

* `maturity_offset()` compares age at PHV from four methods: Mirwald, Moore 1, Moore 2 and the Fransen maturity ratio. `plot_phv_methods()` shows where they disagree.
* `maturity_timing()` gives biological age, early, on time or late maturation, and height percentiles. `plot_biological_age()` shows biological against chronological age.
* `bio_bands()` groups athletes with several published sets of bands or your own, and marks borderline athletes. `plot_bio_bands()` shows the groups.
* `growth_rate()` calculates growth in cms and kgs per year from repeated visits, and marks fast and slow growth.
* `sitar_phv()` estimates age at PHV from each athlete's own heights over time, with the SITAR method. `plot_growth_rate()` shows measured and fitted growth together.
* `adjust_parent_heights()` corrects parents' heights that were reported instead of measured.
* `latest_visit()` keeps the most recent row for each athlete.
* `athlete_report()` draws a one-page summary for one athlete, or saves it as a PDF.
* `selection_bias()` and `plot_selection_bias()` show whether a squad has more athletes born early in the selection year, or more early maturers, than expected.
* A guide with examples of everything, in the README and in `vignette("guide", package = "matuR")`. It includes a section on which injuries to watch for at each stage of growth.

## Sample data

* `data_sample` is a new set of 20 invented athletes. The previous one had unrealistic proportions, such as very short sitting heights.
* `data_visits` is new, with six of the same athletes measured every 6 months.
* `data_academy` is new, with a squad of 90 invented athletes.

## Input handling

* `Gender` now accepts `"M"`, `"F"` and any letter case. Other values are an error. Previously anything other than `"Male"` was calculated as female.
* Athletes with missing measurements, or outside the ages covered by Khamis-Roche, are kept with `NA` results and a warning. Previously they were dropped silently.
* Blank cells in extra columns no longer remove athletes.
* Missing columns, text in numeric columns and testing dates before the date of birth now give clear errors.

## Other

* Added tests, and automated checks on GitHub.
* ggplot2 3.4.0 or later is now required. tidyr is no longer needed.
