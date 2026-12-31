# matuR 0.1.0

Results differ from 0.0.1.0. Please recalculate any stored predictions.

## Corrected calculations

* Khamis-Roche: the weight coefficients now use the corrected values (Pediatrics, 1995, 95(3), 457). Most were 10 times too small, and the one for males aged 5 had the wrong sign. Predicted adult heights were generally too high, and % adult height too low, most of all for younger girls. Some athletes will change maturity category.
* Mirwald: the leg length by sitting height coefficient for males is now 0.0002708 (was 0.0002728).
* Maturity offset and age at PHV now use exact age. Age was previously rounded to the nearest half year, which is only needed for the Khamis-Roche coefficients. The `Age` column is now shown to one decimal.
* Values are no longer rounded between steps, only in the final table.
* `plot_predicted_height_cm()` and `plot_predicted_height_in()` now draw the full reported error (2.1 inches either side for males, 1.7 for females). It was previously halved.

## Input handling

* `Gender` now accepts `"M"`, `"F"` and any letter case. Other values are an error. Previously anything other than `"Male"` was calculated as female.
* Athletes with missing measurements, or outside the ages covered by Khamis-Roche, are kept with `NA` results and a warning. Previously they were dropped silently.
* Blank cells in extra columns no longer remove athletes.
* Missing columns, text in numeric columns and testing dates before the date of birth now give clear errors.

## Other

* Added tests.
