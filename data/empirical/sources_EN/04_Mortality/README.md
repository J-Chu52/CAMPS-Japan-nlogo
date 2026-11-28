# Mortality

Historical demographic input.

Japanese Mortality Database, National Institute of Population and Social Security Research (Japan, all scenarios except the three country comparators).

United Nations, World Population Prospects 2024, UN Data Portal indicator 79, "Age specific mortality rate m(x,n) - abridged", both sexes, medium variant (India, China and Finland in the demographic counterfactual). The model uses the 1990–1999 mean for each 5-year age group from 15–19 to 100+. The stored quarterly values equal that mean divided by four to within 0.1 per cent (checked against the Data Portal on 28 November 2026).

Convert an annual age-specific death probability q to a quarterly probability as 1 − (1 − q)^(1/4). See the death rate sheet and real death prob.csv in data/empirical/ of the code repository.

## Source links recorded in the working materials

- https://www.ipss.go.jp/p-toukei/JMD_004_002/13/index-en.html
- https://population.un.org/dataportal/data/indicators/79/locations/156,246,356/start/1990/end/1999/table/pivotbyage

The file inventory retains original titles and SHA-256 identifiers so a reader with the source collection can locate the exact evidence.
