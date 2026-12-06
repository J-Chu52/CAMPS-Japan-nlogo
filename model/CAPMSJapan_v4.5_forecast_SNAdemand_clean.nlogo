;; Baseline revision 2026-11-09: firm entry and exit after setup are fully
;; endogenous. Historical covered-establishment counts are validation data only.
extensions [array]

globals [
  senior-retention-path   ;; v4.5 forecast: annual continuation ratios of EPI insured at ages 65-69, 2025-2050 (2024 valuation)
  entrant-schedule
  ;; v4.5 forecast (2024-2050)
  cohort-rates-path slide-path forecast-mortality-path minimum-wage cpi-at-min-wage-revision cpi-at-pension-revision
  theta-current vu-ref vu-acc cov-year-open cov-year-benefits cov-annual cum-slide wage-at-pension-revision wage-norm-q cpi-year-start cpi-obs-base exp-price-q theta-acc theta-prev-year unmet-acc budget-acc unmet-share g-y0 g-lf0 g-prod0 lag-inflation0 lag-inflation-obs subsidy-share-path pension-subsidy wage-g-prev
  policy-enrolment    ;; 2009-2018: persons per tick (per n*) enrolled by coverage policy (JPS enrolment drive; Oct-2016 extension)
  early-pension-age   ;; statutory earliest start of the old-age EPI benefit: 60 in both windows (2009-2018: 特別支給の老齢厚生年金)
  min-qualifying-quarters ;; covered quarters needed for an old-age (老齢) Employees' Pension benefit: 80 = 20 years
  cohort-rates        ;; net quarterly coverage-change rates by age bin 25-29 ... 90-94, fixed at tick 0 from the cohort change before the window
  entry-age-points    ;; optional [model age, share] list of single entry ages (used in 2009-2018)
  entry-age-profile   ;; shares of new entrants entering at real ages 15-19, 20-24, 25-29 (model age bins 0-20, 20-40, 40-60)
  exit-schedule
  noncovered-pool-dist
  full-career-covered-quarters
  pol-attempts
  pol-matched
  pol-blocked
  death-credit

  ;; ===== 场景与人口 =====
  retirement-age
  pension-system
  household-count
  firm-count
  historical-establishment-counts
  historical-initial-firms-per-scale
  firm-entries-this-tick
  permanent-firm-exits-this-tick
  permanent-firm-exits-last-tick
  firm-entry-opportunity
  firm-entry-labor-signal
  firm-entry-labor-growth-signal
  firm-entry-demand-signal
  firm-entry-growth-signal
  firm-entry-profit-signal
  firm-entry-credit-signal
  gdp-growth-history
  previous-covered-labor-force
  startup-base-rate
  startup-replacement-rate
  startup-max-rate
  startup-workers-per-firm
  startup-opportunity-stock
  firm-closures-this-tick
  max-lifespan
  contract-duration
  youth-age-limit

  ;; ===== 初始化参数 =====
  kappa
  phi
  ini-price
  ini-wage
  ini-productivity
  ini-production
  ini-savings
  initial-inventory-ratio
  initial-young-unemp
  initial-old-unemp
  buffer-periods
  reserve-years

  ;; ===== 场景行为参数 =====
  reorg-prob
  consumer-choice
  job-application
  job-match-probability
  theta-path
  firm-density0   ;; v4.3: firms per covered working-age person at the start of the run
  insured-index   ;; EPI insured persons relative to the start (MHLW 第2-2-1表 / 02 data), quarterly interpolation
  cov0
  dividend-pool   ;; firm cash above the cash buffer, paid out to households next quarter
  div-per-hh
  wealth-consumption-cap
  basic-pension-overhead-rate
  category3-exit-hazard

  ;; ===== 税率与利率 =====
  tau-w
  tau-pi
  savings-return-rate
  policy-rates

  ;; ===== 运行时长控制 =====
  max-ticks
  theory-burn-in

  ;; ===== 时间序列数据（外生输入） =====
  productivity-growth-rates
  wage-increase-rates
  deposit-rates
  ;; lend-rates   ;; not used: firm loan rates = policy rate + risk premium
  paygo-rates
  pension-annual-returns
  age-distributions
  death-prob
  birth-rates-list

  ;; ===== 真实数据（用于plot对比） =====
  real-rgdp-growth
  real-unemp
  real-young-unemp
  real-old-unemp
  real-pension-growth
  real-inflation

  ;; ===== 市场价格与CPI =====
  mpc-income-baseline
  mpc-wealth-baseline
  market-price
  previous-market-price
  base-price
  cpi
  previous-cpi
  inflation
  price-adjustment
  consumption-tax-index


  ;; ===== GDP =====
  nominal-gdp
  real-gdp
  previous-real-gdp
  gdp-growth


  ;; ===== 劳动力市场 =====
  total-workers
  average-wage
  avg-income
  young-unemployment
  old-unemployment
  total-unemployment
  avg-young-unemployment
  avg-old-unemployment
  total-vacancies
  vacancy-rate
  previous-unemployment
  delta-unemployment

  ;; ===== 当前金融状态与财政 =====
  credit-threshold
  default-tolerance
  bankruptcies-this-tick
  loan-index
  initial-total-loans

  ;; ===== 养老金 =====
  pension-growth
  annual-pension-growth
  previous-year-pension-balance
  pension-contributions
  pension-benefits
  pension-balance-history
  neutral-paygo-base-rate
  neutral-initial-employment-rate

  ;; ===== 其他 =====
  total-demand
  tracked-firm

  ;; ===== death =====
  deaths-15-19  deaths-20-24  deaths-25-29  deaths-30-34
  deaths-35-39  deaths-40-44  deaths-45-49  deaths-50-54
  deaths-55-59  deaths-60-64  deaths-65-69  deaths-70-74
  deaths-75-79  deaths-80-84  deaths-85-89  deaths-90-94
  deaths-95-99  deaths-100plus

]

breed [households household]
breed [firms firm]
breed [banks bank]
breed [governments government]

households-own [
  senior?   ;; v4.5 forecast (senior-work = "on"): aged 65-69 and still in the covered labour force (EPI insured to age 70)
  pension-log-index   ;; v4.5 forecast: cumulative log revision of a retiree's benefit (price indexation less macro slide); 0 in the historical windows
  just-laid-off?  ;; dismissed after this tick's labour market (financial firing or bankruptcy)
  age
  employed?
  income
  savings
  pension
  lifetime-wages
  initial-wage
  preferred-firm
  actual-consumption
  visited-firms
  employer
  contract-end
  young?
  pool-origin     ;; "category-3" for the initial non-covered pool, "exit" for agents who left coverage, "" otherwise
  covered-employment-quarters ;; quarters spent employed inside the scheme; the basis of the pro-rata pension
  policy-eligible? ;; within the initial pool, the share working 20 hours a week or more, i.e. the candidates for the 2016 extension
  initial-category3? ;; persistent origin flag; unlike pool-origin it is not erased after a successful coverage transition
  covered?        ;; true = inside the Employees' Pension population; false = working outside coverage (self-employment, non-regular work) or out of the labour force
]

firms-own [
  ulc-prev   ;; v4.5 test: normal unit labour cost of the previous quarter (cost-pricing)
  ulc-hist   ;; v4.5 test: last four quarters of normal unit labour cost
  workers
  production-target
  production-capacity
  production
  inventories
  price
  average-cost
  wage-offer
  debt
  cash
  profits
  equity
  productivity
  missed-payments
  payment-record
  credit-rating
  actual-loan
  firm-interest-rate
  leverage
  sales
  revenue
  vacancies
  size-factor ;规模因子
  firm-kappa;
  liquidating?
  will-reorganize?
]

banks-own [
  total-loans
  bad-debt
  previous-bad-debt
  profit
  loans-portfolio
  total-deposits
]

governments-own [
  fiscal-balance
  tax-income
  pension-expenditure
  pension-balance
  recapitalization-tax
]

to-report forecast-mode?
  report simulation-period = "2024-2050"
end

to-report obs-2025?
  ;; 2025 treated as an observed year: CPI, wages, FY2025 return and the FY2025-26 benefit revisions are inputs
  report forecast-mode? and member? inputs-2025 ["observed" "observed 2025-26"]
end

to-report obs-2026?
  ;; 2026 also observed (data published to Nov 2026): CPI, wages, FY2026 first-half return
  report forecast-mode? and inputs-2025 = "observed 2025-26"
end

to-report endogenous-wage?
  ;; v4.5: firm-level wage rule. Always in the 2024-2050 forecast; in the historical windows only for the wage back-test.
  report forecast-mode? or wage-mode != "exogenous (observed)"
end

to-report theory-neutral-mode?
  report run-mode = "theory-neutral long run (1000 ticks; burn-in 400)"
end

to setup
  ;; ===== Guard: the theory-neutral long run is defined and reported only under
  ;; the 1994-2003 selection, so that the simulation-period value recorded in
  ;; BehaviorSpace output is unambiguous. =====
  if theory-neutral-mode? and simulation-period != "1994-2003" [
    error (word
      "Theory check only in period 1994-2003. "
      "run-mode is set to the theory-neutral long run, but simulation-period is "
      simulation-period
      ". Set simulation-period to 1994-2003, or switch run-mode back to historical (40 ticks).")
  ]

  clear-all
  set entrant-schedule []
  set entry-age-profile [0.060 0.940 0]   ;; 1994-2003: new cohorts enter at 15-24 (uniform within each five-year bin), shares from the FY1992->FY1994 EPI cohort net entry at 15-19 / 20-24; older ages follow cohort-rates
  ;; 2009-2018: entry ages from new-graduate hires by education in 2008 (MHLW Survey on Employment Trends, Table 6): [model start age, share]
  set entry-age-points ifelse-value simulation-period = "2009-2018" [ [[0 0.036] [12 0.345] [20 0.222] [28 0.398]] ] [ [] ]
  set min-qualifying-quarters 80
  set early-pension-age 180
  set policy-enrolment []   ;; no exogenous enrolment counts are fed in
  set cohort-rates (ifelse-value simulation-period = "2009-2018" [ [0.00112 0.00188 0.00330 0.00337 0.00108 -0.00188 -0.01892 0.00000 0.00115 -0.00105 -0.00190 -0.00203 0.00000 0.00000] ] [ [-0.00330 -0.00330 -0.00240 -0.00240 0.00280 0.00280 0.00000 0.00000 0.00359 -0.00118 -0.00266 -0.00652 0.00000 0.00000] ])  ;; FY2003->FY2008 / FY1992->FY1994 EPI cohort change, net of mortality
  set exit-schedule []
  set noncovered-pool-dist []
  ;; Firm entry after setup is fully endogenous. The observed establishment
  ;; series is retained only as an external validation target. New firms respond
  ;; to lagged labour slack, demand pressure, GDP growth, incumbent profitability
  ;; and bank funding. The initial firm stock remains a period initial condition.
  set firm-entries-this-tick 0
  set permanent-firm-exits-this-tick 0
  set permanent-firm-exits-last-tick 0
  set firm-entry-opportunity 0
  set firm-entry-labor-signal 0
  set firm-entry-labor-growth-signal 0
  set firm-entry-demand-signal 0
  set firm-entry-growth-signal 0
  set firm-entry-profit-signal 0
  set firm-entry-credit-signal 1
  set gdp-growth-history n-values 4 [0]
  ;; SME Agency (中小企業白書) empirical entry rate calibration: Japan's annual
  ;; establishment entry rate (開業率) averages 4.5%-5.0% annually (~1.1%-1.25% quarterly).
  ;; Calibrating base and max quarterly entry rates avoids front-loaded entry rushes
  ;; and sustains steady SME job creation across the entire 10-year horizon.
  set startup-base-rate 0.025
  set startup-replacement-rate 0.8
  set startup-max-rate 0.015
  ;; Common structural scale in both periods: calibrated to the structural empirical
  ;; average of ~13.5 regular workers per establishment across SME Agency (中小企業白書)
  ;; and MHLW covered establishment statistics (reflecting service/care expansion).
  set startup-workers-per-firm 13.5
  set startup-opportunity-stock 0
  set firm-closures-this-tick 0
  ;; A full pension needs 40 years of covered employment (160 quarters), the 480-month benchmark
  ;; of the Japanese scheme. It is the same in both windows and is deliberately not tied to the
  ;; retirement age, which differs between them (180 and 200 ticks).
  set full-career-covered-quarters 160
  set pol-attempts 0
  set pol-matched 0
  set pol-blocked 0
  set death-credit n-values 10 [0]

  set pension-system "PAYGO"
  set tau-pi profit-tax-rate
  set phi credit-memory-window
  set contract-duration contract-length
  set basic-pension-overhead-rate 0.55
  ;; Category III hazard to non-covered pool: unified to 0.50 (2009-2018 active; 1994 has no Category III)
  set category3-exit-hazard 0.50
  set max-lifespan 360
  set youth-age-limit 40

  ;; ===== run-mode decides the experimental horizon =====
  ;; Historical mode reproduces the selected ten-year Japanese window.
  ;; Theory-neutral mode starts from a synthetic economy at tick 0; it never
  ;; replays a Japanese historical path. Ticks 0-399 are warm-up observations.
  ifelse theory-neutral-mode? [
    set max-ticks 1000
    set theory-burn-in 400
  ][
    set max-ticks 40
    set theory-burn-in 0
  ]



ifelse theory-neutral-mode? [
  ;; Do not enter either empirical calibration branch. This makes the neutral
  ;; experiment independent of simulation-period by construction, rather than
  ;; loading a Japanese path first and overwriting it afterwards.
  setup-theory-neutral-configuration
][
ifelse member? simulation-period ["1994-2003" "1994-2003 uniform" "1994-2003 Japan total" "1994-2003 India" "1994-2003 China" "1994-2003 Finland"] [
    set household-count 513 * n*   ;; insured under 60 / (1 - u) + 老齢 holders 60+, 73.27 thousand persons per agent
    ;; MHLW 2024report2, Table 2-2-1 (chapter PDF p.16 / printed p.84),
    ;; Employees' Pension covered establishments at each fiscal year-end, thousands.
    ;; The series is retained only for ex-post validation. It does not determine
    ;; entry or exit after setup. The 1994 initial scale (28.0) is calibrated with
    ;; the initial population including the unemployed.
    set historical-establishment-counts [1587 1606 1652 1703 1691 1683 1674 1651 1629 1618]
    set historical-initial-firms-per-scale (ifelse-value simulation-period = "1994-2003" [28.0] [25])
    set firm-count round (historical-initial-firms-per-scale * n*)
    set kappa ini-debt-equity-level    ;; κ0 初始债务/股权比（Table 5），1994年日本企业杠杆水平
    set retirement-age retirement-ages            ;; model age 180 = real age 60 (age 0 = real age 15, one tick = one quarter)
    set buffer-periods ini-firm-cash-level  ;; B0 企业初始现金缓冲期数（Table 5），1994年适度保守
    set reserve-years 5.5                ;; FY1994 積立度合: FY1993 year-end reserve 978,705 / FY1994 real expenditure 179,316 = 5.458, published 5.5. MHLW (2024f) 令和6年財政検証結果レポート, Table 2-2-14, printed p.102 (chapter PDF p.34). Previously 3.5 = 978,705/280,628 (total expenditure)
    set wealth-consumption-cap 0       ;; 0表示不设财富消费上限，允许household自由动用储蓄

    set initial-inventory-ratio ini-inventory-level   ;; I0 初始库存比（Table 5），反映泡沫后库存积压
    set reorg-prob        reorganization-prob          ;; 破产企业95%概率重组而非永久死亡，反映日本僵尸企业现象
    set consumer-choice   consumer-choices            ;; 每个消费者每期访问3家企业（含preferred firm）
    set job-application   job-applications            ;; 每个求职者每期申请3家企业

    set ini-price         ini-price-level         ;; 初始价格水平，略高于工资以反映1994年实际价格
    set ini-wage          1.00         ;; 基准工资，归一化为1
    set ini-productivity  1.00         ;; 初始单位劳动生产率，归一化为1
    set ini-production    ini-production-level         ;; 初始季度产量（单位：工资单位），对应约15-16名工人
    set ini-savings       ini-wage * ini-savings-level ;; S0 初始储蓄 = N 个季度工资（Table 5）
    set price-adjustment price-adjustments

    set mpc-income-baseline mpc-income
    set mpc-wealth-baseline mpc-wealth

    set credit-threshold credit-thre
    set default-tolerance default-tole

    set real-rgdp-growth  [
    0           -0.005347673  0.011494129  -0.003957873  ; 1994 I-IV
    0.010904365  0.009578850  0.011701146   0.002455290  ; 1995 I-IV
    0.008321189  0.012613091  0.001220142   0.011196363  ; 1996 I-IV
    0.002392138 -0.007276474  0.001889741   0.000395391  ; 1997 I-IV
    -0.012328544 -0.004191365  0.001726302   0.008057437  ; 1998 I-IV
    -0.013900295  0.003974216  0.005282880   0.000369111  ; 1999 I-IV
    0.017216576  0.004503395  0.000235412   0.009746889  ; 2000 I-IV
    0.007321953 -0.007428564 -0.010873785  -0.003431871  ; 2001 I-IV
    0.001642769  0.008086376  0.003223503   0.002783040  ; 2002 I-IV
    0.000578037  0.006797748  0.003055732   0.010929121  ; 2003 I-IV
    ]

    ;; Real covered employee unemployment rate, 1994–2003 (MHLW Employment Insurance Annual Reports FY1994–2003)
    ;; 100% 官方一手厚劳省雇用保险基本手当受给率实绩 (FY1994-FY2003)
    set real-unemp [
    0.0230 0.0230 0.0230 0.0230   ; 1994 I-IV (MHLW FY1994: 2.30%)
    0.0248 0.0248 0.0248 0.0248   ; 1995 I-IV (MHLW FY1995: 2.48%)
    0.0249 0.0249 0.0249 0.0249   ; 1996 I-IV (MHLW FY1996: 2.49%)
    0.0265 0.0265 0.0265 0.0265   ; 1997 I-IV (MHLW FY1997: 2.65%)
    0.0311 0.0311 0.0311 0.0311   ; 1998 I-IV (MHLW FY1998: 3.11%)
    0.0315 0.0315 0.0315 0.0315   ; 1999 I-IV (MHLW FY1999: 3.15%)
    0.0301 0.0301 0.0301 0.0301   ; 2000 I-IV (MHLW FY2000: 3.01%)
    0.0325 0.0325 0.0325 0.0325   ; 2001 I-IV (MHLW FY2001: 3.25%)
    0.0310 0.0310 0.0310 0.0310   ; 2002 I-IV (MHLW FY2002: 3.10%)
    0.0285 0.0285 0.0285 0.0285   ; 2003 I-IV (MHLW FY2003: 2.85%)
    ]

    set real-pension-growth [
    0.0681 0.0696 0.0594 0.0616 0.0405
    0.0302 0.0154 -0.0167 -0.0188 0.0291
    ]

    set real-inflation [
    0.63 -0.19 0.03 0.47   ; 1994 I-IV
    -0.20 -0.30 0.00 -0.03 ; 1995 I-IV
    0.03 -0.03 0.20 0.03   ; 1996 I-IV
    0.30 -0.08 0.33 -0.03  ; 1997 I-IV
    0.23 -0.13 -0.30 -0.17  ; 1998 I-IV
    -0.43 -0.23 -0.07 -0.30; 1999 I-IV
    0.03 -0.19 -0.16 -0.13 ; 2000 I-IV
    -0.03 -0.46 -0.23 -0.36 ; 2001 I-IV
    -0.33 0.03 -0.13 -0.10 ; 2002 I-IV
    -0.07 0.07 -0.13 -0.20 ; 2003 I-IV
    ]

    ;; 消费税制度价格楔子：1997Q2 (Tick 13) 消费税 3%->5%，总务省/日银官方估计直接推升 CPI 约 1.5%
    set consumption-tax-index sentence (n-values 13 [1.000]) (n-values 27 [1.015])
    set insured-index [1.00068 1.00136 1.00204 1.00273 1.00325 1.00377 1.00429 1.00481 1.00627 1.00773 1.0092 1.01066 1.01059 1.01052 1.01045 1.01038 1.00647 1.00256 0.99864 0.99473 0.99109 0.98744 0.9838 0.98015 0.97794 0.97573 0.97352 0.9713 0.96659 0.96187 0.95715 0.95244 0.95059 0.94875 0.9469 0.94506 0.94488 0.9447 0.94453 0.94435]
    set theta-path [0.65 0.64 0.64 0.64 0.65 0.63 0.62 0.63 0.66 0.7 0.72 0.74 0.74 0.74 0.73 0.68 0.6 0.54 0.5 0.48 0.48 0.47 0.47 0.49 0.53 0.57 0.61 0.65 0.64 0.61 0.58 0.52 0.51 0.53 0.55 0.57 0.59 0.61 0.65 0.73]

    ;; JPC/JAMP real labour productivity per person employed (JAMP02_2026). Each observed annual
    ;; growth rate is converted directly to a quarterly compound rate: (1 + g)^(1/4) - 1. No
    ;; cross-year moving average is applied, so the historical productivity variation is retained.
    set productivity-growth-rates [
      0.002035493615 0.002035493615 0.002035493615 0.002035493615 ; 1994 (+0.82% annual)
      0.005648600304 0.005648600304 0.005648600304 0.005648600304 ; 1995 (+2.28% annual)
      0.006473370298 0.006473370298 0.006473370298 0.006473370298 ; 1996 (+2.61% annual)
      0.000662841706 0.000662841706 0.000662841706 0.000662841706 ; 1997 (+0.27% annual)
      -0.002822491561 -0.002822491561 -0.002822491561 -0.002822491561 ; 1998 (-1.12% annual)
      0.001133837340 0.001133837340 0.001133837340 0.001133837340 ; 1999 (+0.45% annual)
      0.007988601335 0.007988601335 0.007988601335 0.007988601335 ; 2000 (+3.23% annual)
      0.002034715173 0.002034715173 0.002034715173 0.002034715173 ; 2001 (+0.82% annual)
      0.003436021056 0.003436021056 0.003436021056 0.003436021056 ; 2002 (+1.38% annual)
      0.003988147960 0.003988147960 0.003988147960 0.003988147960 ; 2003 (+1.60% annual)
    ]

    set wage-increase-rates [
      ;; MHLW Basic Survey on Wage Structure 2024 (prelim.), Table 1, general workers, scheduled earnings (thousand JPY).
      ;; quarterly rate = (1 + annual change)^(1/4) - 1, so four quarters compound to the annual change (corrected 2026-11-06).
      0.006430067 0.006430067 0.006430067 0.006430067   ; 1994 (+2.60%, 281.1 -> 288.4)
      0.002504446 0.002504446 0.002504446 0.002504446   ; 1995 (+1.01%, 288.4 -> 291.3)
      0.003670100 0.003670100 0.003670100 0.003670100   ; 1996 (+1.48%, 291.3 -> 295.6)
      0.002779325 0.002779325 0.002779325 0.002779325   ; 1997 (+1.12%, 295.6 -> 298.9)
      0.000167238 0.000167238 0.000167238 0.000167238   ; 1998 (+0.07%, 298.9 -> 299.1)
      0.001251410 0.001251410 0.001251410 0.001251410   ; 1999 (+0.50%, 299.1 -> 300.6)
      0.001328024 0.001328024 0.001328024 0.001328024   ; 2000 (+0.53%, 300.6 -> 302.2)
      0.002964948 0.002964948 0.002964948 0.002964948   ; 2001 (+1.19%, 302.2 -> 305.8)
      -0.002626418 -0.002626418 -0.002626418 -0.002626418   ; 2002 (-1.05%, 305.8 -> 302.6)
      -0.000413343 -0.000413343 -0.000413343 -0.000413343   ; 2003 (-0.17%, 302.6 -> 302.1)
    ]

    set productivity-growth-rates map [ g -> g * productivity-growth-scale ] productivity-growth-rates
    set productivity-growth-rates map [ g -> ((1 + g) ^ 4 + productivity-growth-shift / 100) ^ (1 / 4) - 1 ] productivity-growth-rates   ;; sensitivity only: annual shift in percentage points (baseline 0)
    set wage-increase-rates map [ g -> g * wage-growth-scale ] wage-increase-rates
    set wage-increase-rates map [ g -> ((1 + g) ^ 4 + wage-growth-shift / 100) ^ (1 / 4) - 1 ] wage-increase-rates   ;; sensitivity only: annual shift in percentage points (baseline 0)

    set policy-rates [
      1.75 1.75 1.75 1.75
      1.75 1.00 0.5 0.5
      0.5 0.5 0.5 0.5
      0.5 0.5 0.5 0.5
      0.5 0.5 0.5 0.5
      0.5 0.5 0.5 0.5
      0.5 0.5 0.5 0.5
      0.5 0.35 0.25 0.1
      0.1 0.1 0.1 0.1
      0.1 0.1 0.1 0.1
    ]

    ;; 新增：真实定期存款利率（預入金額3百万円未満/1年）
    set deposit-rates [
    1.71 1.80 1.95 2.10   ; 1994
    2.02 1.11 0.54 0.46   ; 1995
    0.45 0.47 0.41 0.29   ; 1996
    0.27 0.29 0.30 0.26   ; 1997
    0.27 0.25 0.25 0.19   ; 1998
    0.17 0.15 0.14 0.14   ; 1999
    0.13 0.13 0.14 0.16   ; 2000
    0.14 0.06 0.05 0.04   ; 2001
    0.04 0.035 0.034 0.032 ; 2002
    0.032 0.032 0.031 0.031 ; 2003
   ]

;;     set lend-rates [
;;       3.000 3.000 3.000 3.000
;;       3.000 2.375 1.875 1.625
;;       1.625 1.625 1.625 1.625
;;       1.625 1.625 1.625 1.625
;;       1.625 1.625 1.583 1.500
;;       1.458 1.375 1.375 1.375
;;       1.375 1.375 1.458 1.500
;;       1.500 1.375 1.375 1.375
;;       1.375 1.375 1.375 1.375
;;       1.375 1.375 1.375 1.375
;;     ]

    set policy-rates map [ r -> max list 0 (r + policy-rate-shift) ] policy-rates
    set deposit-rates map [ r -> max list 0 (r + deposit-rate-shift) ] deposit-rates
;;     set lend-rates map [ r -> max list 0 (r + lend-rate-shift) ] lend-rates

    set paygo-rates [
      0.165  0.165  0.165  0.165
      0.165  0.165  0.165  0.165
      0.1735 0.1735 0.1735 0.1735
      0.1735 0.1735 0.1735 0.1735
      0.1735 0.1735 0.1735 0.1735
      0.1735 0.1735 0.1735 0.1735
      0.1735 0.1735 0.1735 0.1735
      0.1735 0.1735 0.1735 0.1735
      0.1735 0.1735 0.1735 0.1735
      0.1358 0.1358 0.1358 0.1358]
    set pension-annual-returns [
      0.0534 0.0524 0.0499 0.0466 0.0415
      0.0362 0.0322 0.0199 0.0021 0.0491]

;; ===== 初始人口年龄结构（15+岁），按 simulation-period chooser 自动选择 =====
;; 15个bin对应现实15-19...85-89岁5岁组，最后3个bin([300 320][320 340][340 360])
;; 是90+人口按90-94/95-99/100+ 拆分
set age-distributions
  (ifelse-value

    simulation-period = "1994-2003 uniform" [
      ;; ---------- Uniform: 每岁人数密度均匀 ----------
      ;; 设计：18 个 20 岁宽区间，每岁密度约 1.4 人
      ;; - 14 个区间各 28 人 + 4 个高龄区间各 27 人
      ;; - 总人数 = 14×28 + 4×27 = 500（与 baseline 500 完全一致）
      ;; - 退休段（≥180，对应现实 60+）共 220 人，dep ratio ≈ 0.79
      ;; 这是真正"形状均匀"的人口分布，与 baseline 的金字塔形成强对比
      [
        [0 20 28]      [20 40 28]     [40 60 28]
        [60 80 28]     [80 100 28]    [100 120 28]
        [120 140 28]   [140 160 28]   [160 180 28]
        [180 200 28]   [200 220 28]   [220 240 28]
        [240 260 28]   [260 280 28]   [280 300 27]
        [300 320 27]   [320 340 27]   [340 360 27]
      ]
    ]

    simulation-period = "1994-2003 Japan total" [
      ;; v4.3: Japan 1994 whole population aged 15+ (not only Employees' Pension members), UNdata population by
      ;; five-year age group (data/empirical/sources/14), scaled to 500 agents; 90+ split 1/1 over 90-94 and 95-99.
      ;; Entrants and mortality use the Japan 1994 settings below (default branches).
      [
        [0 20 42 ]     [20 40 48 ]     [40 60 41 ]
        [60 80 38 ]    [80 100 38 ]    [100 120 45 ]
        [120 140 48 ]  [140 160 43 ]   [160 180 38 ]
        [180 200 35 ]  [200 220 30 ]   [220 240 21 ]
        [240 260 15 ]  [260 280 11 ]   [280 300 5 ]
        [300 320 1 ]   [320 340 1 ]    [340 360 0 ]
      ]
    ]

    simulation-period = "1994-2003 India" [
      ;; 印度 1994（年轻扩张型人口结构，来自populationpyramid.net / UN WPP，15+人口500模型缩放；90+全部为0）
      [
        [0 20 81 ]     [20 40 72 ]     [40 60 64 ]
        [60 80 57 ]    [80 100 50 ]    [100 120 42 ]
        [120 140 32 ]  [140 160 26 ]   [160 180 23 ]
        [180 200 19 ]  [200 220 14 ]   [220 240 10 ]
        [240 260 6 ]   [260 280 3 ]    [280 300 1 ]
        [300 320 0 ]   [320 340 0 ]    [340 360 0 ]
      ]
    ]

    simulation-period = "1994-2003 China" [
      ;; 中国 1994（UN WPP 2024，经 populationpyramid.net 的五岁组人口；15+按500户模型缩放；入职队列 5-9 岁与 10-14 岁按五岁组均分）
      [
        [0 20 57 ]     [20 40 73 ]     [40 60 72 ]
        [60 80 54 ]    [80 100 51 ]    [100 120 48 ]
        [120 140 33 ]  [140 160 26 ]   [160 180 25 ]
        [180 200 21 ]  [200 220 16 ]   [220 240 12 ]
        [240 260 7 ]   [260 280 4 ]    [280 300 1 ]
        [300 320 0 ]   [320 340 0 ]    [340 360 0 ]
      ]
    ]

    simulation-period = "1994-2003 Finland" [
      ;; 芬兰 1994（UNdata Demographic Statistics 单岁人口，countryCode 246；5-14岁为原始单岁数据无需插值；90+合并计入90-94档；15+按500户模型缩放）
      [
        [0 20 40 ]     [20 40 37 ]     [40 60 44 ]
        [60 80 46 ]    [80 100 48 ]    [100 120 50 ]
        [120 140 51 ]  [140 160 35 ]   [160 180 32 ]
        [180 200 30 ]  [200 220 28 ]   [220 240 23 ]
        [240 260 16 ]  [260 280 12 ]   [280 300 6 ]
        [300 320 2 ]   [320 340 0 ]    [340 360 0 ]
      ]
    ]

    [
      ;; ---------- 默认 / "1994-2003": Baseline 1994 真实日本人口结构 ----------
      [
        ;; Employees' Pension population, start of FY1994 (N = 513; 1 agent = 73.27 thousand): insured persons under 60 grossed up by 1/(1 - u) so that unemployed persons are included (EPI covered employee rates: u = 4.27% ages 15-24, 1.97% ages 25-59, MHLW official covered-employee beneficiary rate FY1994: 2.30%) (age shares: 事業年報 via WINET L116140, mean of FY1992 and FY1994; total FY1993 32,651 thousand) and full-career old-age right holders aged 60+ (WINET L116260/L116270; total FY1993 5,598 thousand). MHLW (2024f) Tables 2-2-1 and 2-2-6
        [0 20 10] [20 40 64] [40 60 63] [60 80 49] [80 100 46] [100 120 58] [120 140 58] [140 160 50] [160 180 40] [180 200 22] [200 220 23] [220 240 14] [240 260 9] [260 280 5] [280 300 2] [300 320 0] [320 340 0] [340 360 0]
      ]
    ])

    set age-distributions map [dist ->
      (list (item 0 dist) (item 1 dist) (round ((item 2 dist) * n*)))
    ] age-distributions

    ;; ===== 出生数据（新增劳动力，对应真实年龄14→5岁），按 simulation-period chooser 自动选择 =====
    ;; 顺序说明：列表第1项 = 现实14岁（1年后满15岁进入模型），最后1项 = 现实5岁（10年后进入模型）
    let base-births
      (ifelse-value
        simulation-period = "1994-2003 India"     [ [18 18 18 19 19 19 20 20 21 21] ]
        simulation-period = "1994-2003 China"     [ [12 12 12 12 12 14 14 14 14 14] ]
        simulation-period = "1994-2003 Finland"   [ [8 8 8 8 8 8 8 7 8 8] ]
        [ [8 7 7 7 7 7 7 6 6 6] ]) ;; 默认 / "1994-2003" / "1994-2003 uniform"：日本 1994

    set birth-rates-list map [ b -> round ((b + birth-count-shift) * n*) ] base-births
    if simulation-period = "1994-2003" [
      set entrant-schedule [[2.4567] [2.4567] [2.4567] [2.4567] [2.3507] [2.3507] [2.3507] [2.3507] [2.3231] [2.3231] [2.3231] [2.3231] [2.3154] [2.3154] [2.3154] [2.3154] [2.2909] [2.2909] [2.2909] [2.2909] [2.2141] [2.2141] [2.2141] [2.2141] [2.1127] [2.1127] [2.1127] [2.1127] [2.0651] [2.0651] [2.0651] [2.0651] [1.9991] [1.9991] [1.9991] [1.9991] [1.9331] [1.9331] [1.9331] [1.9331]]
      set exit-schedule [[0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000]]
    ]

    ;; ===== 死亡率（per-tick death prob），按 simulation-period chooser 自动选择，对应各国自己的1990-1999 mx（UN WPP indicator 79 / JMD Mx）=====
    let base-death-prob
      (ifelse-value
        simulation-period = "1994-2003 India" [
          [
            [0    20   4.8375E-04]  [20   40   6.1625E-04]  [40   60   6.8025E-04]
            [60   80   7.5925E-04]  [80   100  9.1275E-04]  [100  120  1.1880E-03]
            [120  140  1.7665E-03]  [140  160  2.7040E-03]  [160  180  4.1405E-03]
            [180  200  6.6008E-03]  [200  220  9.9810E-03]  [220  240  1.4798E-02]
            [240  260  2.2013E-02]  [260  280  3.2160E-02]  [280  300  4.6214E-02]
            [300  320  6.4341E-02]  [320  340  8.6938E-02]  [340  360  1.1466E-01]
          ]
        ]
        simulation-period = "1994-2003 China" [
          [
            [0    20   2.0625E-04]  [20   40   2.8575E-04]  [40   60   3.4900E-04]
            [60   80   4.0650E-04]  [80   100  4.9325E-04]  [100  120  7.1800E-04]
            [120  140  1.0020E-03]  [140  160  1.6245E-03]  [160  180  2.3573E-03]
            [180  200  4.2228E-03]  [200  220  6.6850E-03]  [220  240  1.0594E-02]
            [240  260  1.6772E-02]  [260  280  2.8323E-02]  [280  300  4.5131E-02]
            [300  320  7.1950E-02]  [320  340  1.1040E-01]  [340  360  1.4911E-01]
          ]
        ]
        simulation-period = "1994-2003 Finland" [
          ;; ⚠️ 已是芬兰真实mx数据（UN WPP indicator 79，1990-1999均值），与人口结构占位数据无关，可直接使用
          [
            [0    20   1.3600E-04]  [20   40   1.9900E-04]  [40   60   2.1650E-04]
            [60   80   2.7850E-04]  [80   100  4.1725E-04]  [100  120  6.2800E-04]
            [120  140  9.2050E-04]  [140  160  1.3175E-03]  [160  180  1.9243E-03]
            [180  200  3.0540E-03]  [200  220  4.8708E-03]  [220  240  7.9358E-03]
            [240  260  1.3237E-02]  [260  280  2.2557E-02]  [280  300  3.8377E-02]
            [300  320  6.1149E-02]  [320  340  9.2690E-02]  [340  360  1.3118E-01]
          ]
        ]
        [ ;; 默认 / "1994-2003" / "1994-2003 uniform"：日本 1990-1999 mx（JMD All Japan, Mx_5x10）
          [
            [0    20   9.7514E-05]  [20   40   1.2627E-04]  [40   60   1.3078E-04]
            [60   80   1.5954E-04]  [80   100  2.2483E-04]  [100  120  3.5694E-04]
            [120  140  5.8276E-04]  [140  160  9.1400E-04]  [160  180  1.4165E-03]
            [180  200  2.2473E-03]  [200  220  3.4430E-03]  [220  240  5.4644E-03]
            [240  260  9.5878E-03]  [260  280  1.7547E-02]  [280  300  3.0964E-02]
            [300  320  5.2730E-02]  [320  340  8.3501E-02]  [340  360  1.2674E-01]
          ]
        ])

let factor death-prob-shift
set death-prob map [ row ->
  (list
    (item 0 row)
    (item 1 row)
    (min list 1 (max list 0 ((item 2 row) * factor))))
] base-death-prob



 ]
  [ ifelse forecast-mode? [ setup-forecast-2024 ] [ ;; 2009-2018
    set household-count 617 * n*   ;; insured under 65 / (1 - u) + 老齢 holders 65+, 73.27 thousand persons per agent
    ;; Same initial scaling rule as the 1994 window: 28.0 x 1,749 / 1,587 = 30.86
    ;; firms per scale for 1.749 million covered establishments in 2009. The later
    ;; observations are retained only for ex-post validation and never enter go.
    set historical-establishment-counts [1749 1744 1740 1754 1796 1863 1970 2105 2223 2333]
    set historical-initial-firms-per-scale 28.0 * 1749 / 1587
    set firm-count round (historical-initial-firms-per-scale * n*)
    set kappa 0.8
    set retirement-age 200                ;; model age 200 = real age 65
    set buffer-periods 6
    set reserve-years 3.2                ;; FY2009 積立度合 (market value): 1,166,496 / 365,599 = 3.190, published [3.2]; book value 3.4. MHLW (2024f), Table 2-2-14, printed p.102 (chapter PDF p.34)
    set wealth-consumption-cap 0

    set initial-inventory-ratio ini-inventory-level   ;; unified with 1994-2003 (behavioural benchmark of the output and price rules)
    set reorg-prob        reorganization-prob   ;; unified
    set consumer-choice   consumer-choices      ;; unified
    set job-application   job-applications      ;; unified
    set insured-index [0.99857 0.99714 0.99571 0.99428 0.99546 0.99665 0.99783 0.99901 0.99977 1.00052 1.00128 1.00203 1.0035 1.00496 1.00643 1.0079 1.01193 1.01597 1.02 1.02404 1.02921 1.03437 1.03954 1.04471 1.05109 1.05747 1.06385 1.07023 1.08006 1.08988 1.09971 1.10954 1.11603 1.12251 1.129 1.13549 1.14053 1.14557 1.1506 1.15564]
    set theta-path [0.58 0.46 0.43 0.44 0.47 0.5 0.54 0.58 0.61 0.61 0.65 0.71 0.75 0.79 0.81 0.82 0.86 0.9 0.95 1.01 1.06 1.09 1.1 1.12 1.16 1.18 1.22 1.25 1.3 1.35 1.37 1.41 1.44 1.49 1.52 1.57 1.59 1.6 1.63 1.63]
    ;; FY2009积立度合3.2已为全口径支出，且2004年金改革确立1/2国库负担（平成21年度全面落实），无需额外加征55%扣减
    set basic-pension-overhead-rate 0.0
    ;; 第3号被保险人（家庭配偶/短工）失业后以50%概率退回非适用池，消除假性失业滞留
    set category3-exit-hazard 0.50

    ;; Start-of-2009 levels relative to the start of 1994 (the 2009 growth rates are applied from the first tick):
    ;; price  = CPI 2008Q4 / 1993Q4 x 1.15 = 98.59483 / 97.39696 x 1.15 = 1.164
    ;; wage   = scheduled earnings 2008 / 1993 = 299.1 / 281.1 = 1.064
    ;; productivity = JPC index 2008 / 1993 = 1.182 (product of annual growth 1994-2008)
    set ini-price         1.164
    set ini-wage          1.064
    set ini-productivity  1.182
    set ini-production    16
    set ini-savings       ini-wage * 4.3   ;; v4: initial savings (quarters of wage) set so that opening demand equals opening output in 2009Q1

    set mpc-income-baseline mpc-income   ;; same mpc-income input as the 1994-2003 window (formerly fixed at 0.85 here)
    set mpc-wealth-baseline mpc-wealth     ;; unified

    set credit-threshold credit-thre       ;; unified
    set default-tolerance default-tole     ;; unified
    set price-adjustment price-adjustments ;; unified

    set real-rgdp-growth [
    0            0.019589567 -0.000451180  0.012166397  ; 2009 I-IV
    0.010726515  0.012022291  0.018103149 -0.008349738  ; 2010 I-IV
   -0.010311326 -0.008615968  0.024195352 -0.001594150  ; 2011 I-IV
    0.014489995 -0.009401067 -0.003919737 -0.000862289  ; 2012 I-IV
    0.014047956  0.009090528  0.009438493 -0.001289352  ; 2013 I-IV
    0.008286278 -0.017946022  0.000679255  0.004576922  ; 2014 I-IV
    0.015601968  0.001512786  0.000859375 -0.001731566  ; 2015 I-IV
    0.007742811 -0.001714231  0.002032295  0.001315288  ; 2016 I-IV
    0.007871782  0.003955777  0.008667908  0.000516537  ; 2017 I-IV
    0.000787754  0.003945220 -0.004973548 -0.002572280  ; 2018 I-IV
    ]

    ;; 100% 官方一手厚劳省雇用保险基本手当受给率实绩 (FY2009-FY2018, MHLW 雇用保険部会第155回 資料1 p.12/p.30)
    set real-unemp [
    0.0222 0.0222 0.0222 0.0222   ; 2009 I-IV (MHLW FY2009: 2.22%)
    0.0169 0.0169 0.0169 0.0169   ; 2010 I-IV (MHLW FY2010: 1.69%)
    0.0160 0.0160 0.0160 0.0160   ; 2011 I-IV (MHLW FY2011: 1.60%)
    0.0146 0.0146 0.0146 0.0146   ; 2012 I-IV (MHLW FY2012: 1.46%)
    0.0133 0.0133 0.0133 0.0133   ; 2013 I-IV (MHLW FY2013: 1.33%)
    0.0117 0.0117 0.0117 0.0117   ; 2014 I-IV (MHLW FY2014: 1.17%)
    0.0108 0.0108 0.0108 0.0108   ; 2015 I-IV (MHLW FY2015: 1.08%)
    0.0097 0.0097 0.0097 0.0097   ; 2016 I-IV (MHLW FY2016: 0.97%)
    0.0090 0.0090 0.0090 0.0090   ; 2017 I-IV (MHLW FY2017: 0.90%)
    0.0087 0.0087 0.0087 0.0087   ; 2018 I-IV (MHLW FY2018: 0.87%)
    ]

    set real-pension-growth [
    0.0352 -0.0547 -0.0233 0.0573 0.0486
    0.1056 -0.0200 0.0785 0.0724 0.0157
    ]

    set real-inflation [
    -0.91 -0.43 -0.30 -0.40   ; 2009 I-IV
    0.20 -0.18 -0.35 0.18     ; 2010 I-IV
    -0.21 0.00 0.11 -0.21     ; 2011 I-IV
    0.46 -0.21 -0.46 0.00    ; 2012 I-IV
    0.11 0.11 0.67 0.49      ; 2013 I-IV
    0.21 0.24 0.41 -0.27     ; 2014 I-IV 2014q2 2.19换成了0.24
    0.03 0.37 0.00 -0.24     ; 2015 I-IV
    -0.10 0.03 -0.14 0.44     ; 2016 I-IV
    -0.07 0.20 0.07 0.41     ; 2017 I-IV
    0.61 -0.40 0.50 0.13     ; 2018 I-IV
    ]

    ;; 消费税制度价格楔子：2014Q2 (Tick 21) 消费税 5%->8%，总务省/日银官方估计直接推升 CPI 约 2.0%
    set consumption-tax-index sentence (n-values 21 [1.000]) (n-values 19 [1.020])


   ;; JPC/JAMP real labour productivity per person employed. As in 1994-2003, each observed annual
   ;; rate is converted directly to a quarterly compound rate, without cross-year smoothing.
   set productivity-growth-rates [
      -0.011498455640 -0.011498455640 -0.011498455640 -0.011498455640 ; 2009 (-4.52% annual)
      0.010825475097 0.010825475097 0.010825475097 0.010825475097 ; 2010 (+4.40% annual)
      -0.000302796710 -0.000302796710 -0.000302796710 -0.000302796710 ; 2011 (-0.12% annual)
      0.004616321620 0.004616321620 0.004616321620 0.004616321620 ; 2012 (+1.86% annual)
      0.003124316006 0.003124316006 0.003124316006 0.003124316006 ; 2013 (+1.26% annual)
      0.000482628582 0.000482628582 0.000482628582 0.000482628582 ; 2014 (+0.19% annual)
      0.003251699667 0.003251699667 0.003251699667 0.003251699667 ; 2015 (+1.31% annual)
      -0.000884742418 -0.000884742418 -0.000884742418 -0.000884742418 ; 2016 (-0.35% annual)
      0.001260122071 0.001260122071 0.001260122071 0.001260122071 ; 2017 (+0.51% annual)
      -0.003211724815 -0.003211724815 -0.003211724815 -0.003211724815 ; 2018 (-1.28% annual)
   ]

   set wage-increase-rates [
     ;; MHLW Basic Survey on Wage Structure 2024 (prelim.), Table 1, general workers, scheduled earnings (thousand JPY).
     ;; quarterly rate = (1 + annual change)^(1/4) - 1, so four quarters compound to the annual change (corrected 2026-11-06).
     -0.003867244 -0.003867244 -0.003867244 -0.003867244   ; 2009 (-1.54%, 299.1 -> 294.5)
     0.001440011 0.001440011 0.001440011 0.001440011   ; 2010 (+0.58%, 294.5 -> 296.2)
     0.000506030 0.000506030 0.000506030 0.000506030   ; 2011 (+0.20%, 296.2 -> 296.8)
     0.000757226 0.000757226 0.000757226 0.000757226   ; 2012 (+0.30%, 296.8 -> 297.7)
     -0.001683791 -0.001683791 -0.001683791 -0.001683791   ; 2013 (-0.67%, 297.7 -> 295.7)
     0.003281077 0.003281077 0.003281077 0.003281077   ; 2014 (+1.32%, 295.7 -> 299.6)
     0.003651513 0.003651513 0.003651513 0.003651513   ; 2015 (+1.47%, 299.6 -> 304.0)
     0.000000000 0.000000000 0.000000000 0.000000000   ; 2016 (+0.00%, 304.0 -> 304.0)
     0.000246619 0.000246619 0.000246619 0.000246619   ; 2017 (+0.10%, 304.0 -> 304.3)
     0.001557318 0.001557318 0.001557318 0.001557318   ; 2018 (+0.62%, 304.3 -> 306.2)
   ]

    set productivity-growth-rates map [ g -> g * productivity-growth-scale ] productivity-growth-rates
    set productivity-growth-rates map [ g -> ((1 + g) ^ 4 + productivity-growth-shift / 100) ^ (1 / 4) - 1 ] productivity-growth-rates   ;; sensitivity only: annual shift in percentage points (baseline 0)
    set wage-increase-rates map [ g -> g * wage-growth-scale ] wage-increase-rates
    set wage-increase-rates map [ g -> ((1 + g) ^ 4 + wage-growth-shift / 100) ^ (1 / 4) - 1 ] wage-increase-rates   ;; sensitivity only: annual shift in percentage points (baseline 0)

    set policy-rates n-values 40 [0.3] ;10年没有改变

    set deposit-rates [
    0.244 0.223 0.172 0.125   ; 2009
    0.088 0.068 0.065 0.037   ; 2010
    0.035 0.034 0.031 0.027   ; 2011
    0.027 0.026 0.026 0.026   ; 2012
    0.026 0.026 0.026 0.026   ; 2013
    0.026 0.026 0.026 0.026   ; 2014
    0.026 0.026 0.026 0.026   ; 2015
    0.026 0.021 0.015 0.015   ; 2016
    0.015 0.014 0.013 0.011   ; 2017
    0.011 0.011 0.011 0.011   ; 2018
    ]

;;     set lend-rates n-values 40 [1.475]  ;10年没有改变

    set policy-rates map [ r -> max list 0 (r + policy-rate-shift) ] policy-rates
    set deposit-rates map [ r -> max list 0 (r + deposit-rate-shift) ] deposit-rates
;;     set lend-rates map [ r -> max list 0 (r + lend-rate-shift) ] lend-rates

    set paygo-rates [
      0.15704 0.15704 0.15704 0.15704
      0.16058 0.16058 0.16058 0.16058
      0.16412 0.16412 0.16412 0.16412
      0.16766 0.16766 0.16766 0.16766
      0.17120 0.17120 0.17120 0.17120
      0.17474 0.17474 0.17474 0.17474
      0.17828 0.17828 0.17828 0.17828
      0.18182 0.18182 0.18182 0.18182
      0.18300 0.18300 0.18300 0.18300
      0.18300 0.18300 0.18300 0.18300
    ]

    set pension-annual-returns [
     0.0754 -0.0026 0.0217 0.0957 0.0822
     0.1161 -0.0363 0.0547 0.0651 0.0143]

    ;; Employees' Pension population, start of FY2009 (FY2008 year-end; N = 617): insured persons under 65 (FY2008 age shares x 34,445 thousand) grossed up by 1/(1 - u) to include the unemployed (EPI covered employee rates: u = 6.46% ages 15-24, 3.08% ages 25-64, MHLW official covered-employee beneficiary rate FY2009: 2.22%) and full-career old-age right holders aged 65+ (FY2008, WINET L116260/L116270)
    set age-distributions [ [0 20 3] [20 40 37] [40 60 61] [60 80 67] [80 100 68] [100 120 58] [120 140 52] [140 160 49] [160 180 52] [180 200 33] [200 220 46] [220 240 36] [240 260 27] [260 280 17] [280 300 7] [300 360 4] ]

    ;; Working-age people outside coverage at the start of 2009 who can later change status.
    ;; Category III insured at the end of FY2008 (10.44m, 99 per cent women) = 142 agents.
    ;; Of these, 3.63m work as employees and 1.55m work 20 hours a week or more. The latter share
    ;; is retained only as a sensitivity-analysis flag; the baseline has no 2016 probability step
    ;; (MHLW 2021, 公的年金被保険者に関する分析, p.15).
    ;; Adopted: Category III only. Adding the employee part of Category I (a 239-agent pool)
    ;; was tested and fitted worse on every target. Age profile: persons aged 25-59 not covered
    ;; by the scheme in 2009 (all persons minus insured, sheet 'Total Population Initial').
    set noncovered-pool-dist [ [40 60 14.961] [60 80 18.523] [80 100 22.656] [100 120 20.661] [120 140 19.093] [140 160 20.233] [160 180 26.218] ]

    set age-distributions map [dist ->
      (list (item 0 dist) (item 1 dist) (round ((item 2 dist) * n*)))
    ] age-distributions


    let base-births [5 5 5 6 6 6 6 6 6 6]
    set birth-rates-list map [ b -> round ((b + birth-count-shift) * n*) ] base-births
    set entrant-schedule [[2.1398] [2.1398] [2.1398] [2.1398] [2.0990] [2.0990] [2.0990] [2.0990] [2.1078] [2.1078] [2.1078] [2.1078] [2.1167] [2.1167] [2.1167] [2.1167] [2.0919] [2.0919] [2.0919] [2.0919] [2.0936] [2.0936] [2.0936] [2.0936] [2.0582] [2.0582] [2.0582] [2.0582] [2.0315] [2.0315] [2.0315] [2.0315] [1.9712] [1.9712] [1.9712] [1.9712] [1.9304] [1.9304] [1.9304] [1.9304]]
    set exit-schedule [[0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000] [0.0000]]



    let base-death-prob [
      [0   20   0.00005425]   [20  40   0.00009626]   [40  60   0.00010677]
      [60  80   0.00012902]   [80 100   0.00017330]   [100 120  0.00025985]
      [120 140  0.00040775]   [140 160  0.00064988]   [160 180  0.00099950]
      [180 200  0.00156391]   [200 220  0.00239031]   [220 240  0.00372830]
      [240 260  0.00630080]   [260 280  0.01160314]   [280 300  0.02145756]
      [300 320  0.03930635]   [320 340  0.07016198]   [340 360  0.11969067]
    ]

let factor death-prob-shift
set death-prob map [ row ->
  (list
    (item 0 row)
    (item 1 row)
    (min list 1 (max list 0 ((item 2 row) * factor))))
] base-death-prob

] ]
]

  set bankruptcies-this-tick 0
  set pension-balance-history array:from-list n-values 4 [0]





  set tau-w (item 0 paygo-rates) * paygo-rate-scale
  set savings-return-rate (item 0 deposit-rates) / 4 / 100



create-firms firm-count [
  set liquidating? false
  set will-reorganize? false

  set workers []


  set production ini-production + random-float 1          ; 小随机，防止完全相同
  set production-target production ;+ random-float 1      ; 初始 target 略高于 production
  set production-capacity production

  set sales 0

  set inventories production * (initial-inventory-ratio + random-float 0.05)  ;

  set price ini-price + random-float 0.01                   ; 小价格差异
  set profits 0

  set wage-offer ini-wage

  ;; 估一个“初始员工数”用来算工资账单：≈ 生产 / 单人生产率
  let initial-workers max list 1 round (production / ini-productivity)

  set cash buffer-periods * wage-offer * initial-workers


  set firm-kappa kappa * (0.8 + random-float 0.4)
  set equity cash / (firm-kappa + 1)
  set debt cash - equity

  set productivity ini-productivity + random-float 0.05
  set missed-payments 0
  set payment-record n-values phi [0]
  set actual-loan 0
  set firm-interest-rate (item 0 policy-rates) / 100 / 4
  set leverage debt / equity
  set vacancies 0

  setxy random-xcor random-ycor
  set shape "factory"
  set color blue
]

  set total-demand 0;sum[sales] of firms
  set tracked-firm one-of firms

  create-households household-count [
    let assigned false
    let i 0
    while [not assigned and i < length age-distributions] [
      if item 2 (item i age-distributions) > 0 [
        let age-range item i age-distributions
        set age random (item 1 age-range - item 0 age-range) + item 0 age-range
        let current-count item 2 (item i age-distributions)
        set age-distributions replace-item i age-distributions (replace-item 2 (item i age-distributions) (current-count - 1))
        set assigned true
      ]
      set i i + 1
    ]
    set employed? false
    set covered? true
    set pool-origin ""
    set policy-eligible? false
    set initial-category3? false
    set actual-consumption 0
    set income 0 ;ini-wage * 0.9
    set savings ini-savings + random-float 1 ;;
    set lifetime-wages []
    ;; Covered history at the start. A full-career old-age right holder is given a complete
    ;; record; a worker is assumed to have entered covered employment at real age 20 (model age
    ;; 20) and to have been covered since, which is an upper bound on the true record.
    set covered-employment-quarters ifelse-value (age >= retirement-age)
      [ full-career-covered-quarters ]
      [ max list 0 (min list full-career-covered-quarters (age - 20)) ]
    set covered-employment-quarters round (covered-employment-quarters * initial-history-scale)
    if covered-employment-quarters > 0 [
      let initial-history-wage ifelse-value theory-neutral-mode?
        [ ini-wage ]
        [ ini-wage * 0.9 ]
      set lifetime-wages n-values covered-employment-quarters [initial-history-wage]
    ]

    set employer nobody
    set contract-end 0
    set young? age <= youth-age-limit
    setxy random-xcor random-ycor
    set shape "person"
    set color ifelse-value (age >= retirement-age) [red] [ifelse-value age <= 80 [yellow] [green]]
  ]

  ;; ===== Non-covered pool (2009-2018 only) =====
  ;; Working-age people outside the Employees' Pension population who can change coverage status:
  ;; Category III insured (dependent spouses, 99 per cent women) and, in the wider variant,
  ;; the employee part of Category I. In the baseline this is interpreted as "Category III and
  ;; non-covered employed persons transition to Employees' Pension coverage", not as new female
  ;; labour-force entry. The model has no separate non-covered-employment state, so they supply no
  ;; model labour and consume nothing until coverage-flows matches them to a covered vacancy.
  ;; 2009-2018: old-age right holders aged 60-64 who are no longer insured at the end of FY2008
  ;; (老齢 holders 60-64 minus 在職者 60-64, WINET L116260/L116270: 1,851 thousand = 25.3 agents per n*).
  ;; They are outside coverage until the retirement age (65) and then draw the benefit their record gives.
  if simulation-period = "2009-2018" [
    foreach [[0 8.2] [1 11.4] [2 9.5] [3 6.8] [4 8.7]] [ p ->
      create-households draw-count ((item 1 p) * 25.26 / 44.6 * n*) [
        set age 180 + 4 * (item 0 p) + random 4
        set covered? false  set employed? false  set employer nobody
        set covered-employment-quarters full-career-covered-quarters
        set lifetime-wages n-values full-career-covered-quarters [ini-wage * 0.9]
        set pool-origin "exit"  set initial-category3? false  set policy-eligible? false
        set young? false  set income 0  set pension 0  set savings ini-savings + random-float 1
        set actual-consumption 0  set contract-end 0
        setxy random-xcor random-ycor  set shape "person"  set color gray
      ]
    ]
  ]
  if length noncovered-pool-dist > 0 [
    foreach noncovered-pool-dist [ b ->
      create-households round ((item 2 b) * n*) [
        set age (item 0 b) + random ((item 1 b) - (item 0 b))
        set covered? false
        ;; Category III members may have been covered before marriage; the baseline gives them
        ;; no record, and pool-initial-quarters allows a sensitivity run with a previous spell.
        set covered-employment-quarters pool-initial-quarters
        if pool-initial-quarters > 0 [ set lifetime-wages n-values pool-initial-quarters [ini-wage * 0.9] ]
        set pool-origin "category-3"
        set initial-category3? true
        ;; 1.55m of the 10.44m Category III insured work 20 hours a week or more. This flag is kept
        ;; only for sensitivity analysis; the baseline does not raise their attempt probability in
        ;; 2016. It is an upper bound because eligibility also depended on firm size, pay, expected
        ;; duration of employment and student status.
        set policy-eligible? random-float 1 < policy-eligible-share
        set employed? false
        set income 0
        set pension 0
        set savings ini-savings + random-float 1
        set lifetime-wages []
        set employer nobody
        set contract-end 0
        set preferred-firm nobody
        set actual-consumption 0
        set initial-wage 0
        set young? age <= youth-age-limit
        setxy random-xcor random-ycor
        set shape "person"
        set color gray
      ]
    ]
  ]

  create-banks 1 [
    set total-loans 0
    set bad-debt 0
    set previous-bad-debt 0
    set profit 0
    set loans-portfolio []
    set total-deposits 0
    setxy 0 0
    set shape "building institution"
    set color violet
  ]

  create-governments 1 [
    set tax-income 0
    set pension-expenditure 0
    set fiscal-balance 0
    set pension-balance 0
    setxy 0 10
    set shape "house"
    set color gray
  ]




set market-price mean [price] of firms ;初始设定，后面会更新

  ;; --- initialize demand consistently (units) ---
  ;;let avg-price-init mean [price] of firms
  ;;if avg-price-init <= 0 [ set avg-price-init ini-price ]
  ;;let total-budget-init sum [ (mpc-income * income) + (mpc-wealth * savings) ] of households
  ;;set total-demand total-budget-init / avg-price-init


set previous-market-price market-price
set base-price market-price


;; CPI 以100为基准
set cpi 100
set previous-cpi 100
set inflation (cpi - previous-cpi) / previous-cpi

;; ===== GDP =====
;; 初始化名义/真实gdp
set nominal-gdp sum [production * price] of firms
set real-gdp nominal-gdp / (cpi / 100)


;; Historical experiments use observed initial unemployment. The theory-neutral
;; experiment instead lets firms' initial production plans determine labor demand.
ifelse theory-neutral-mode? [
  initialize-theory-employment
][
  ifelse member? simulation-period ["1994-2003" "1994-2003 uniform" "1994-2003 Japan total" "1994-2003 India" "1994-2003 China" "1994-2003 Finland"] [
    ;; 100% 官方一手厚生年金被用者基本手当受给率（FY1994: 2.30%，绝无人为常数乘数折算）
    set initial-young-unemp 4.54   ;; MHLW 官方受给率基准青年初始值 (加权总失业率严格等于 2.30%)
    set initial-old-unemp   2.09   ;; MHLW 官方受给率基准中老年初始值 (加权总失业率严格等于 2.30%)
  ][ ifelse forecast-mode? [
    ;; FY2024 basic-allowance recipients / insured = 427,403 / 45,103 thousand = 0.948% (雇用保険事業年報 令和6年度, 第6表, 主要指標(2));
    ;; young/adult split in the 2025Q1 LFS ratio 4.0 / 2.31, weighted total = 0.948%
    set initial-young-unemp 1.57
    set initial-old-unemp   0.90
  ][
    ;; 100% 官方一手厚生年金被用者基本手当受给率（FY2009: 2.22%，绝无人为常数乘数折算）
    set initial-young-unemp 4.29   ;; MHLW 官方受给率基准青年初始值 (加权总失业率严格等于 2.22%)
    set initial-old-unemp   2.05   ;; MHLW 官方受给率基准中老年初始值 (加权总失业率严格等于 2.22%)
  ] ]

  let initial-young-emp-rate 1 - (initial-young-unemp / 100)
  let initial-old-emp-rate 1 - (initial-old-unemp / 100)
  if forecast-mode? and senior-work = "on" [ mark-initial-seniors ]
  let young-workers households with [age < retirement-age and young? and covered?]
  let old-workers households with [not young? and in-lf?]

  ask households with [age >= retirement-age and senior? != true] [
    set employed? false
    set employer nobody
  ]

  let young-to-employ round (count young-workers * initial-young-emp-rate)
  let old-to-employ round (count old-workers * initial-old-emp-rate)
  let young-employed n-of young-to-employ young-workers
  let old-employed n-of old-to-employ old-workers
  let all-employed (turtle-set young-employed old-employed)
  let firms-to-hire firms with [true]

  foreach sort all-employed [ worker ->
    ask worker [
      set employed? true
      let chosen-firm min-one-of firms-to-hire [length workers]
      set employer chosen-firm
      set contract-end random contract-duration
      set initial-wage [wage-offer] of chosen-firm
      ask chosen-firm [
        set workers lput worker workers
      ]
    ]
  ]

  ;; Initial production plans are consistent with initial employment: each firm's
  ;; target is half a worker below what its initial workforce can produce, so
  ;; ceiling(target / productivity) returns the current headcount and small
  ;; productivity changes do not open phantom vacancies.
  ask firms [
    set production-capacity productivity * length workers
    set production-target productivity * max list 0 (length workers - 0.5)
    set production production-target
    set inventories production-target * initial-inventory-ratio   ;; v4: start at the target inventory
  ]
  ;; Initial vacancies consistent with the opening job-openings-to-applicants ratio:
  ;; V0 = theta(0) x initial covered unemployed, one extra planned post in V0 randomly chosen firms
  if is-list? theta-path and not empty? theta-path [
    let u0 count households with [in-lf? and not employed?]
    let v0 min list (count firms) round ((item 0 theta-path) * u0)
    ask n-of v0 firms [
      set production-target productivity * (length workers + 0.5)
      set inventories production-target * initial-inventory-ratio
    ]
  ]

  ask firms [
    foreach workers [ w ->
      ask w [ set initial-wage [wage-offer] of myself ]
    ]
  ]
]

 ;; ===== 直接初始化 tick 0 的失业率 =====
  let labour-force households with [in-lf?]
  let unemployed-labour-force labour-force with [not employed?]

  let young-labour-force households with [age <= youth-age-limit and age < retirement-age and covered?]
  let old-labour-force households with [age > youth-age-limit and in-lf?]

  let unemployed-young young-labour-force with [not employed?]
  let unemployed-old old-labour-force with [not employed?]

  set young-unemployment ifelse-value (count young-labour-force > 0)
    [count unemployed-young / count young-labour-force]
    [0]

  set old-unemployment ifelse-value (count old-labour-force > 0)
    [count unemployed-old / count old-labour-force]
    [0]

  set total-unemployment ifelse-value (count labour-force > 0)
    [count unemployed-labour-force / count labour-force]
    [0]

  set total-workers count labour-force
  set total-vacancies sum [vacancies] of firms
  set vacancy-rate ifelse-value (total-workers > 0)
    [total-vacancies / total-workers]
    [0]

;; ===== 先初始化所有退休者（按当前retirement-age）的养老金 =====
ask households with [age >= retirement-age] [
  ifelse length lifetime-wages > 0 [
    set pension ifelse-value (covered-employment-quarters >= min-qualifying-quarters) [ mean lifetime-wages * pension-replace-scale * (min list 1 (covered-employment-quarters / full-career-covered-quarters)) ] [ 0 ]
  ][ set pension 0 ]
]

;; ===== 额外：为 baseline 边界（180）以上但当前不是退休者的人 =====
;; 临时计算他们如果退休应得的 pension，仅用于初始化 pension-balance
;; 不改变他们的实际 pension 值（他们还是劳动力）
let baseline-quarterly-benefits 0
ask households with [age >= retirement-age] [
  let this-pension ifelse-value (length lifetime-wages > 0)
    [ mean lifetime-wages * pension-replace-scale * (min list 1 (covered-employment-quarters / full-career-covered-quarters)) ]
    [ 0 ]
  set baseline-quarterly-benefits baseline-quarterly-benefits + this-pension
]

let reserve-quarters reserve-years * 4

;; Historical experiments retain the common 1994 reserve anchor. The neutral
;; economy initializes reserves from its actual synthetic benefit bill so the
;; stock and flow assumptions use the same normalized wage history.
let historical-retirees-count (ifelse-value simulation-period = "2009-2018" [137 + 25] simulation-period = "2024-2050" [207] [75]) * n*   ;; 2009: plus the 25 non-insured old-age right holders aged 60-64 (special benefit)   ;; full-career old-age right holders at the start of each window
let historical-quarterly-benefits-anchor historical-retirees-count * pension-replace-scale * ini-wage * 0.9 * (1 + basic-pension-overhead-rate)
let initial-pension-balance ifelse-value theory-neutral-mode?
  [ reserve-quarters * baseline-quarterly-benefits ]
  [ reserve-quarters * historical-quarterly-benefits-anchor ]

ask one-of governments [
  set pension-expenditure sum [pension] of households with [age >= retirement-age]
  set pension-balance initial-pension-balance
]

  ;; 如果你后面会用 pension-balance-history，也顺手初始化
  set pension-balance-history array:from-list n-values 4 [[pension-balance] of one-of governments]

;; The neutral benchmark determines its constant PAYGO contribution rate from
;; its own initial wage bill and benefit bill. Historical experiments retain
;; their observed contribution-rate paths.
if theory-neutral-mode? [
  initialize-theory-neutral-pension-rate
]


  ;---------------------------------
  ;; 初始化就业者收入
ask households with [employed?] [
  if is-agent? employer [
    let current-wage [wage-offer] of employer
    set income current-wage * (1 - tau-w / 2) + savings * savings-return-rate
  ]
]

;; 初始化退休者收入
ask households with [age >= retirement-age] [
  set income pension + savings * savings-return-rate
]
  ;----------------------------------



reset-ticks
  update-statistics

;; v4.4: measure the opening GDP after all initial states (production = target, prices, productivity) are set,
;; so that first-quarter growth is not an artefact of setting GDP before the firms' opening production
set nominal-gdp sum [production * price] of firms
set real-gdp nominal-gdp / (cpi / 100)
set previous-real-gdp real-gdp
set previous-unemployment total-unemployment
set previous-covered-labor-force
  count households with [in-lf?]
set initial-total-loans sum [debt] of firms
set previous-year-pension-balance [pension-balance] of one-of governments
set annual-pension-growth 0
;; v4.5: wage floor for the endogenous wage rule (forecast, and historical back-test)
if endogenous-wage? [
  set minimum-wage min-wage-ratio * ini-wage
  set cpi-at-min-wage-revision 100
]
set cpi-at-pension-revision 100
;; observed CPI inflation used as the wage-norm input (Statistics Bureau, all items y/y, calendar year; 2025年平均 release, Table 3-1):
;; historical windows: the year before the window (1993 1.3%, 2008 1.4%); forecast: 2024 2.7% and 2025 3.2% (wage settlements of 2025 and 2026).
;; Model CPI and inflation remain endogenous throughout; only the wage norm's lagged-price input uses these observations.
set lag-inflation-obs (ifelse-value forecast-mode? [ [0.027 0.032] ] simulation-period = "2009-2018" [ [0.014] ] [ [0.013] ])
set lag-inflation0 item 0 lag-inflation-obs
set cpi-year-start 100
set wage-norm-q 0
set wage-g-prev 0
set pension-subsidy 0
set subsidy-share-path (ifelse-value
  forecast-mode? [ [] ]
  simulation-period = "2009-2018" [ [0.213 0.222 0.226 0.219 0.221 0.227 0.232 0.230 0.230 0.231] ]
  [ [0.166 0.143 0.121 0.121 0.118 0.145 0.142 0.140 0.139 0.138] ])
set cum-slide 0
set wage-at-pension-revision mean [wage-offer] of firms
set cov-year-open [pension-balance] of one-of governments
set cov-year-benefits 0
set cov-annual false
set vu-acc 0
set vu-ref 0
set theta-current ifelse-value (is-list? theta-path and not empty? theta-path) [item 0 theta-path] [0]
end

to setup-theory-neutral-configuration
  ;; v4.2: theory-neutral mode has no observed theta path; use theta = 1 (openings = applicants) in the same urn-ball function
  set theta-path []
  set job-match-probability 1 - exp (-1)
  ;; Synthetic scale and institutions. These values define a generic economy;
  ;; they are not taken from either Japanese validation window.
  set household-count round (500 * n*)
  set firm-count round (25 * n*)
  ;; Model age 0 corresponds to real age 15. A maximum model age of 280
  ;; therefore represents a transparent stylized lifespan of 85 years.
  set max-lifespan 280
  set retirement-age 180            ;; pure-theory: retire at 60
  set early-pension-age 180
  set kappa 0.5
  set buffer-periods 3
  set reserve-years 3
  set wealth-consumption-cap 0

  ;; Positive normalized initial state. Zero values here would eliminate demand,
  ;; credit, or production and can create divisions by zero during setup.
  set ini-price 1
  set ini-wage 1
  set ini-productivity 1
  ;; Set initial firm labor demand from the synthetic labor force rather than
  ;; carrying over an arbitrary production level from an empirical window.
  set neutral-initial-employment-rate 0.90
  let neutral-working-age-population household-count * retirement-age / max-lifespan
  set ini-production
    neutral-working-age-population * neutral-initial-employment-rate / firm-count * ini-productivity
  set ini-savings 3
  set initial-inventory-ratio 0.10

  ;; The same behavioral coefficients used by the empirical model are retained.
  set reorg-prob 1                  ;; pure-theory: every bankrupt firm is reorganised at once
  set consumer-choice consumer-choices
  set job-application job-applications
  set price-adjustment price-adjustments
  set mpc-income-baseline mpc-income
  set mpc-wealth-baseline mpc-wealth
  set credit-threshold credit-thre
  set default-tolerance default-tole

  ;; No historical forcing: growth rates are zero and institutional levels are
  ;; constant from tick 0. Policy-rate entries are annual percentage points.
  set productivity-growth-rates n-values max-ticks [0]
  set wage-increase-rates n-values max-ticks [0]
  set policy-rates n-values max-ticks [0.5]
  set deposit-rates n-values max-ticks [0]
;;   set lend-rates n-values max-ticks [0.5]
  ;; Filled endogenously after households, employment, and pensions exist.
  set paygo-rates n-values max-ticks [0]
  set pension-annual-returns n-values (ceiling (max-ticks / 4)) [0]

  ;; Validation-only observations are deliberately absent in this experiment.
  set real-rgdp-growth []
  set real-unemp []
  set real-young-unemp []
  set real-old-unemp []
  set real-pension-growth []
  set real-inflation []
  set consumption-tax-index n-values max-ticks [1.000]

  ;; A stylized stationary population covers real ages 15--85. Retirement is at
  ;; 65, so the structural retired/working-age ratio is 20 / 50 = 0.4 rather
  ;; than the implausible 40 / 50 = 0.8 generated by a lifespan of 105.
  let age-bin-count ceiling (max-lifespan / 20)
  let count-per-bin floor (household-count / age-bin-count)
  ;; `remainder` is a NetLogo primitive reporter, so it cannot be reused as a
  ;; local variable name.
  let extra-households household-count - (count-per-bin * age-bin-count)
  set age-distributions n-values age-bin-count [ i ->
    (list
      (i * 20)
      (min list max-lifespan ((i + 1) * 20))
      (count-per-bin + ifelse-value (i < extra-households) [1] [0]))
  ]
  set birth-rates-list [0]
  ;; No Japanese mortality table is imported. Agents exit deterministically at
  ;; age 85; one-for-one entrants preserve the stationary population.
  set death-prob n-values age-bin-count [ i ->
    (list (i * 20) (min list max-lifespan ((i + 1) * 20))
      (1 - (1 - min list 1 (0.00005 * exp (0.09 * (15 + (i * 20 + 10) / 4)))) ^ 0.25))
  ]
  set initial-young-unemp 0
  set initial-old-unemp 0
end

to initialize-theory-employment
  ;; Employment is initialized from firms' desired labor, not an observed rate.
  ask households [
    set employed? false
    set employer nobody
    set contract-end 0
    set initial-wage 0
  ]
  ask firms [ set workers [] ]

  let available-workers households with [age < retirement-age]
  foreach (shuffle (sort firms)) [ f ->
    let desired-workers max list 0 (ceiling ([production-target] of f / [productivity] of f))
    let hires min list desired-workers (count available-workers)
    if hires > 0 [
      let selected-workers n-of hires available-workers
      ask selected-workers [
        set employed? true
        set employer f
        set contract-end ifelse-value (contract-duration > 0) [random contract-duration] [0]
        set initial-wage [wage-offer] of f
      ]
      ask f [ set workers sentence workers (sort selected-workers) ]
      set available-workers available-workers with [not employed?]
    ]
  ]
end

to initialize-theory-neutral-pension-rate
  ;; Close the initial PAYGO budget using only the synthetic economy itself.
  ;; The resulting base rate is held constant; later surpluses or deficits are
  ;; therefore endogenous outcomes rather than mechanically rebalanced flows.
  let contributors households with [employed? and in-lf?]
  let initial-wage-bill sum [[wage-offer] of employer] of contributors
  let initial-benefit-bill sum [pension] of households with [age >= retirement-age]

  set neutral-paygo-base-rate 0.183   ;; pure-theory: fixed 18.3% contribution rate

  set paygo-rates n-values max-ticks [neutral-paygo-base-rate]
  set tau-w neutral-paygo-base-rate * paygo-rate-scale
  set pension-contributions initial-wage-bill * tau-w
  set pension-benefits initial-benefit-bill
end

to go

  ;; reset death counters at the start of each tick
  set deaths-15-19  0
  set deaths-20-24  0
  set deaths-25-29  0
  set deaths-30-34  0
  set deaths-35-39  0
  set deaths-40-44  0
  set deaths-45-49  0
  set deaths-50-54  0
  set deaths-55-59  0
  set deaths-60-64  0
  set deaths-65-69  0
  set deaths-70-74  0
  set deaths-75-79  0
  set deaths-80-84  0
  set deaths-85-89  0
  set deaths-90-94  0
  set deaths-95-99  0
  set deaths-100plus 0



  if ticks >= max-ticks [ stop ]
  ;; ===== v4.5: estimated wage norm (1977-2024 regression; spread evenly over the four quarters of each year) =====
  ;; g_t = c + alpha x CPI inflation of the previous calendar year + beta x labour-productivity growth of the current year
  if wage-mode = "estimated wage norm" and ticks mod 4 = 0 [
    ;; previous-year inflation: observed values for the years before or at the start of the run (inputs), the model's own CPI afterwards
    let yr-index ticks / 4
    let pi-prev ifelse-value (yr-index < length lag-inflation-obs) [ item yr-index lag-inflation-obs ] [ cpi / cpi-year-start - 1 ]
    ;; v4.5 test: anchored expectations (forecast only). From the first non-observed year, the inflation term is
    ;; lambda x anchor + (1 - lambda) x the model's previous-year inflation; anchor = BOJ Tankan, firms' general-price outlook
    ;; 5 years ahead, all enterprises, 2.5% (Sept 2026; 1.1% in Sept 2021). Historical windows unchanged (lambda not applied).
    let forced-end ifelse-value obs-2026? [8] [ifelse-value obs-2025? [4] [0]]
    set exp-price-q 0
    if forecast-mode? and expectation-mode != "off" and ticks >= forced-end and yr-index >= length lag-inflation-obs [
      set pi-prev expect-lambda * expect-anchor + (1 - expect-lambda) * pi-prev
      if expectation-mode = "wage+price" [ set exp-price-q (1 + pi-prev) ^ 0.25 - 1 ]
    ]
    let gA 1
    foreach (range ticks (ticks + 4)) [ k -> if k < length productivity-growth-rates [ set gA gA * (1 + item k productivity-growth-rates) ] ]
    set gA gA - 1
    if ticks > 0 [ set theta-prev-year theta-acc / 4  set theta-acc 0 ]
    let g wage-norm-const + wage-norm-alpha * pi-prev + wage-norm-beta * gA
    ;; v4.5 post-2022 regime: labour-market term, ln of the previous year's mean job-openings ratio (wage equation L4, 1977-2024 with post-1994 shift: 0.0054)
    if wage-norm-theta != 0 and theta-prev-year > 0 [ set g g + wage-norm-theta * ln theta-prev-year ]
    ;; v4.5: lagged wage growth enters additively, as in the estimated equation L2 (1977-2024):
    ;; g = c + alpha pi + beta gA + gamma ln theta + rho g(t-1); long-run inflation pass-through alpha / (1 - rho)
    if forecast-mode? and ticks >= forced-end and wage-inertia > 0 [
      set g wage-inertia * wage-g-prev + g
    ]
    ;; 2025 exogenous: observed scheduled earnings, 一般労働者 340.6 / 330.4 thousand yen (賃金構造基本統計調査 令和7年速報 第1表)
    if forecast-mode? and obs-2025? and ticks = 0 [ set g 340.6 / 330.4 - 1 ]
    ;; 2026 observed: 毎月勤労統計 所定内給与 (5人以上, 就業形態計) 前年同月比, Jan-Sep 2026 mean 3.42% (JILPT 主要労働統計指標 0301)
    if obs-2026? and ticks = 4 [ set g 0.0342 ]
    set wage-g-prev g
    ;; v4.5 forecast (return-mode = "wage + spread"): reserve return = nominal wage growth of the year + spread.
    ;; GPIF 5th mid-term plan (FY2025-): target = nominal wage growth + 1.9% (実質的な運用利回り = nominal return - nominal wage growth);
    ;; 2024 actuarial valuation, past-30-year case: long-run spread over wages 1.7% (経済前提一覧). Observed years keep their returns.
    if forecast-mode? and return-mode = "wage + spread" and ticks >= forced-end and yr-index < length pension-annual-returns [
      set pension-annual-returns replace-item yr-index pension-annual-returns (g + return-spread)
    ]
    ;; sensitivity (return-mode = "price + real"): return = previous-year CPI inflation + real return over prices
    ;; (return-spread then holds the real spread; 2024 valuation past-30-year case: 2.2%)
    if forecast-mode? and return-mode = "price + real" and ticks >= forced-end and yr-index < length pension-annual-returns [
      let pi-last ifelse-value (yr-index < length lag-inflation-obs) [ item yr-index lag-inflation-obs ] [ cpi / cpi-year-start - 1 ]
      set pension-annual-returns replace-item yr-index pension-annual-returns ((1 + pi-last) * (1 + return-spread) - 1)
    ]
    set wage-norm-q (1 + g) ^ 0.25 - 1
    set cpi-year-start cpi
  ]
  ;; ===== v4.5: annual minimum-wage revision (endogenous wage) and forecast paths =====
  if endogenous-wage? and ticks > 0 and ticks mod 4 = 0 [
    set minimum-wage minimum-wage * cpi / cpi-at-min-wage-revision
    set cpi-at-min-wage-revision cpi
  ]
  if forecast-mode? [
    set death-prob forecast-death-prob-at ticks
    if ticks mod 4 = 0 [ set cohort-rates item (min list (ticks / 4) (length cohort-rates-path - 1)) cohort-rates-path ]
    if obs-2025? and ticks = 0 [
      ;; FY2025 revision (observed): +1.9% (MHLW 令和7年度の年金額改定について; 名目手取り賃金 2.3% less slide ▲0.4%)
      ask households with [age >= retirement-age] [ set pension-log-index pension-log-index + ln 1.019 ]
      set cum-slide cum-slide + ln (1 - 0.004)
    ]
    if ticks > 0 and ticks mod 4 = 0 [
      ;; annual benefit revision of current retirees: price indexation less the macro-economic slide (2024 valuation path),
      ;; nominal floor of the 2004 reform (the slide cannot turn the revision negative; a price fall passes through)
      let s ifelse-value macro-slide = "on" [ (- item (min list (ticks / 4 - 1) (length slide-path - 1)) slide-path) / 100 ] [ 0 ]
      let pension-infl (cpi / cpi-at-pension-revision) - 1
      let pension-adj ifelse-value (pension-infl >= s) [ pension-infl - s ] [ ifelse-value (pension-infl >= 0) [ 0 ] [ pension-infl ] ]
      ;; FY2026 revision (observed): 厚生年金 報酬比例 +2.0% (MHLW 令和8年度の年金額改定について p.1)
      if obs-2025? and ticks = 4 [ set pension-adj 0.020 ]
      ask households with [age >= retirement-age] [ set pension-log-index pension-log-index + ln (1 + pension-adj) ]
      ;; new awards: the slide also reduces the wage revaluation of future benefits (applied in full when nominal wage growth
      ;; covers it, partly otherwise, never below zero); a household reaching the retirement age starts from the cumulative slide
      let wage-now mean [wage-offer] of firms
      let wage-infl ifelse-value (wage-at-pension-revision > 0) [ wage-now / wage-at-pension-revision - 1 ] [ 0 ]
      let s-new ifelse-value (wage-infl >= s) [ s ] [ max list 0 wage-infl ]
      set cum-slide cum-slide + ln (1 - s-new)
      set wage-at-pension-revision wage-now
      set cpi-at-pension-revision cpi
    ]
  ]

  ;; Carry forward last quarter's permanent exits, then let market conditions
  ;; determine startup entry. No historical firm-count path is used here.
  set permanent-firm-exits-last-tick permanent-firm-exits-this-tick
  set permanent-firm-exits-this-tick 0
  ;; v4: no endogenous start-ups; covered firms grow only through enrolment of existing employers (coverage-flows)
  set firm-entries-this-tick 0

  if ticks < length productivity-growth-rates [
    let growth item ticks productivity-growth-rates
    ask firms [
      set productivity productivity * (1 + growth)
      ;; Half of a per-worker productivity shock is absorbed by feasible planned
      ;; output at the current workforce. This prevents the whole shock from
      ;; becoming mechanical hiring/firing, while demand and inventories still
      ;; change the target through firm-decisions.
      set production-target production-target * (1 + prod-target-pass * growth)
      set production-capacity productivity * length workers
    ]
  ]

  if ticks < length deposit-rates [
    let annual-rate item ticks deposit-rates
    set savings-return-rate annual-rate / 4 / 100
  ]

  ;; v4.2 theta matching: standard urn-ball form p = 1 - exp(-theta), theta = observed job-openings-to-applicants ratio (MHLW); same rule in both windows
  if is-list? theta-path and ticks < length theta-path [ set job-match-probability 1 - exp (- ((item ticks theta-path) * theta-scale)) ] ;; theta-scale: sensitivity only (baseline 1)
  if ticks < length paygo-rates [
  set tau-w (item ticks paygo-rates) * paygo-rate-scale
]

  ;if ticks = 400 [
  ;  set retirement-age delayed-age
  ;]

  ask firms [firm-decisions]
  ;; v4.5 forecast: endogenous job-openings-to-applicants ratio. Under observed 2025-26 inputs (obs-2026?),
  ;; 2025 and 2026 use observed MHLW seasonally adjusted effective job-openings-to-applicants ratios
  ;; (incl. part-time: 2025 annual mean 1.22; 2026 Jan-Oct mean 1.182), vu-ref is anchored on 2026 (ticks 4..7),
  ;; and theta-current turns endogenous from 2027 Q1 (ticks >= 8), bounded to [0.43, 1.63] (1994-2024 range).
  ;; Otherwise (2025-only or model inputs), the original 2025 anchor (2024 Q4 = 1.26) is preserved.
  if forecast-mode? [
    let js count households with [in-lf? and not employed?]
    let vu ifelse-value (js > 0) [ (sum [vacancies] of firms) / js ] [ 0 ]
    ifelse obs-2026? [
      ifelse ticks < 4 [
        set theta-current 1.22
      ][ ifelse ticks < 8 [
        set vu-acc vu-acc + vu
        set theta-current 1.182
        if ticks = 7 [ set vu-ref vu-acc / 4 ]
      ][
        if vu-ref > 0 and js > 0 [ set theta-current max list 0.43 (min list 1.63 (1.182 * vu / vu-ref)) ]
      ] ]
    ][
      ifelse ticks < 4 [
        set vu-acc vu-acc + vu
        set theta-current item 0 theta-path
        if ticks = 3 [ set vu-ref vu-acc / 4 ]
      ][
        if vu-ref > 0 and js > 0 [ set theta-current max list 0.43 (min list 1.63 ((item 0 theta-path) * vu / vu-ref)) ]
      ]
    ]
    set job-match-probability 1 - exp (- theta-current * theta-scale)
    set theta-acc theta-acc + theta-current   ;; annual mean of the job-openings ratio for the wage norm
  ]
  labor-market
  ask firms [update-credit-rating]
  ask firms [apply-for-loan]
  check-financial-firing
  ask firms [update-production-capacity]
  ask firms [produce]
  if not is-number? dividend-pool [ set dividend-pool 0 ]
  set div-per-hh dividend-pool / max list 1 count households with [covered? or age >= retirement-age]   ;; v4.1: dividends go only to households that shop (covered + retired)
  set dividend-pool 0
  ask households [
    update-income
  ]
  calculate-demand
  goods-market
  ask firms [firm-financials]
  ask firms [update-credit-rating]
  bank-financial-update
  firm-exit-and-entry
  add-new-births ;; new insured entrants arrive here and join this quarter's second search round
  maintain-firm-density
  if forecast-mode? and firm-population = "indexed to labour force" [ trim-firm-density ]
  rematch-laid-off
  ask households [check-death]
  coverage-flows  ;; 1994-2003: movement between covered and non-covered status
  ask households [age-and-retire]
  update-pensions

  ;; ===== 更新价格与 CPI =====
  set previous-market-price market-price
  ;market-price 已在 goods-market 中计算（成交加权）

  ;; 直接用当前均价与消费税制度楔子计算 CPI（无平滑）
  set previous-cpi cpi
  let tax-factor item (min list ticks (length consumption-tax-index - 1)) consumption-tax-index
  set cpi (market-price * tax-factor / base-price) * 100   ;; base-price 仍固定为初始值
  set inflation (cpi - previous-cpi) / previous-cpi
  ;; v4.5 forecast, 2025 exogenous: CPI follows the observed 2025 annual-average rise (+3.2%, 2020=100: 111.9; 総務省 2025年平均),
  ;; spread evenly over the four quarters; firms' prices are rescaled so the goods market carries the observed price level.
  ;; 2026 observed: mean of the monthly 総合 前年同月比 Jan-Oct 2026, 1.70% (総務省 CPI 2025年基準, via JILPT 主要労働統計指標 0107)
  if obs-2025? and ticks < (ifelse-value obs-2026? [8] [4]) [
    if ticks mod 4 = 0 [ set cpi-obs-base previous-cpi ]
    let cpi-target cpi-obs-base * ((ifelse-value ticks < 4 [1.032] [1.017]) ^ ((ticks mod 4 + 1) / 4))
    let f cpi-target / cpi
    ask firms [ set price price * f ]
    set market-price market-price * f
    set cpi cpi-target
    set inflation (cpi - previous-cpi) / previous-cpi
  ]

  ;; ===== 更新GDP =====

  set nominal-gdp sum [production * price] of firms  ;;此时liquidating 的公司production 是0 ，其实不加with [not liquidating?] 也没关系。
  ;; 实际GDP = 名义GDP / (CPI/100)
  if cpi != 0 [
    set real-gdp nominal-gdp / (cpi / 100)
  ]



  update-statistics
  set gdp-growth-history lput gdp-growth but-first gdp-growth-history
  ;plot-age-distribution-histogram
  ;plot-consumption-by-age-histogram


  tick
end

;; Endogenous startup entry. All signals are based on states inherited from the
;; preceding quarter, because this procedure runs before current-quarter firm
;; decisions and production. This avoids a same-tick GDP -> entry -> GDP loop.
to endogenous-firm-entry
  if theory-neutral-mode? [ stop ]
  set firm-entries-this-tick 0

  let covered-labour-force households with [in-lf?]
  let labour-slack 0
  if any? covered-labour-force [
    set labour-slack
      (count covered-labour-force with [not employed?]) / count covered-labour-force
  ]
  ;; 2% unemployment gives no labour-availability impulse; 10% or more saturates it.
  set firm-entry-labor-signal
    min list 1 (max list 0 ((labour-slack - 0.02) / 0.08))

  ;; A growing covered labour force is distinct from unemployment slack. It
  ;; captures new cohorts and coverage transitions that enlarge the pool from
  ;; which startups can recruit. A positive 0.3% quarterly increase saturates it.
  let labour-force-size count covered-labour-force
  let labour-force-growth 0
  if previous-covered-labor-force > 0 [
    set labour-force-growth
      (labour-force-size - previous-covered-labor-force) / previous-covered-labor-force
  ]
  set previous-covered-labor-force labour-force-size
  set firm-entry-labor-growth-signal
    min list 1 (max list 0 (labour-force-growth / 0.003))

  let active-firms firms with [not liquidating?]
  let active-capacity sum [production-capacity] of active-firms
  let demand-tightness 0
  if active-capacity > 0 [ set demand-tightness total-demand / active-capacity ]
  ;; Demand at 80% of capacity gives no impulse; 120% or more saturates it.
  set firm-entry-demand-signal
    min list 1 (max list 0 ((demand-tightness - 0.8) / 0.4))

  let lagged-growth mean gdp-growth-history
  ;; A positive four-quarter average of 2% per quarter saturates the growth signal.
  set firm-entry-growth-signal
    min list 1 (max list 0 (lagged-growth / 0.02))

  set firm-entry-profit-signal 1
  if any? active-firms [
    set firm-entry-profit-signal
      (count active-firms with [profits > 0]) / count active-firms
  ]

  ;; Funding guard. The bank has no separate regulatory-capital constraint, so
  ;; deposits relative to outstanding loans are used only to prevent startups
  ;; when the model bank lacks funding; it does not alter incumbent loan rules.
  set firm-entry-credit-signal 1
  if any? banks [
    let b one-of banks
    let deposits [total-deposits] of b
    let loans [total-loans] of b
    if loans > 0 [
      set firm-entry-credit-signal min list 1 (max list 0 (deposits / loans))
    ]
    if ticks > 0 and deposits <= 0 [ set firm-entry-credit-signal 0 ]
  ]

  ;; The same endogenous density mechanism is used in both periods. A startup
  ;; opportunity appears when the working-age population is large relative to
  ;; the active firm stock. Demand, lagged GDP growth, covered-labour growth and
  ;; incumbent profitability determine how much of that structural room can be
  ;; acted on; credit remains a funding guard. Historical establishment counts
  ;; do not enter this calculation.
  ;; Symmetrical structural carrying capacity in both periods: the total number
  ;; of firms sustainable by the working-age population at the calibrated absorption
  ;; scale (startup-workers-per-firm = 13.5). The potential workforce reflects the
  ;; demographic base under retirement age, providing structural room for business
  ;; creation across both periods identically without period-specific branches.
  let potential-workforce count households with [age < retirement-age or senior? = true]
  let sustainable-firm-stock potential-workforce / startup-workers-per-firm
  let firm-stock-gap max list 0 (sustainable-firm-stock - count active-firms)
  let firm-density-signal
    min list 1 (firm-stock-gap / max list 1 (0.50 * count active-firms))
  let macro-support
    (0.25 * firm-entry-demand-signal
      + 0.20 * firm-entry-growth-signal
      + 0.25 * firm-entry-labor-growth-signal
      + 0.30 * firm-entry-profit-signal)
  set firm-entry-opportunity
    firm-entry-credit-signal * firm-density-signal * (0.30 + 0.70 * macro-support)
  set firm-entry-opportunity min list 1 (max list 0 firm-entry-opportunity)
  ;; Business formation reacts with a standard EWMA planning/registration lag (2.5-year horizon)
  ;; rather than converting a single-quarter macro signal immediately into firm creation.
  set startup-opportunity-stock
    0.90 * startup-opportunity-stock + 0.10 * firm-entry-opportunity

  let active-count count active-firms
  set firm-closures-this-tick 0

  ;; Permanent exits may be replaced, while net expansion is generated solely
  ;; by the endogenous opportunity above. The observed establishment series is
  ;; never read after setup.
  let expected-replacements
    startup-replacement-rate * permanent-firm-exits-last-tick
  let expected-expansion
    active-count * startup-base-rate * startup-opportunity-stock
  let expected-entries
    expected-replacements + expected-expansion
  let entry-cap max list 1 ceiling (startup-max-rate * max list 1 active-count)
  let entrants min list entry-cap (draw-count expected-entries)

  if entrants > 0 [
    create-endogenous-firms entrants
    set firm-entries-this-tick entrants
  ]

end

;; Startups enter below incumbent scale, initially with no workers. They create
;; vacancies in the current quarter's normal firm-decision and labour-market
;; sequence and therefore do not receive an exogenous workforce or output.
to create-endogenous-firms [number-to-create]
  if number-to-create <= 0 [ stop ]

  let active-firms firms with [not liquidating?]
  let reference-production ini-production
  let reference-productivity ini-productivity
  let reference-wage ini-wage
  let reference-price ini-price
  if any? active-firms [
    set reference-production max list 0.1 mean [production-target] of active-firms
    set reference-productivity max list 0.01 mean [productivity] of active-firms
    set reference-wage max list 0.01 mean [wage-offer] of active-firms
    set reference-price max list 0.01 mean [price] of active-firms
  ]

  create-firms number-to-create [
    set liquidating? false
    set will-reorganize? false
    set workers []

    let startup-production max list 0.1 (reference-production * 0.35)
    set production 0
    set production-target startup-production
    set production-capacity 0
    set sales 0
    set inventories 0

    set price reference-price * (0.995 + random-float 0.01)
    set profits 0
    set wage-offer reference-wage
    set productivity reference-productivity * (0.99 + random-float 0.02)

    let planned-workers max list 1 round (startup-production / productivity)
    set cash buffer-periods * wage-offer * planned-workers
    set firm-kappa kappa * (0.8 + random-float 0.4)
    set equity cash / (firm-kappa + 1)
    set debt cash - equity
    set leverage debt / max list equity 1e-6

    set missed-payments 0
    set payment-record n-values phi [0]
    set actual-loan 0
    set credit-rating 1
    set firm-interest-rate (item (min list ticks (length policy-rates - 1)) policy-rates) / 100 / 4
    set vacancies 0

    setxy random-xcor random-ycor
    set shape "factory"
    set color blue
  ]
end

to firm-decisions
  if liquidating? [ stop ]






  ;; v4: quantity rule uses the same inventory benchmark as the pricing rule (symmetric increase / decrease)
  let inventory-benchmark production-target * initial-inventory-ratio
  ifelse theory-neutral-mode? [
    ;; pure-theory: original BAM rule (Delli Gatti et al. 2011): compare own stock-out and own price with the market
    ifelse inventories = 0 and price >= previous-market-price [
      set production-target production-target * (1 + random-float production-adjustment)
    ][
      if inventories > 0 and price < previous-market-price [
        set production-target production-target * (1 - random-float production-adjustment)
      ]
    ]
  ][
  ifelse inventories < inventory-benchmark [
    set production-target production-target * (1 + random-float production-adjustment)
  ][
    if inventories > inventory-benchmark [
      set production-target production-target * (1 - random-float production-adjustment)
    ]
  ]
  ]

  set production-capacity productivity * length workers
  if theory-neutral-mode? [ set production-target min list production-target (1.2 * productivity * max list 1 length workers) ]
  let desired-workers ceiling (production-target / productivity)
  if desired-workers < 0 [set desired-workers 0]
  let expired-workers []
  let retiring-workers []
  let active-workers workers
  foreach active-workers [ w ->
    if [contract-end] of w <= ticks [
      set expired-workers lput w expired-workers
    ]
    if [age] of w >= retirement-age and [senior?] of w != true [
      set retiring-workers lput w retiring-workers
    ]
  ]
  foreach retiring-workers [ w ->
    ask w [
      set employed? false
      set employer nobody
      set contract-end 0
    ]
    set workers remove w workers
  ]

  ;; Contract renewal must compare desired employment with workers whose
  ;; contracts have not expired.  The former code counted expired workers in
  ;; current-workers, then could both renew and dismiss the same worker because
  ;; it used two consecutive `if` statements.  That generated an artificial
  ;; five-year unemployment cycle when contract-duration = 20 quarters.
  set expired-workers filter [ w -> member? w workers ] expired-workers
  let continuing-workers length workers - length expired-workers
  let renewals-needed min list length expired-workers
    (max list 0 (desired-workers - continuing-workers))
  let renewals-left renewals-needed

  foreach shuffle expired-workers [ w ->
    ifelse renewals-left > 0 [
      ask w [
        set contract-end ticks + contract-duration
        set initial-wage [wage-offer] of myself
      ]
      set renewals-left renewals-left - 1
    ][
      ask w [
        set employed? false
        set employer nobody
        set contract-end 0
      ]
      set workers remove w workers
    ]
  ]

  let current-workers length workers
  set vacancies 0
  if current-workers < desired-workers [
    set vacancies desired-workers - current-workers
  ]

  ifelse theory-neutral-mode? [
    ;; pure-theory: wage rises when the firm has unfilled vacancies, falls when it has more workers than it needs
    let wage-shock random-float 0.02
    if vacancies > 0 [ set wage-offer wage-offer * (1 + wage-shock) ]
    if vacancies = 0 and length workers > desired-workers [ set wage-offer wage-offer * (1 - wage-shock) ]
    set wage-offer max list wage-offer (0.3 * ini-wage)
  ][ ifelse wage-mode = "estimated wage norm" [
    ;; v4.5: common annual wage norm estimated on 1977-2024 data, applied quarterly; floor: minimum wage
    set wage-offer max list (wage-offer * (1 + wage-norm-q)) minimum-wage
  ][ ifelse endogenous-wage? [
    ;; v4.5: firm-level endogenous wage (forecast; historical back-test). Up by U(0,h) when the firm posts vacancies;
    ;; two-sided rule also cuts by U(0,h) when it has no vacancy and more workers than it needs. Floor: minimum wage.
    let wage-shock random-float wage-adjustment-h
    if vacancies > 0 [ set wage-offer wage-offer * (1 + wage-shock) ]
    if wage-mode != "endogenous one-sided" and vacancies = 0 and length workers > desired-workers [ set wage-offer wage-offer * (1 - wage-shock) ]
    set wage-offer max list wage-offer minimum-wage
  ][
  if ticks < length wage-increase-rates [
  let g item ticks wage-increase-rates   ;; g 是本季度增长率，例如 0.003 代表 +0.3%
  set wage-offer wage-offer * (1 + g)
  ]
  ] ] ]

  foreach workers [ w ->
    ask w [
      set initial-wage [wage-offer] of myself
    ]
  ]
  set production production-target
  if production > production-capacity [
    set production production-capacity
  ]
  let avg-cost 0
  if production > 0 and length workers > 0 [
    let total-wage wage-offer * length workers
    let employer-pension-contribution total-wage * (tau-w / 2)
    set avg-cost (total-wage + employer-pension-contribution + firm-interest-rate * debt) / production ;算上养老金的平均成本
  ]


  let target-inventory production-target * initial-inventory-ratio

  ;; 经典对称供求定价法则：以目标安全库存为基准中轴（两期完全同构统一，无游离参数）
  ifelse theory-neutral-mode? [
    ifelse inventories = 0 and price < previous-market-price [
      set price price * (1 + random-float price-adjustment)
    ][
      if inventories > 0 and price >= previous-market-price [
        set price price * (1 - random-float price-adjustment)
      ]
    ]
  ][
  if exp-price-q != 0 [ set price price * (1 + exp-price-q) ]   ;; v4.5 test: firms raise prices in line with expected inflation
  ;; v4.5 test: cost pricing (all windows when cost-pricing = "on"). The price moves with the firm's normal unit labour cost,
  ;; wage x (1 + employer contribution) / productivity, so the mark-up over normal cost is kept; the inventory rule below adds demand.
  ;; normal cost = mean of the last four quarters (annual normal unit cost), so quarterly productivity noise is not passed on
  let ulc-now wage-offer * (1 + tau-w / 2) / productivity
  if not is-list? ulc-hist [ set ulc-hist [] ]
  set ulc-hist lput ulc-now ulc-hist
  if length ulc-hist > 4 [ set ulc-hist but-first ulc-hist ]
  let ulc-ma mean ulc-hist
  if cost-pricing = "on" and ulc-prev > 0 and length ulc-hist = 4 [
    set price price * (ulc-ma / ulc-prev)
  ]
  set ulc-prev ulc-ma
  ifelse inventories < target-inventory [
    set price price * (1 + random-float price-adjustment)
  ][
    if inventories > target-inventory [
      set price price * (1 - random-float price-adjustment)
    ]
  ]
  ]
  set price max (list price avg-cost)

end

to rematch-laid-off
  ;; Workers dismissed after this tick's labour market (financial firing, bankruptcy)
  ;; get one more search round in the same quarter, with the same search rule.
  let seekers households with [just-laid-off? = true and in-lf? and not employed?]
  ask seekers [
    let pool firms
    let potential-firms n-of (min list job-application count pool) pool
    let best-firm nobody
    let best-wage 0
    foreach sort-on [(- wage-offer)] (potential-firms with [vacancies > 0 and not liquidating?]) [ f ->
      if [wage-offer] of f > best-wage [
        set best-wage [wage-offer] of f
        set best-firm f
      ]
    ]
    if is-agent? best-firm and random-float 1 < job-match-probability [
      set employed? true
      set employer best-firm
      set contract-end ticks + contract-duration
      set initial-wage [wage-offer] of best-firm
      ask best-firm [
        set workers lput myself workers
        set vacancies vacancies - 1
      ]
    ]
  ]
  ask households [ set just-laid-off? false ]
end

to labor-market
  ;; drop dead / departed workers still listed by liquidating firms (they skip firm-decisions)
  ask firms [ let me self set workers filter [ w -> is-agent? w and [employer] of w = me ] workers ]
  set total-vacancies sum [vacancies] of firms
  let unemployed-workers households with [in-lf? and not employed?]
  ask unemployed-workers [
    let M job-application
    let potential-firms n-of (min list M count firms) firms
    if is-agent? employer and member? employer firms and [vacancies > 0] of employer [
      set potential-firms (turtle-set potential-firms employer)
    ]
    let best-firm nobody
    let best-wage 0
    foreach sort-on [(- wage-offer)] (potential-firms with [vacancies > 0]) [ f ->
      if [wage-offer] of f > best-wage [
        set best-wage [wage-offer] of f
        set best-firm f
      ]
    ]
    if is-agent? best-firm and random-float 1 < job-match-probability [
      set employed? true
      set employer best-firm
      set contract-end ticks + contract-duration
      set initial-wage [wage-offer] of best-firm
      ask best-firm [
        set workers lput myself workers
        set vacancies vacancies - 1
      ]
    ]
  ]
  ask firms [
    foreach workers [ w ->
      ask w [
        set initial-wage [wage-offer] of myself
      ]
    ]
  ]
end

to update-production-capacity
  if liquidating? [
    set production-capacity 0
    stop
  ]

  set production-capacity productivity * length workers
end

to produce
  if liquidating? [
    set production 0
    stop
  ]
  set production min (list production-target production-capacity)
  set inventories inventories + production
end


to apply-for-loan
  if liquidating? [ set actual-loan 0 stop ]

  set actual-loan 0
  let wage-bill wage-offer * length workers
  let employer-pension-contribution wage-bill * (tau-w / 2)
  let required-labor-payment wage-bill + employer-pension-contribution ;申请贷款的时候要算上给员工缴纳的养老金

  if cash < required-labor-payment [
    let loan-request max (list (required-labor-payment - cash) 0)
    if credit-rating > credit-threshold [
      set actual-loan loan-request
      ask one-of banks [
        set total-loans total-loans + loan-request
        set loans-portfolio lput (list myself loan-request) loans-portfolio
      ]
    ]
  ]
end

to check-financial-firing
  ask firms [
    if liquidating? [ stop ]

    let wage-bill wage-offer * length workers
    let employer-pension-contribution wage-bill * (tau-w / 2)
    let labor-cost wage-bill + employer-pension-contribution

    let can-pay-labor-cost? (cash + actual-loan >= labor-cost)

    if not can-pay-labor-cost? [
      let desired-workers ceiling (production-target / productivity)
      let excess-workers length workers - desired-workers
      if excess-workers > 0 [
        let workers-to-fire n-of excess-workers workers
        foreach workers-to-fire [ w ->
          ask w [
            set employed? false
            set employer nobody
            set contract-end 0
            set just-laid-off? true
          ]
          set workers remove w workers
        ]
        set production-capacity productivity * length workers
      ]
    ]
  ]
end

to age-and-retire
  set age age + 1
  set young? age <= youth-age-limit
  if age >= retirement-age [set color red]
  if age < retirement-age and age <= youth-age-limit [set color yellow]
  if age < retirement-age and age > youth-age-limit [set color green]
  if forecast-mode? and age = retirement-age [ set pension-log-index cum-slide ]   ;; v4.5: new award carries the cumulative macro slide
  if forecast-mode? and senior-work = "on" [ senior-birthday ]
  if age >= retirement-age and employed? and senior? != true [
    set employed? false
    set employer nobody
    set contract-end 0
    set color red
  ]
  if employed? and ticks >= contract-end [
  let old-employer employer
  set employed? false
  set employer nobody
  if is-agent? old-employer [
    ask old-employer [
      set workers remove myself workers
    ]
  ]
]
end

to update-income ; 更新收入（利息+养老金）
  let interest-income savings * savings-return-rate
  ifelse employed? [
    if is-agent? employer [
      let current-wage [wage-offer] of employer
      set income current-wage * (1 - tau-w / 2) + interest-income
      if covered? [ set covered-employment-quarters covered-employment-quarters + 1 ]
      set lifetime-wages lput current-wage lifetime-wages
      if length lifetime-wages > full-career-covered-quarters [
        set lifetime-wages but-first lifetime-wages
      ]
    ]
  ][
    ifelse age >= retirement-age or (age >= early-pension-age and covered-employment-quarters >= min-qualifying-quarters) [
      ifelse length lifetime-wages > 0 [
        let avg-lifetime-wage mean lifetime-wages
        ;; Pro-rata accrual: a full pension needs a full career of covered quarters, so a
        ;; member who spent part of the working life outside coverage draws proportionally less.
        set pension ifelse-value (covered-employment-quarters >= min-qualifying-quarters) [ avg-lifetime-wage * pension-replace-scale * (min list 1 (covered-employment-quarters / full-career-covered-quarters)) ] [ 0 ]
        if pension-log-index != 0 [ set pension pension * exp pension-log-index ]   ;; v4.5 forecast: price indexation less macro slide
        if age < retirement-age [ set pension pension * special-benefit-share ]   ;; special benefit (ages 60-64, 2009-2018): 1 = paid in full (baseline); sensitivity only
      ][
        set pension 0
      ]
      set income pension + interest-income
    ][

      set income  interest-income


    ]
  ]
  ;; v4.5 forecast: an employed household aged 65-69 draws its old-age pension as well as its wage
  ;; (working-pensioner suspension above 620,000 yen a month from April 2026 is not modelled)
  if employed? and senior? = true and age >= retirement-age [
    set pension ifelse-value (length lifetime-wages > 0 and covered-employment-quarters >= min-qualifying-quarters) [ mean lifetime-wages * pension-replace-scale * (min list 1 (covered-employment-quarters / full-career-covered-quarters)) ] [ 0 ]
    if pension-log-index != 0 [ set pension pension * exp pension-log-index ]
    set income income + pension
  ]
  if covered? or age >= retirement-age [ set income income + div-per-hh ]   ;; v4.1: dividends only to covered + retired households
end


to calculate-demand
  let avg-price mean [price] of firms

  ;; 分组
  let employed-hh households with [employed?]
  let unemployed-hh households with [not employed? and age < retirement-age and covered?]
  let retired-hh households with [age >= retirement-age]

  ;; 各组的income-driven部分
  let emp-income-budget sum [mpc-income-baseline * income] of employed-hh
  let unemp-income-budget sum [mpc-income-baseline * income] of unemployed-hh
  let ret-income-budget sum [mpc-income-baseline * income] of retired-hh

  ;; 各组的wealth-driven部分
  let emp-wealth-budget sum [mpc-wealth-baseline * savings] of employed-hh
  let unemp-wealth-budget sum [mpc-wealth-baseline * savings] of unemployed-hh
  let ret-wealth-budget sum [mpc-wealth-baseline * savings] of retired-hh



  let total-budget emp-income-budget + unemp-income-budget + ret-income-budget
                 + emp-wealth-budget + unemp-wealth-budget + ret-wealth-budget
  set total-demand total-budget / avg-price
end


to goods-market
  ;set market-price mean [price] of firms
  ask firms [
    set sales 0
    set revenue 0
  ]

  ;; Non-covered agents are outside the modelled economy: they are excluded from calculate-demand,
  ;; so they must also be excluded here, otherwise planned and realised demand use different populations.
  let shopping-households households with [(income > 0 or savings > 0) and (covered? or age >= retirement-age)]
  ask shopping-households [

let wealth-part (ifelse-value (wealth-consumption-cap > 0)
  [ min list (mpc-wealth-baseline * savings) wealth-consumption-cap ]
  [ mpc-wealth-baseline * savings ])

let consumption-budget (mpc-income-baseline * income) + wealth-part

    let visited-firms-list []
    let random-firms n-of (min list (consumer-choice - 1) count firms) firms
    set visited-firms-list sort random-firms
    if is-agent? preferred-firm and member? preferred-firm firms [
      set visited-firms-list lput preferred-firm visited-firms-list
    ]
    let sorted-firms sort-by [[a b] -> [price] of a < [price] of b] visited-firms-list
    let consumed 0
    let max-sales-firm nobody
    let max-sales 0
    foreach sorted-firms [ f ->
      if is-agent? f [
        let firm-price [price] of f
        let firm-inventories [inventories] of f
        if firm-price > 0 and firm-inventories > 0 [
          let units-to-buy min list ((consumption-budget - consumed) / firm-price) firm-inventories
          if units-to-buy > 0 [
            let purchase-cost units-to-buy * firm-price
            set consumed consumed + purchase-cost
            ask f [
              set sales sales + units-to-buy
              set revenue revenue + (units-to-buy * price)
              set inventories inventories - units-to-buy
              if inventories < 0 [set inventories 0]
              if sales > max-sales [
                set max-sales sales
                set max-sales-firm self
              ]
            ]
          ]
        ]
      ]
    ]
    set preferred-firm max-sales-firm
    set unmet-acc unmet-acc + max list 0 (consumption-budget - consumed)   ;; v4.5 diagnostic: demand that found no goods (unmet-share)
    set budget-acc budget-acc + consumption-budget
    set actual-consumption consumed
    set savings savings + income - consumed
  ]
  ;; v4.5 forecast (forecast-demand = "SNA 2024"): non-household final demand (government, investment, net exports), which the
  ;; household-only demand of earlier versions replaced by heavy dissaving. Budget = g-share x this quarter's household income
  ;; (moves with the size of the modelled economy); g-share is set so that the goods market clears at the 2024 opening with
  ;; household saving near zero (SNA). Purchases are spread over firms in proportion to their inventories.
  if forecast-mode? and forecast-demand = "SNA 2024" and g-share > 0 [
    if g-y0 = 0 [ set g-y0 nominal-gdp  set g-lf0 count households with [in-lf?]  set g-prod0 mean [productivity] of firms ]
    ;; "potential": real budget grows with potential output (covered labour force x productivity), valued at last quarter's CPI
    let g-pot g-y0 * (count households with [in-lf?] / g-lf0) * (mean [productivity] of firms / g-prod0) * (cpi / 100)
    let g-budget g-share * (ifelse-value g-base = "GDP" [ nominal-gdp ] [ ifelse-value g-base = "potential" [ g-pot ] [ sum [income] of shopping-households ] ])
    set budget-acc budget-acc + g-budget
    let g-spent 0
    let inv-total sum [inventories] of firms with [price > 0]
    if inv-total > 0 [
      ask firms with [price > 0 and inventories > 0] [
        let units min list inventories ((g-budget * inventories / inv-total) / price)
        set sales sales + units
        set revenue revenue + units * price
        set inventories inventories - units
        set g-spent g-spent + units * price
      ]
    ]
    set unmet-acc unmet-acc + max list 0 (g-budget - g-spent)
  ]
  set unmet-share ifelse-value budget-acc > 0 [ unmet-acc / budget-acc ] [ 0 ]
  set unmet-acc 0  set budget-acc 0
  ;; === 新增：成交加权均价 ===
  let total-sales sum [sales] of firms
  let total-revenue sum [revenue] of firms

  ifelse total-sales > 0
  [ set market-price total-revenue / total-sales ]   ;; 成交均价，销量大的企业权重高，反映实际市场成交，成交加权价格更接近真实CPI。
  ;;成交加权价格 < 简单平均价格, 说明：低价企业卖得更多, 符合需求规律（价格弹性）
  [ set market-price mean [price] of firms ]         ;; 没成交时兜底
end

to firm-financials

  if liquidating? [
    ; 只把销售收入加到现金里（goods-market 已经写 revenue）
    set cash cash + revenue
    ; debt 不动、工资不动、利息不动
    stop
  ]

  set cash cash + actual-loan
  set debt debt + actual-loan
  let wage-bill wage-offer * length workers
  let employer-pension-contribution wage-bill * (tau-w  / 2);; 新增：雇主缴费
  let interest-payment debt * firm-interest-rate
  let debt-repayment debt * debt-repayment-rate
  let total-payment interest-payment + debt-repayment
  set cash cash + revenue - wage-bill - employer-pension-contribution
  let cash-before-repayment cash
  set cash cash - total-payment
  let missed-this-period 0
  if cash < 0 [
    set missed-this-period 1
    set debt debt - cash
    set cash 0
  ]
  if missed-this-period = 0 [
    set debt debt - debt-repayment
    if debt < 0 [set debt 0]
  ]
  set payment-record but-first payment-record
  set payment-record lput missed-this-period payment-record
  set missed-payments sum payment-record
  set profits revenue - wage-bill - employer-pension-contribution - interest-payment
  set equity equity + profits


let profit-tax 0
if profits > 0 [
  set profit-tax profits * tau-pi
]


  set cash cash - profit-tax
  if cash >= 0 [
    ask one-of governments [
      set tax-income tax-income + profit-tax
    ]
  ]
  if cash < 0 [
    let paid-tax (profit-tax + cash)
    ask one-of governments [
      set tax-income tax-income + paid-tax
    ]
    set debt debt - cash
    set cash 0
  ]
  ;; v4: cash above the firm's own cash buffer is paid out to households as dividends next quarter
  let cash-keep buffer-periods * wage-offer * max list 1 length workers
  if cash > cash-keep [
    set dividend-pool dividend-pool + (cash - cash-keep)
    set cash cash-keep
  ]
;; ===== Balance sheet closure =====
  ;; ===== Balance sheet closure（唯一一次equity和leverage计算）=====
  let inventory-value inventories * price
  set equity cash + inventory-value - debt
  set equity max list equity 1e-6  ;; 统一用max list，不用if语句
  set leverage debt / equity
end

to bank-financial-update
  ask banks [
    let interest-income sum [debt * firm-interest-rate] of firms
    let interest-expense sum [savings * savings-return-rate] of households
    let new-bad-debt (bad-debt - previous-bad-debt)
    set profit interest-income - interest-expense - new-bad-debt
    set previous-bad-debt bad-debt
    set total-loans sum [debt] of firms
    set total-deposits sum [savings] of households

    ifelse initial-total-loans > 0
      [ set loan-index total-loans / initial-total-loans ]
      [ set loan-index 0 ]
  ]
end

to update-credit-rating
  ; 1. 计算信用评级（保持不变）
  set credit-rating (Phi - missed-payments) / Phi
  if credit-rating < 0 [set credit-rating 0]
  if credit-rating > 1 [set credit-rating 1]

  ; 2. 获取当期基准利率（超过真实数据长度后，冻结在最后一期的水平，避免越界报错）
  let base-rate (item (min list ticks (length policy-rates - 1)) policy-rates) / 100 / 4

  ; 3. 计算风险溢价（基于信用评级和杠杆率）
  let risk-premium 0

  ; 信用评级越低，溢价越高
  let credit-factor (1 - credit-rating)  ; 0到1，越高越差

  ; 杠杆率越高，溢价越高
  ;let leverage-factor min list (leverage / 3) 1  ;
let cash-leverage ifelse-value (cash > 0)
  [ debt / cash ]
  [ 99 ]  ;; 没有现金时设为极大值
let leverage-factor min list (cash-leverage / 10) 1

  ; 综合风险溢价：0.2% 到 4%
  set risk-premium 0.002 + (credit-factor * 0.015) + (leverage-factor * 0.015) + (random-float 0.008)

  ; 4. 最终利率 = 基准利率 + 风险溢价
  set firm-interest-rate base-rate + risk-premium

  ; 5. 设置上下限
  set firm-interest-rate min list firm-interest-rate 0.07   ;上限7%
end

to firm-exit-and-entry

  ;; =========================================================
  ;; 0) 选出“新触发破产且尚未进入清算”的企业
  ;; =========================================================
  let newly-bankrupt firms with [
    (not liquidating?) and (credit-rating < default-tolerance)
  ]



  set bankruptcies-this-tick count newly-bankrupt  ; 新增：统计本tick新破产数

  ;; =========================================================
  ;; 1) 新破产企业 -> 进入清算（不立刻 die、不搬库存到 globals）
  ;; =========================================================
  if any? newly-bankrupt [
    ask newly-bankrupt [
      ifelse random-float 1 < reorg-prob
      [ set will-reorganize? true ]
      [ set will-reorganize? false ]
    ]
    ;; v4.3: reorganising firms continue operating with their workers (civil rehabilitation);
    ;; their debts are settled and they are recapitalised in the same quarter, without a production stop
    let reorganising newly-bankrupt with [ will-reorganize? ]
    let exiting newly-bankrupt with [ not will-reorganize? ]
    if any? reorganising [ recapitalize-and-reset reorganising ]
    ask exiting [


      ;; 1.2 Only firms that exit permanently dismiss their workers; firms that will be
      ;;     reorganised keep them through liquidation (as under civil rehabilitation)
      if not will-reorganize? [
        foreach workers [ w ->
          ask w [
            set employed? false
            set employer nobody
            set contract-end 0
            set just-laid-off? true
          ]
        ]
        set workers []
      ]
      set vacancies 0

      ;; 1.3 进入清算状态：不生产，只卖库存
      set liquidating? true
      set production-target 0
      set production 0
      set production-capacity 0

      ;; 1.4 折价清仓：
      ; 找到正常企业的最低价
  let active-firms firms with [not liquidating? and credit-rating >= default-tolerance]

  ifelse any? active-firms [
    let market-low-price min [price] of active-firms

    set price market-low-price  * 0.95  ; 比市场最低价低5%
  ][

    set price price * 0.5  ; 兜底：如果没有正常企业，打5折
  ]


      ;; 1.5 关掉贷款（避免清算期继续借钱）
      set actual-loan 0
    ]
  ]

  ;; =========================================================
  ;; 2) 清算结束：库存卖空的清算企业 -> 银行结算 -> die 或重组
  ;; =========================================================
  let finished-liquidations firms with [ liquidating? and inventories <= 0 ]

  if any? finished-liquidations [

    ;; 2.1 分成“清算后死亡”和“清算后重组”
    let firms-to-die finished-liquidations with [ not will-reorganize? ]
    let firms-to-reorganize finished-liquidations with [ will-reorganize? ]

    ;; ---------------------------------------------------------
    ;; A) 清算后死亡：先结算银行坏账，再 die
    ;; ---------------------------------------------------------
    if any? firms-to-die [
      set permanent-firm-exits-this-tick
        permanent-firm-exits-this-tick + count firms-to-die
      ask firms-to-die [
        settle-bank-and-record-baddebt
        die
      ]
    ]

    ;; ---------------------------------------------------------
    ;; B) 清算后重组：先统一征税筹资，再批量重置
    ;; ---------------------------------------------------------
    if any? firms-to-reorganize [
      recapitalize-and-reset (turtle-set firms-to-reorganize)
    ]
  ]

end

to settle-bank-and-record-baddebt  ;; firm context

  ;; 清算结束后：库存已卖空，资产只剩 cash
  let total-assets max list cash 0
  let total-liabilities debt

  let recovery-rate 0
  if total-liabilities > 0 [
    set recovery-rate min list 1 (total-assets / total-liabilities)
  ]

  let recovered debt * recovery-rate
  let bad debt - recovered

  ask one-of banks [
    set bad-debt bad-debt + bad
  ]

  ;; 清算后旧账清零（重组前也需要这步）
  set cash 0
  set debt 0
  set equity 0
end

to recapitalize-and-reset

  [reorg-set]  ;; observer context

  ;; 模板企业：只从“正常经营且不清算”的企业里找
  let active-firms firms with [ (not liquidating?) and (credit-rating >= default-tolerance) ]

  ;; 1) 计算每家重组企业目标现金（用模板现金作参考）
  let target-cash-list []
  ask reorg-set [
    let target 100
    if any? active-firms [ set target [cash] of one-of active-firms ]
    set target-cash-list lput target target-cash-list
  ]
  let total-target sum target-cash-list

  ;; 2) 征财富税筹资
  let collected 0
  if total-target > 0 [
    let total-wealth sum [savings] of households
    if total-wealth > 0 [
      let tax-rate min (list (total-target / total-wealth) wealth-tax-cap)
      ask households [
        let pay savings * tax-rate
        set savings savings - pay
        if savings < 0 [ set savings 0 ]
        set collected collected + pay
      ]
    ]
  ]

  ;; 3) 分配比例（可能没筹够）
  let ratio 0
  if total-target > 0 [ set ratio min list 1 (collected / total-target) ]

  ;; 4) 批量重置企业
  let idx 0
  ask reorg-set [

    ;; 4.1 先把旧债结算掉（非常关键）
    settle-bank-and-record-baddebt

    ;; 4.2 复制模板参数（或兜底）
    if any? active-firms [
      let template one-of active-firms
      if production-target <= 0 [   ;; v4.3: only firms that stopped (liquidated) take the template's output level
        set production-target [production-target] of template
        set production [production] of template
      ]
      set productivity [productivity] of template
      set wage-offer [wage-offer] of template
      set price [price] of template
      let template-kappa [firm-kappa] of template
      set firm-kappa template-kappa
    ]
    if not any? active-firms
    [
      set production-target 5
      set production 0
      set productivity (1 + random-float 0.05)
      set wage-offer ini-wage
      set price ini-price
    ]

    ;; 4.3 新公司库存 = 0（守恒 + 避免凭空多出来）
    set inventories max list 0 inventories   ;; v4.3: an operating reorganised firm keeps its stock; a liquidated one has none

    ;; 4.4 注资到账
    let target item idx target-cash-list
    let cash-in target * ratio
    set idx idx + 1

    set cash cash-in
    set equity cash / (firm-kappa + 1)
    set debt cash - equity
    set leverage debt / max list equity 1e-6

    ;; 4.5 重置信用与状态
    set credit-rating 1
    set payment-record n-values phi [0]
    set missed-payments 0
    set firm-interest-rate (item (min list ticks (length policy-rates - 1)) policy-rates) / 100 / 4
    set actual-loan 0
    set vacancies 0

    ;; 4.6 退出清算状态
    set liquidating? false
    set will-reorganize? false
  ]

  ;; 5) 政府财政记账（可选：按你自己的口径）
  ask one-of governments [
    set recapitalization-tax recapitalization-tax + collected
    set fiscal-balance fiscal-balance + collected
  ]
end




to check-death
  let bin-index min (list (floor (age / 20)) (length death-prob - 1))
  let prob item 2 (item bin-index death-prob)

  if random-float 1 < prob or age >= max-lifespan [

    ;; ← 新增：记录死亡，按年龄组分桶
    record-death age

    if employed? and is-agent? employer [
      ask employer [
        set workers remove myself workers
        set production-capacity productivity * length workers
      ]
    ]
    ask one-of governments [
      set fiscal-balance fiscal-balance + [savings] of myself
    ]
    die
  ]
end

;; ===== Employees' Pension coverage flows =====
;; 1994-2003: entrants are the cohort reaching real age 15 (Japan 1994 population aged 5-14),
;; divided by 73.27 thousand per agent and multiplied by kappa = 0.45, the gross share of a cohort
;; that ever enters covered employment by age 24 (observed 42.9% in 1994-2003); the net coverage of
;; ages 15-59 (39.1%) then emerges from the exit and return rates rather than being imposed.
;; No exit schedule: agents leave only by death or by reaching the retirement age.
;; 2009-2018 (unchanged): per-tick entrants and exits by age group are the net residuals that reproduce the
;; official insured stocks by age (FY year-end totals x 5-year age shares). They are
;; not observed gross acquisitions. Exits net of deaths already applied by check-death.
to insured-flows
  if ticks >= length entrant-schedule [ stop ]
  let ins item ticks entrant-schedule
  let outs item ticks exit-schedule
  let dlist (list deaths-15-19 deaths-20-24 deaths-25-29 deaths-30-34 deaths-35-39 deaths-40-44 deaths-45-49 deaths-50-54 deaths-55-59 deaths-60-64)
  let b 0
  foreach ins [ x ->
    let k draw-count (x * n* * entrant-scale)   ;; entrant-scale: sensitivity only (baseline 1)
    let lo b * 20
    ifelse length ins = 1 and is-list? entry-age-points and not empty? entry-age-points [
      foreach entry-age-points [ pt ->
        let kg draw-count (x * n* * entrant-scale * item 1 pt)
        if kg > 0 [ create-households kg [ init-entrant (item 0 pt + random 4) ] ]
      ]
    ][
    ifelse length ins = 1 and is-list? entry-age-profile [
      ;; single total per tick: split over the entry-age profile, age uniform within each five-year bin
      let g 0
      foreach entry-age-profile [ sh ->
        let kg draw-count (x * n* * entrant-scale * sh)
        let glo g * 20
        if kg > 0 [ create-households kg [ init-entrant (glo + random 20) ] ]
        set g g + 1
      ]
    ][
      if k > 0 [ create-households k [ init-entrant (ifelse-value (length ins = 1) [0] [lo + random 20]) ] ]
    ]
    ]
    set b b + 1
  ]
  set b 0
  foreach outs [ x ->
    let owed draw-count (x * n*)
    let credit (item b death-credit) + (item b dlist)
    let k max list 0 (owed - credit)
    set death-credit replace-item b death-credit (max list 0 (credit - owed))
    let lo b * 20
    let pool households with [age >= lo and age < lo + 20 and age < retirement-age]
    if k > 0 and any? pool [ ask n-of (min list k count pool) pool [ leave-system ] ]
    set b b + 1
  ]
end

to-report draw-count [x]
  let f floor x
  report f + ifelse-value (random-float 1 < (x - f)) [1] [0]
end

to init-entrant [a]
  set just-laid-off? true   ;; new entrant: one search round in the quarter of entry before being counted
  set age a
  set young? age <= youth-age-limit
  set employed? false
  set covered? true
  set covered-employment-quarters 0
  set pool-origin ""
  set policy-eligible? false
  set initial-category3? false
  set income 0
  set pension 0
  set lifetime-wages []
  set savings ini-savings + random-float 1
  set employer nobody
  set contract-end 0
  set preferred-firm nobody
  set actual-consumption 0
  set initial-wage 0
  setxy random-xcor random-ycor
  set shape "person"
  set color yellow
end

to coverage-flows
  ;; Movement between covered and non-covered status. An agent who is not employed may take work
  ;; outside the scheme (small employer, non-regular work, self-employment) or leave the labour
  ;; force; a non-covered agent may come back into covered employment. Non-covered agents stay in
  ;; the model: they keep their age, savings and accrued wage history, so the pension entitlement
  ;; already earned is preserved, but they do not supply labour, are not counted as unemployed,
  ;; pay no contributions and are outside the goods market.
  set pol-attempts 0
  set pol-matched 0
  set pol-blocked 0
  if theory-neutral-mode? [ stop ]
  if ticks >= length entrant-schedule [ stop ]
  if length (item ticks entrant-schedule) > 1 [ stop ]

  ;; v4.4 coverage flows: net cohort-change rates by age, fixed at tick 0 from the EPI population before the window.
  ;; Below the retirement age a negative rate is a quarterly exit from coverage and a positive rate a quarterly
  ;; return (pool members of that age first, otherwise new adults); in the age bin just below the retirement age a
  ;; positive rate adds pensioners-to-be outside coverage; at or above the retirement age a positive rate adds
  ;; old-age right holders (late entitlement). The observed insured path is not an input.
  let joiners []
  let b 2
  foreach cohort-rates [ q ->
    let lo b * 20
    let hi lo + 20
    let n count households with [age >= lo and age < hi and (covered? or age >= retirement-age)]
    let k draw-count (n * abs q * cohort-rate-scale)   ;; cohort-rate-scale: sensitivity only (baseline 1)
    if k > 0 [
      ifelse q < 0 [
        if hi <= retirement-age [
          let cov households with [covered? and age >= lo and age < hi]
          ask n-of (min list k count cov) cov [
            if employed? and is-agent? employer [ ask employer [ set workers remove myself workers  set production-capacity productivity * length workers ] ]
            set employed? false  set employer nobody  set covered? false  set pool-origin "exit"  set policy-eligible? false  set color gray
          ]
        ]
      ][
        ifelse lo >= retirement-age [
          let tmpl households with [age >= lo and age < hi]
          if any? tmpl [ repeat k [ ask one-of tmpl [ hatch 1 [ set senior? false  set age lo + random 20  set employed? false  set employer nobody  set covered? false  set initial-category3? false  set policy-eligible? false  set color red ] ] ] ]
        ][
          ifelse hi >= retirement-age [
            let tmpl households with [age >= lo and age < hi]
            if any? tmpl [ repeat k [ ask one-of tmpl [ hatch 1 [ set senior? false  set age lo + random 20  set employed? false  set employer nobody  set covered? false  set pool-origin "exit"  set initial-category3? false  set policy-eligible? false  set color gray ] ] ] ]
          ][
            let pool households with [not covered? and age >= lo and age < hi]
            let from-pool n-of (min list k count pool) pool
            ask from-pool [ set joiners lput self joiners ]
            let extra k - count from-pool
            let tmpl households with [covered? and age >= lo and age < hi]
            if extra > 0 and any? tmpl [ repeat extra [ ask one-of tmpl [ hatch 1 [ set senior? false  set age lo + random 20  set employed? false  set employer nobody  set covered? false  set initial-category3? false  set policy-eligible? false  set joiners lput self joiners ] ] ] ]
          ]
        ]
      ]
    ]
    set b b + 1
  ]
  ;; (3) coverage policy (2009-2018 only): persons enrolled by the JPS enrolment drive and the October 2016 extension join
  ;; from the non-covered pool with their own employer (not through vacancies), as administrative counts, not as a stock target.
  if is-list? policy-enrolment and ticks < length policy-enrolment [
    let kp draw-count (item ticks policy-enrolment * n*)
    let ppool households with [not covered? and age < retirement-age and age >= 40]
    let pj n-of (min list kp count ppool) ppool
    ask pj [ set joiners lput self joiners  set pool-origin "policy" ]
  ]
  let unplaced []
  foreach joiners [ h ->
    ask h [
      set pol-attempts pol-attempts + 1
      let open ifelse-value pool-origin = "policy" [ no-turtles ] [ firms with [vacancies > 0 and not liquidating?] ]
      ifelse any? open [
        let f max-one-of open [wage-offer]
        set covered? true  set employed? true  set employer f
        set contract-end ticks + contract-duration
        set initial-wage [wage-offer] of f
        set pool-origin ""
        set color ifelse-value young? [yellow] [green]
        ask f [ set workers lput myself workers  set vacancies vacancies - 1  set production-capacity productivity * length workers ]
        set pol-matched pol-matched + 1
      ][ set unplaced lput self unplaced ]
    ]
  ]
  if not empty? unplaced [
    let nf draw-count (length unplaced / 2.3)
    let max-who max [who] of turtles
    create-endogenous-firms nf
    let new-firms firms with [who > max-who]
    if not any? new-firms [ set new-firms (turtle-set max-one-of firms with [not liquidating?] [who]) ]
    foreach unplaced [ h ->
      ask h [
        let f one-of new-firms
        set covered? true  set employed? true  set employer f
        set contract-end ticks + contract-duration
        set initial-wage [wage-offer] of f
        set pool-origin ""  set policy-eligible? false
        set color ifelse-value young? [yellow] [green]
        ask f [ set workers lput myself workers ]
      ]
    ]
    ask new-firms [
      set production-capacity productivity * length workers
      ifelse who > max-who [
        set production-target productivity * max list 0.1 (length workers - 0.5)
        set inventories production-target * initial-inventory-ratio
      ][
        set production-target max list production-target (productivity * max list 0.1 (length workers - 0.5))
      ]
    ]
    set pol-blocked pol-blocked + length unplaced
  ]
end


to leave-system
  if employed? and is-agent? employer [
    ask employer [
      set workers remove myself workers
      set production-capacity productivity * length workers
    ]
  ]
  die
end

to record-death [a]
  let idx min (list (floor (a / 20)) 17)   ;; 注意：上限改成 17（共 18 档）

  (ifelse
    idx = 0  [ set deaths-15-19   deaths-15-19   + 1 ]
    idx = 1  [ set deaths-20-24   deaths-20-24   + 1 ]
    idx = 2  [ set deaths-25-29   deaths-25-29   + 1 ]
    idx = 3  [ set deaths-30-34   deaths-30-34   + 1 ]
    idx = 4  [ set deaths-35-39   deaths-35-39   + 1 ]
    idx = 5  [ set deaths-40-44   deaths-40-44   + 1 ]
    idx = 6  [ set deaths-45-49   deaths-45-49   + 1 ]
    idx = 7  [ set deaths-50-54   deaths-50-54   + 1 ]
    idx = 8  [ set deaths-55-59   deaths-55-59   + 1 ]
    idx = 9  [ set deaths-60-64   deaths-60-64   + 1 ]
    idx = 10 [ set deaths-65-69   deaths-65-69   + 1 ]
    idx = 11 [ set deaths-70-74   deaths-70-74   + 1 ]
    idx = 12 [ set deaths-75-79   deaths-75-79   + 1 ]
    idx = 13 [ set deaths-80-84   deaths-80-84   + 1 ]
    idx = 14 [ set deaths-85-89   deaths-85-89   + 1 ]
    idx = 15 [ set deaths-90-94   deaths-90-94   + 1 ]
    idx = 16 [ set deaths-95-99   deaths-95-99   + 1 ]
             [ set deaths-100plus deaths-100plus + 1 ]   ;; idx >= 17
  )
end

to maintain-firm-density
  if theory-neutral-mode? [ stop ]
  ;; v4.3: same firm-entry rule in every scenario. New firms enter whenever the number of firms per covered
  ;; working-age person falls below its value at the start of the run, so labour demand keeps pace with the
  ;; labour force whatever the demographic input. When firms grow at least as fast as the covered labour force
  ;; (the Japanese EPI baselines, where enrolled employers bring their firms), the rule does not bind.
  let lf count households with [in-lf?]
  if not is-number? firm-density0 or firm-density0 = 0 [ set firm-density0 count firms / max list 1 lf stop ]
  let gap round (firm-density0 * lf) - count firms
  if gap > 0 [
    let avg-target mean [production-target] of firms with [not liquidating?]
    let max-who max [who] of turtles
    create-endogenous-firms gap
    ;; an entering firm is planned at the size of an average incumbent, so that firm density also means job density
    ask firms with [who > max-who] [ set production-target avg-target ]
  ]
end

to add-new-births
  if (not theory-neutral-mode?) and (length entrant-schedule > 0) [ insured-flows stop ]
  let entrants 0

  ifelse theory-neutral-mode? [
    ;; Replace every exit one-for-one. With a uniform initial age structure and
    ;; zero stochastic mortality this keeps population size and age composition
    ;; stationary without importing a historical cohort schedule.
    ;; v4.2: target is the fixed synthetic population; household-count is overwritten each tick by update-statistics,
    ;; and births now run before check-death, so using it would never replace deaths
    set entrants max list 0 (round (500 * n*) - count households)
  ][
    ;; v4.3: the yearly cohort enters in four equal quarterly parts (as the quarterly EPI entrant schedule does)
    let year-index floor (ticks / 4)
    let clamped-year-index min list year-index (length birth-rates-list - 1)
    set entrants draw-count ((item clamped-year-index birth-rates-list) / 4)
  ]

  if entrants > 0 [
    create-households entrants [
      set age 0
      set young? true
      set employed? false
      set covered? true
      set pool-origin ""
      set policy-eligible? false
      set initial-category3? false
      set income 0
      set pension 0
      set lifetime-wages []
      set savings ini-savings + random-float 1
      set employer nobody
      set contract-end 0
      set preferred-firm nobody
      set actual-consumption 0
      set initial-wage 0
      set young? true
      setxy random-xcor random-ycor
      set shape "person"
      set color yellow
    ]
  ]
end

to update-pensions ;  更新养老金的计算(收取，发放，投资收益)

  let prev-balance [pension-balance] of one-of governments

  let contributors households with [employed? and in-lf?]

  ;; ===== 1. 当期投资收益（按季度复利,只对期初 balance 计息） =====
  ;; 关键修复:把年化收益率转换为季度复利,在收缴费之前对期初 balance 应用,
  ;; 避免"当季新缴费立刻享受全年投资收益"的过度放大。
  let year-index floor (ticks / 4)
  ;; 新增：超过真实历史数据长度后，冻结在最后一年的投资收益率，而不是停止计息(原来会变相变成0%收益)
  let clamped-pension-year-index min list year-index (length pension-annual-returns - 1)
  if clamped-pension-year-index >= 0 [
    let annual-r item clamped-pension-year-index pension-annual-returns
    let quarterly-r (1 + annual-r) ^ 0.25 - 1   ;; 年化 → 季度复利
    ask governments [
      set pension-balance pension-balance * (1 + quarterly-r)
    ]
  ]

  ;; ===== 2. 当期缴费（税前工资 × 费率） =====
  let total-wage-bill sum [[wage-offer] of employer] of contributors
  ;; v4.5 forecast: total-remuneration contribution base (総報酬制, FY2003 on): standard monthly remuneration (incl. overtime and
  ;; allowances) plus standard bonus, relative to scheduled earnings. 2024: (12 x 359.6 + 954.7) / (12 x 330.4) = 1.329
  ;; (MHLW Basic Survey on Wage Structure 2024, general workers, Table 1, all industries). Historical windows: 1 (unchanged).
  if forecast-mode? [ set total-wage-bill total-wage-bill * contribution-base-factor ]
  let employee-contributions total-wage-bill * tau-w / 2  ;; 雇员缴费
  let employer-contributions total-wage-bill * tau-w / 2  ;; 雇主缴费
  let total-contributions employee-contributions + employer-contributions
  set pension-contributions total-contributions

  ask governments [
    set pension-balance pension-balance + total-contributions
    set pension-expenditure 0
  ]

  ;; ===== 3. 记录并支付当期养老金支出 =====
  let retirees households with [age >= retirement-age or (age >= early-pension-age and not employed? and pension > 0)]
  let total-benefits (sum [pension] of retirees) * (1 + basic-pension-overhead-rate)
  set pension-benefits total-benefits

  ask governments [
    set pension-expenditure total-benefits
    set pension-balance pension-balance - total-benefits
  ]

  ;; v4.5: state subsidy (国庫負担) as a separate revenue of the Employees' Pension account: share of real expenditure,
  ;; fiscal-year values from MHLW 2024 actuarial valuation report, Table 2-2-14 (国庫負担 / 支出合計（実質）)
  set pension-subsidy 0
  if state-subsidy = "on" and is-list? subsidy-share-path and not empty? subsidy-share-path [
    set pension-subsidy total-benefits * item (min list (floor (ticks / 4)) (length subsidy-share-path - 1)) subsidy-share-path
    ask governments [ set pension-balance pension-balance + pension-subsidy ]
  ]
  ;; ===== 4. pension growth =====
  let new-balance [pension-balance] of one-of governments

  ;; ---- 季度增长率 ----
  ifelse prev-balance > 0
  [
    set pension-growth (new-balance - prev-balance) / prev-balance
  ]
  [
    set pension-growth 0
  ]

  ;; v4.5: reserve coverage in years (opening stock of the calendar year / its four benefit flows)
  set cov-year-benefits cov-year-benefits + total-benefits
  if ticks mod 4 = 3 [
    set cov-annual ifelse-value (cov-year-benefits > 0) [ cov-year-open / cov-year-benefits ] [ false ]
    set cov-year-open new-balance
    set cov-year-benefits 0
  ]
  ;; ---- 年度增长率(每年末记录) ----
  if ticks mod 4 = 3 [
    ifelse previous-year-pension-balance > 0
    [
      set annual-pension-growth
        (new-balance - previous-year-pension-balance)
        / previous-year-pension-balance
    ]
    [
      set annual-pension-growth 0
    ]
    set previous-year-pension-balance new-balance
  ]


end



to update-statistics
  let temp-cpi cpi
  let young-workers households with [age <= youth-age-limit and age < retirement-age and covered?]
  let old-workers households with [age > youth-age-limit and in-lf?]
  let unemployed-young young-workers with [not employed?]
  let unemployed-old old-workers with [not employed?]
  let total-unemployed households with [in-lf? and not employed?]
  set young-unemployment ifelse-value (count young-workers > 0)
    [count unemployed-young / count young-workers] [0]
  set old-unemployment ifelse-value (count old-workers > 0)
    [count unemployed-old / count old-workers] [0]
  set total-unemployment ifelse-value (count young-workers + count old-workers > 0)
    [count total-unemployed / (count young-workers + count old-workers)] [0]

  let labour-force count households with [in-lf?]

  set vacancy-rate ifelse-value (labour-force > 0)
    [total-vacancies / labour-force] [0]
  let n ticks + 1
  set avg-young-unemployment ((n - 1) * avg-young-unemployment + young-unemployment) / n
  set avg-old-unemployment ((n - 1) * avg-old-unemployment + old-unemployment) / n
  let employed-households households with [employed?]
  set average-wage ifelse-value (count employed-households > 0)
    [mean [income / (1 - tau-w / 2)] of employed-households] [0]
  set avg-income mean [income] of households
  set total-workers count households with [age < retirement-age]
  set household-count count households


  ;; Okun variables
;; v4.4: the first simulated quarter is the base period, as in the observed series (first-quarter growth = 0 in real-data1/2)
set gdp-growth 0
if previous-real-gdp > 0 and ticks > 0 [
  set gdp-growth (real-gdp - previous-real-gdp) / previous-real-gdp
]

set delta-unemployment total-unemployment - previous-unemployment

set previous-real-gdp real-gdp
set previous-unemployment total-unemployment
end

to-report tanh [x]
  ifelse abs x > 20 [
    report ifelse-value (x > 0) [1] [-1]
  ] [
    report (exp(x) - exp(- x)) / (exp(x) + exp(- x))
  ]
end

to plot-age-distribution-histogram
  set-current-plot "Age Distribution"
  clear-plot
  set-plot-x-range 0 90
  set-plot-y-range 0 150
  set-histogram-num-bars 10
  let age-list []
  ask households [
    let actual-age min list (int (age / 4)) (max-lifespan / 4)
    set age-list lput actual-age age-list
  ]
  histogram age-list
end

to plot-consumption-by-age-histogram
  set-current-plot "Avg Consumption by Age Groups"
  clear-plot
  set-plot-x-range 0 90
  set-plot-y-range 0 6
  set-histogram-num-bars 10
  let age-avg-consumption-list []
  let age-bins n-values 10 [0]
  let age-counts n-values 10 [0]
  ask households [
    let age-bin min list (int (age / 40)) 9
    set age-bins replace-item age-bin age-bins (item age-bin age-bins + actual-consumption)
    set age-counts replace-item age-bin age-counts (item age-bin age-counts + 1)
  ]
  let bin-index 0
  repeat 10 [
    let avg-consumption 0
    if item bin-index age-counts > 0 [
      set avg-consumption (item bin-index age-bins) / (item bin-index age-counts)
    ]
    let weight max list 1 (int (avg-consumption / 5))
    repeat weight [
      set age-avg-consumption-list lput (bin-index * 9) age-avg-consumption-list
    ]
    set bin-index bin-index + 1
  ]
  histogram age-avg-consumption-list
end



;may god unite-us-in-heaven

;; =====================================================================
;; v4.5 forecast, 2025 Q1 - 2050 Q4 (104 quarters). Opening position at end-2024.
;; All inputs and sources: Japan_2024_2050_data_collection_EN (sheets v4.4 opening inputs 2024,
;; insured projection 2024, household age 2024, AI productivity path, mortality projection) and sources_EN.
;; =====================================================================
to setup-forecast-2024
  ;; horizon: tick 0 = end-2024 opening position; 2025 Q1 is the first simulated quarter; runs to the end of forecast-end-year
  set max-ticks 4 * (forecast-end-year - 2024)
  ;; Employees' Pension population at the start of 2025 (FY2023 year-end stocks, N = 769):
  ;; insured under 65 (42,110 thousand x WINET L116140 2023 age shares) / (1 - u), u = 4.0% (15-24) and 2.31% (25-64), 2025Q1 LFS;
  ;; plus 老齢 right holders 65+ (FY2023, 事業の概況 表12-13), 85+ split by the Oct-2024 population; 73.27 thousand persons per agent.
  set household-count 769 * n*
  set age-distributions [ [0 20 2] [20 40 35] [40 60 61] [60 80 59] [80 100 61] [100 120 67] [120 140 78] [140 160 81] [160 180 67] [180 200 51] [200 220 42] [220 240 54] [240 260 46] [260 280 34] [280 300 18] [300 360 13] ]
  set age-distributions map [dist -> (list (item 0 dist) (item 1 dist) (round ((item 2 dist) * n*)))] age-distributions
  ;; Category III insured at the end of FY2023 (6,856,286 persons, WINET L116060) = 93.6 agents per n*;
  ;; age profile 25-59 of persons outside coverage in 2024 (Oct-2024 population minus insured)
  set noncovered-pool-dist [ [40 60 9.741] [60 80 9.953] [80 100 11.354] [100 120 12.893] [120 140 14.524] [140 160 18.115] [160 180 16.997] ]
  ;; covered establishments FY2023 year-end 2,791 thousand (事業の概況 表3); same scale rule as 2009 (28.0 x establishments / 1,587)
  set historical-establishment-counts [2791 2881]
  set historical-initial-firms-per-scale 28.0 * 2791 / 1587
  set firm-count round (historical-initial-firms-per-scale * n*)
  set kappa 0.8
  set retirement-age 200
  ;; v4.5 (senior-work = "on"): EPI insured persons aged 65-69 (EPI coverage runs to age 70). Annual continuation ratios
  ;; N(a, y) / N(a-1, y-1) for a = 65..69, FY2025-FY2050, from the 2024 valuation's projected insured persons by single age
  ;; (旧厚年２号, both sexes, 労働参加漸進; 被保険者数推計 files 02 / 11 / 14 by mortality variant). Ratios are net of deaths,
  ;; so the model divides them by its own survival probability.
  set senior-retention-path (ifelse-value mortality-scenario = "high" [ [[0.8265 0.8709 0.907 0.9107 0.8967] [0.8206 0.8706 0.9061 0.9084 0.895] [0.8219 0.8776 0.9071 0.9093 0.8954] [0.8234 0.8788 0.9082 0.9102 0.8961] [0.8251 0.8794 0.9096 0.9113 0.8968] [0.8237 0.8765 0.9078 0.9089 0.8939] [0.8223 0.8736 0.9047 0.9053 0.8899] [0.8225 0.8725 0.9053 0.9052 0.8894] [0.8238 0.8732 0.9056 0.9056 0.8896] [0.8251 0.8737 0.907 0.9068 0.8893] [0.826 0.8741 0.9075 0.9066 0.8909] [0.8265 0.8741 0.9075 0.9064 0.8896] [0.8267 0.8741 0.9077 0.9065 0.8898] [0.8274 0.8749 0.9084 0.9072 0.8903] [0.8282 0.8755 0.9092 0.9079 0.891] [0.8259 0.8727 0.9059 0.9042 0.887] [0.8231 0.8691 0.9022 0.9 0.8826] [0.8232 0.8694 0.9023 0.9001 0.8827] [0.8232 0.8696 0.9025 0.9003 0.8828] [0.8233 0.8698 0.9026 0.9003 0.8829] [0.8233 0.8698 0.9026 0.9004 0.8829] [0.8233 0.8705 0.9026 0.9005 0.883] [0.8234 0.8708 0.9028 0.9006 0.8831] [0.8235 0.8707 0.9029 0.9006 0.8832] [0.8236 0.871 0.9029 0.9007 0.8832] [0.8236 0.8717 0.9031 0.9008 0.8834]] ] mortality-scenario = "low" [ [[0.8276 0.8721 0.9084 0.9123 0.8985] [0.8217 0.8718 0.9075 0.91 0.8967] [0.823 0.8788 0.9085 0.9109 0.8971] [0.8245 0.8799 0.9096 0.9118 0.8978] [0.8262 0.8806 0.911 0.9128 0.8984] [0.8248 0.8776 0.9092 0.9104 0.8956] [0.8234 0.8747 0.906 0.9068 0.8916] [0.8236 0.8736 0.9067 0.9067 0.8911] [0.8249 0.8743 0.907 0.9071 0.8913] [0.8261 0.8748 0.9084 0.9083 0.8909] [0.8271 0.8752 0.9089 0.9081 0.8926] [0.8275 0.8751 0.9088 0.9079 0.8912] [0.8278 0.8752 0.909 0.908 0.8914] [0.8285 0.8759 0.9098 0.9087 0.892] [0.8293 0.8766 0.9106 0.9094 0.8927] [0.8269 0.8737 0.9072 0.9056 0.8886] [0.8242 0.8702 0.9036 0.9015 0.8842] [0.8243 0.8705 0.9037 0.9016 0.8843] [0.8243 0.8707 0.9039 0.9018 0.8844] [0.8244 0.8709 0.9039 0.9018 0.8846] [0.8243 0.8709 0.904 0.9019 0.8846] [0.8244 0.8716 0.904 0.902 0.8847] [0.8245 0.8719 0.9042 0.9021 0.8848] [0.8246 0.8718 0.9043 0.9022 0.8849] [0.8246 0.8721 0.9043 0.9023 0.8849] [0.8247 0.8728 0.9045 0.9023 0.8851]] ] [ [[0.8271 0.8715 0.9077 0.9115 0.8977] [0.8212 0.8712 0.9068 0.9093 0.8959] [0.8224 0.8782 0.9078 0.9101 0.8963] [0.824 0.8794 0.909 0.911 0.897] [0.8257 0.88 0.9104 0.9121 0.8976] [0.8243 0.8771 0.9085 0.9097 0.8948] [0.8229 0.8741 0.9054 0.9061 0.8908] [0.823 0.873 0.906 0.906 0.8903] [0.8244 0.8737 0.9063 0.9064 0.8905] [0.8256 0.8743 0.9078 0.9076 0.8901] [0.8266 0.8747 0.9082 0.9074 0.8918] [0.827 0.8746 0.9082 0.9072 0.8905] [0.8273 0.8746 0.9084 0.9073 0.8906] [0.828 0.8754 0.9091 0.908 0.8912] [0.8288 0.8761 0.9099 0.9087 0.8919] [0.8264 0.8732 0.9066 0.9049 0.8879] [0.8237 0.8697 0.903 0.9008 0.8835] [0.8238 0.87 0.9031 0.9009 0.8835] [0.8238 0.8702 0.9032 0.9011 0.8836] [0.8239 0.8704 0.9033 0.9011 0.8838] [0.8238 0.8704 0.9034 0.9012 0.8838] [0.8239 0.8711 0.9034 0.9013 0.8839] [0.824 0.8713 0.9035 0.9014 0.884] [0.8241 0.8713 0.9036 0.9014 0.8841] [0.8241 0.8716 0.9037 0.9015 0.8841] [0.8242 0.8723 0.9038 0.9016 0.8843]] ])
  set buffer-periods 6
  ;; FY2024 closing market-value reserve / FY2025 benefit-based expenditure (100m JPY): 2,477,618 / 464,484 = 5.33 years
  set reserve-years (2477618 / 464484)
  set basic-pension-overhead-rate 0.0
  set category3-exit-hazard 0.50
  set wealth-consumption-cap 0
  set initial-inventory-ratio ini-inventory-level
  set reorg-prob        reorganization-prob
  set consumer-choice   consumer-choices
  ;; forecast: firms seen per job seeker per quarter; historical windows keep job-applications (2). More search channels after 2018 (job sites, apps)
  set job-application   job-applications-forecast
  set mpc-income-baseline mpc-income
  ;; forecast household wealth and spending out of wealth (forecast-demand = "SNA 2024"): household financial assets / disposable income
  ;; = 2,246.9 / 338.9 trillion yen = 6.6 years (BOJ flow of funds, end-2024; CAO SNA 2025 Q3 annualised); household saving about zero
  ;; (CAO: -2.1 trillion yen annualised, 2025 Q3). mpc-wealth set so that 0.9 x income + mpc-wealth x wealth = income at the opening.
  set mpc-wealth-baseline ifelse-value forecast-demand = "SNA 2024" [ mpc-wealth-forecast ] [ mpc-wealth ]
  ;; old-age benefit from 65 in the forecast: the special benefit at 60-64 has ended (men born from April 1961, women from April 1966);
  ;; early claiming (with 0.4% a month reduction) is not modelled
  if forecast-demand = "SNA 2024" [ set early-pension-age 200 ]
  set credit-threshold credit-thre
  set default-tolerance default-tole
  set price-adjustment price-adjustments
  ;; levels at the start of 2025 relative to the start of 1994 (same convention as 2009):
  ;; wage = scheduled earnings 2024 / 1993 = 330.2 / 281.1; productivity = JPC 2024 index (1994 = 1) 1.198016 x 1994 growth 1.0082;
  ;; price = 1.15 x CPI 2024 / CPI 1993Q4 (2015 = 100) = 1.15 x 110.5 / 97.397
  set ini-wage          1.175
  set ini-productivity  1.208
  set ini-price         1.305
  set ini-production    12.2    ;; 2009 value 16 scaled by workers per firm (11.3 / 15.2) and productivity (1.208 / 1.182)
  set ini-savings       ini-wage * (ifelse-value forecast-demand = "SNA 2024" [ forecast-ini-savings-sna ] [ forecast-ini-savings ])
  set insured-index []
  ;; opening job-openings-to-applicants ratio, 2024 Q4 (MHLW, seasonally adjusted); later quarters are generated in go
  set theta-path [1.26]
  set real-rgdp-growth []  set real-unemp []  set real-pension-growth []  set real-inflation []
  set consumption-tax-index n-values 104 [1]
  ;; productivity: baseline trend x AI multiplier (Mori 2025 adoption timing; OECD 2025 Japan gain)
  let M forecast-ai-multiplier
  let gB forecast-baseline-growth
  ;; 2025 (ticks 0-3): observed calendar-2025 labour productivity per person, +0.497% a year
  ;; (CAO real GDP 2025 / 2024 = 591431.4 / 584458.1; LFS employed 6828 / 6781 ten-thousand persons; JPC FY2025 per person +0.4%).
  ;; Any AI gain realised in 2025 is already inside this figure, so the AI multiplier is rebased to the end of 2025 (tick 4).
  ;; From 2026: baseline re-fitted on 1994-2025 x rebased multiplier M'(q) = M(q) - (M(4) - 1).
  let g2025 (1.004973539 ^ 0.25) - 1
  let M4 item 4 M
  set M map [ mq -> mq - (M4 - 1) ] M
  set productivity-growth-rates n-values 104 [ t -> ifelse-value t < 4 [ g2025 ] [ (1 + gB) * (item (t + 1) M) / (item t M) - 1 ] ]
  set productivity-growth-rates map [ g -> g * productivity-growth-scale ] productivity-growth-rates
  set wage-increase-rates []
  set policy-rates  [0.75 0.75 0.75 0.8333333333 1 1.083333333 1.333333333 1.5 1.5 1.6 1.6 1.6 1.6 1.6 1.6 1.6 1.6 1.6 1.6 1.6 1.6 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7 1.7]
  set deposit-rates [0.1566666667 0.254 0.256 0.2573333333 0.32 0.3783333333 0.433 0.471 0.471 0.571 0.571 0.571 0.571 0.571 0.571 0.571 0.571 0.571 0.571 0.571 0.571 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671 0.671]
  set policy-rates map [ r -> max list 0 (r + policy-rate-shift) ] policy-rates
  set deposit-rates map [ r -> max list 0 (r + deposit-rate-shift) ] deposit-rates
  set paygo-rates n-values 104 [0.183]
  set pension-annual-returns n-values 26 [pension-return-forecast]
  ;; FY2025 observed return on 厚生年金 reserves 15.85% (令和7年度年金積立金の運用状況, 表2-1)
  if obs-2025? [ set pension-annual-returns replace-item 0 pension-annual-returns 0.1585 ]
  ;; 2026: GPIF FY2026 Q1 +8.20%, Q2 -1.65% (first half +6.41%); second half at the long-run assumption: 1.0641 x 1.0424^0.5 - 1
  if obs-2026? [ set pension-annual-returns replace-item 1 pension-annual-returns (1.0641 * (1 + pension-return-forecast) ^ 0.5 - 1) ]
  ;; return-mode "wage + spread": second half of FY2026 at 2026 wage growth (3.42%) + spread
  if obs-2026? and return-mode = "wage + spread" [ set pension-annual-returns replace-item 1 pension-annual-returns (1.0641 * (1 + 0.0342 + return-spread) ^ 0.5 - 1) ]
  if obs-2026? and return-mode = "price + real" [ set pension-annual-returns replace-item 1 pension-annual-returns (1.0641 * ((1 + 0.017) * (1 + return-spread)) ^ 0.5 - 1) ]
  set birth-rates-list n-values 26 [0]
  ;; Insured entry at real ages 15-24 and coverage change at 25-64 from the 2024 actuarial valuation's projected
  ;; Category I EPI insured persons by single age (旧厚年２号), net of mortality; per tick at n* = 1.
  ;; Labour-participation scenario 漸進 (paired with the past-30-year economic case); population variant by mortality-scenario.
  set entrant-schedule (ifelse-value mortality-scenario = "high" [ [[2.7771] [2.7771] [2.7771] [2.7771] [2.7139] [2.7139] [2.7139] [2.7139] [2.7045] [2.7045] [2.7045] [2.7045] [2.6553] [2.6553] [2.6553] [2.6553] [2.6855] [2.6855] [2.6855] [2.6855] [2.6629] [2.6629] [2.6629] [2.6629] [2.6133] [2.6133] [2.6133] [2.6133] [2.5691] [2.5691] [2.5691] [2.5691] [2.5387] [2.5387] [2.5387] [2.5387] [2.5076] [2.5076] [2.5076] [2.5076] [2.482] [2.482] [2.482] [2.482] [2.4612] [2.4612] [2.4612] [2.4612] [2.4098] [2.4098] [2.4098] [2.4098] [2.362] [2.362] [2.362] [2.362] [2.2884] [2.2884] [2.2884] [2.2884] [2.215] [2.215] [2.215] [2.215] [2.1306] [2.1306] [2.1306] [2.1306] [2.0667] [2.0667] [2.0667] [2.0667] [2.0181] [2.0181] [2.0181] [2.0181] [1.9806] [1.9806] [1.9806] [1.9806] [1.9367] [1.9367] [1.9367] [1.9367] [1.9198] [1.9198] [1.9198] [1.9198] [1.9242] [1.9242] [1.9242] [1.9242] [1.923] [1.923] [1.923] [1.923] [1.9224] [1.9224] [1.9224] [1.9224] [1.9257] [1.9257] [1.9257] [1.9257]] ] mortality-scenario = "low" [ [[2.7673] [2.7673] [2.7673] [2.7673] [2.7046] [2.7046] [2.7046] [2.7046] [2.6956] [2.6956] [2.6956] [2.6956] [2.6466] [2.6466] [2.6466] [2.6466] [2.6771] [2.6771] [2.6771] [2.6771] [2.6547] [2.6547] [2.6547] [2.6547] [2.6053] [2.6053] [2.6053] [2.6053] [2.5613] [2.5613] [2.5613] [2.5613] [2.5311] [2.5311] [2.5311] [2.5311] [2.5003] [2.5003] [2.5003] [2.5003] [2.4748] [2.4748] [2.4748] [2.4748] [2.4543] [2.4543] [2.4543] [2.4543] [2.4031] [2.4031] [2.4031] [2.4031] [2.3556] [2.3556] [2.3556] [2.3556] [2.2824] [2.2824] [2.2824] [2.2824] [2.2093] [2.2093] [2.2093] [2.2093] [2.1254] [2.1254] [2.1254] [2.1254] [2.0619] [2.0619] [2.0619] [2.0619] [2.0138] [2.0138] [2.0138] [2.0138] [1.9767] [1.9767] [1.9767] [1.9767] [1.933] [1.933] [1.933] [1.933] [1.9162] [1.9162] [1.9162] [1.9162] [1.9207] [1.9207] [1.9207] [1.9207] [1.9196] [1.9196] [1.9196] [1.9196] [1.919] [1.919] [1.919] [1.919] [1.9221] [1.9221] [1.9221] [1.9221]] ] [ [[2.7721] [2.7721] [2.7721] [2.7721] [2.7092] [2.7092] [2.7092] [2.7092] [2.7] [2.7] [2.7] [2.7] [2.6509] [2.6509] [2.6509] [2.6509] [2.6813] [2.6813] [2.6813] [2.6813] [2.6588] [2.6588] [2.6588] [2.6588] [2.6093] [2.6093] [2.6093] [2.6093] [2.5652] [2.5652] [2.5652] [2.5652] [2.535] [2.535] [2.535] [2.535] [2.504] [2.504] [2.504] [2.504] [2.4785] [2.4785] [2.4785] [2.4785] [2.4579] [2.4579] [2.4579] [2.4579] [2.4065] [2.4065] [2.4065] [2.4065] [2.3589] [2.3589] [2.3589] [2.3589] [2.2855] [2.2855] [2.2855] [2.2855] [2.2123] [2.2123] [2.2123] [2.2123] [2.1281] [2.1281] [2.1281] [2.1281] [2.0644] [2.0644] [2.0644] [2.0644] [2.0161] [2.0161] [2.0161] [2.0161] [1.9788] [1.9788] [1.9788] [1.9788] [1.935] [1.935] [1.935] [1.935] [1.9181] [1.9181] [1.9181] [1.9181] [1.9226] [1.9226] [1.9226] [1.9226] [1.9214] [1.9214] [1.9214] [1.9214] [1.9208] [1.9208] [1.9208] [1.9208] [1.924] [1.924] [1.924] [1.924]] ])
  set exit-schedule n-values 104 [[0]]
  ;; entry ages from new-graduate hires by education, 2024 (雇用動向調査 年次別推移 第6表): 15, 18, 20, 22
  set entry-age-points [[0 0.069] [12 0.327] [20 0.153] [28 0.450]]
  ;; annual cohort-change rates (quarterly) for bins 25-29 ... 90-94; 65+ bins carry forward the 2009 window's values
  set cohort-rates-path (ifelse-value mortality-scenario = "high" [ [[0.00373 -0.00041 -0.00031 0.00098 0.00052 0.00021 -0.00171 -0.00521 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00295 -0.00069 -0.00071 0.00062 0.00021 -0.0002 -0.00206 -0.00533 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00296 -0.00077 -0.00093 0.00051 0.00011 -0.00025 -0.00218 -0.00556 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00309 -0.00076 -0.00105 0.0005 0.00012 -0.00022 -0.00193 -0.00522 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00332 -0.00065 -0.00112 0.00053 0.00018 -0.00014 -0.00164 -0.00485 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00334 -0.00091 -0.00145 0.00034 3e-05 -0.00034 -0.0019 -0.00517 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00305 -0.00148 -0.00207 -0.00013 -0.0004 -0.00079 -0.00249 -0.00611 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00306 -0.00168 -0.00231 -0.00031 -0.00057 -0.00095 -0.00265 -0.00589 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00323 -0.00168 -0.00238 -0.00032 -0.00055 -0.00093 -0.00258 -0.00566 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00347 -0.00163 -0.0024 -0.0003 -0.0005 -0.0009 -0.00244 -0.00554 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00399 -0.00142 -0.00216 -0.0 -0.00017 -0.00059 -0.00207 -0.0054 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0043 -0.0014 -0.0021 0.00013 -3e-05 -0.00046 -0.00191 -0.00544 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00424 -0.00152 -0.0023 -3e-05 -0.00017 -0.0006 -0.00198 -0.00548 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00432 -0.00149 -0.00233 -3e-05 -0.00016 -0.00058 -0.00187 -0.00533 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00442 -0.00146 -0.00237 -2e-05 -0.00012 -0.00056 -0.00174 -0.00515 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00433 -0.00177 -0.00268 -0.00024 -0.00036 -0.00082 -0.00201 -0.00561 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00421 -0.0021 -0.00299 -0.00048 -0.00063 -0.00108 -0.00234 -0.00607 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00416 -0.00211 -0.00301 -0.00048 -0.00061 -0.00106 -0.00236 -0.00603 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00414 -0.00213 -0.00304 -0.00048 -0.00061 -0.00107 -0.00238 -0.00599 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00409 -0.00215 -0.00306 -0.0005 -0.00061 -0.00107 -0.00235 -0.00589 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00407 -0.00216 -0.00307 -0.00051 -0.00061 -0.00109 -0.00233 -0.00586 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0041 -0.00216 -0.00305 -0.0005 -0.00062 -0.00112 -0.00231 -0.00582 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00409 -0.00218 -0.00305 -0.00051 -0.00062 -0.0011 -0.00227 -0.00572 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00407 -0.00221 -0.00306 -0.00053 -0.00064 -0.00109 -0.00226 -0.00552 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0041 -0.00223 -0.00306 -0.00054 -0.00064 -0.00108 -0.00221 -0.00543 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00415 -0.00224 -0.00305 -0.00053 -0.00064 -0.00107 -0.00215 -0.00541 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]] ] mortality-scenario = "low" [ [[0.0037 -0.00042 -0.0003 0.00101 0.00059 0.00032 -0.00154 -0.005 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00292 -0.0007 -0.0007 0.00065 0.00027 -9e-05 -0.00189 -0.00513 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00294 -0.00078 -0.00092 0.00055 0.00017 -0.00015 -0.00201 -0.00536 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00308 -0.00076 -0.00104 0.00053 0.00018 -0.00011 -0.00177 -0.00502 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00333 -0.00066 -0.00111 0.00056 0.00024 -4e-05 -0.00148 -0.00466 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00335 -0.00091 -0.00144 0.00038 0.0001 -0.00023 -0.00174 -0.00498 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00306 -0.00148 -0.00206 -9e-05 -0.00033 -0.00068 -0.00232 -0.00591 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00308 -0.00168 -0.0023 -0.00028 -0.00051 -0.00085 -0.00249 -0.0057 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00324 -0.00167 -0.00236 -0.00029 -0.00049 -0.00082 -0.00242 -0.00547 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00348 -0.00162 -0.00239 -0.00027 -0.00044 -0.00079 -0.00228 -0.00535 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00401 -0.0014 -0.00215 3e-05 -0.00011 -0.00048 -0.00191 -0.00521 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00432 -0.00139 -0.00208 0.00016 3e-05 -0.00035 -0.00174 -0.00525 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00426 -0.0015 -0.00227 1e-05 -0.0001 -0.00049 -0.00182 -0.00529 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00434 -0.00147 -0.00231 1e-05 -9e-05 -0.00048 -0.00171 -0.00514 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00445 -0.00144 -0.00234 2e-05 -6e-05 -0.00045 -0.00158 -0.00496 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00436 -0.00175 -0.00265 -0.0002 -0.0003 -0.00071 -0.00185 -0.00542 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00423 -0.00208 -0.00297 -0.00044 -0.00057 -0.00097 -0.00217 -0.00588 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00419 -0.00209 -0.00299 -0.00044 -0.00055 -0.00096 -0.0022 -0.00583 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00416 -0.00211 -0.00302 -0.00044 -0.00054 -0.00096 -0.00221 -0.00579 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00411 -0.00213 -0.00304 -0.00045 -0.00055 -0.00097 -0.00218 -0.0057 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0041 -0.00214 -0.00304 -0.00046 -0.00055 -0.00098 -0.00216 -0.00566 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00412 -0.00214 -0.00303 -0.00045 -0.00055 -0.00101 -0.00214 -0.00562 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00411 -0.00216 -0.00303 -0.00046 -0.00055 -0.00099 -0.0021 -0.00552 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00409 -0.00219 -0.00303 -0.00048 -0.00056 -0.00097 -0.00209 -0.00532 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00412 -0.00221 -0.00303 -0.00049 -0.00057 -0.00097 -0.00203 -0.00522 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00416 -0.00222 -0.00303 -0.00048 -0.00057 -0.00096 -0.00198 -0.00521 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]] ] [ [[0.00371 -0.00041 -0.0003 0.00099 0.00056 0.00027 -0.00162 -0.0051 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00293 -0.0007 -0.0007 0.00064 0.00024 -0.00014 -0.00197 -0.00523 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00295 -0.00078 -0.00092 0.00053 0.00014 -0.0002 -0.00209 -0.00546 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00308 -0.00076 -0.00105 0.00052 0.00015 -0.00016 -0.00185 -0.00512 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00333 -0.00065 -0.00111 0.00055 0.00021 -9e-05 -0.00156 -0.00475 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00335 -0.00091 -0.00145 0.00036 7e-05 -0.00028 -0.00181 -0.00507 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00305 -0.00148 -0.00206 -0.00011 -0.00036 -0.00073 -0.0024 -0.00601 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00307 -0.00168 -0.0023 -0.0003 -0.00054 -0.0009 -0.00257 -0.00579 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00324 -0.00167 -0.00237 -0.0003 -0.00052 -0.00087 -0.0025 -0.00556 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00348 -0.00162 -0.0024 -0.00028 -0.00047 -0.00084 -0.00236 -0.00544 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.004 -0.00141 -0.00215 2e-05 -0.00014 -0.00053 -0.00199 -0.0053 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00431 -0.00139 -0.00209 0.00015 0.0 -0.0004 -0.00182 -0.00534 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00425 -0.00151 -0.00228 -1e-05 -0.00013 -0.00054 -0.0019 -0.00538 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00433 -0.00148 -0.00232 -1e-05 -0.00012 -0.00053 -0.00178 -0.00523 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00444 -0.00145 -0.00236 1e-05 -9e-05 -0.0005 -0.00166 -0.00505 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00435 -0.00176 -0.00266 -0.00022 -0.00033 -0.00076 -0.00192 -0.00551 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00422 -0.00209 -0.00298 -0.00046 -0.0006 -0.00102 -0.00225 -0.00597 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00418 -0.0021 -0.003 -0.00046 -0.00058 -0.00101 -0.00228 -0.00592 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00415 -0.00212 -0.00303 -0.00046 -0.00058 -0.00101 -0.00229 -0.00588 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0041 -0.00214 -0.00305 -0.00048 -0.00058 -0.00102 -0.00226 -0.00579 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00408 -0.00215 -0.00305 -0.00048 -0.00058 -0.00103 -0.00224 -0.00576 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00411 -0.00215 -0.00304 -0.00047 -0.00059 -0.00106 -0.00222 -0.00571 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0041 -0.00217 -0.00304 -0.00048 -0.00059 -0.00104 -0.00218 -0.00562 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00408 -0.0022 -0.00304 -0.0005 -0.0006 -0.00103 -0.00217 -0.00542 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00411 -0.00222 -0.00304 -0.00051 -0.0006 -0.00102 -0.00212 -0.00532 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00415 -0.00223 -0.00304 -0.00051 -0.0006 -0.00101 -0.00206 -0.00531 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]] ])
  set cohort-rates item 0 cohort-rates-path
  ;; macro-economic slide rate (%), revisions FY2026-FY2050: FY2026 actual 報酬比例 ▲0.1%; FY2027 on: 2024 valuation path ② (人口中位, 労働参加漸進)
  set slide-path [-0.1 -0.1144 -0.1674 -0.228 -0.2569 -0.8026 -0.8642 -0.9296 -0.9886 -1.0716 -1.1698 -1.2537 -1.2988 -1.3104 -1.3358 -1.3997 -1.4795 -1.5397 -1.5802 -1.6285 -1.6749 -1.6905 -1.6586 -1.5888 -1.5116 -1.4481]
  ;; v4.5 female-participation scenario (medium population, IPSS 16.4万 migration): men keep the 労働参加漸進 projection; women take
  ;; the 労働参加進展 (file 01) or 労働参加現状 (file 03) projection of the 2024 valuation's insured persons by sex (旧厚年２号, 性 = 1, 2).
  ;; Entrants and coverage-change rates are re-derived from the combined counts as for the base case; the macro-slide path is kept
  ;; at the base path (the valuation publishes no slide path for a women-only change). Not to be combined with migration-scenario.
  if female-participation != "gradual (base)" and migration-scenario != "16.4 (IPSS)" [ error "female-participation and migration-scenario are single-factor scenarios: change only one" ]
  if female-participation = "advanced" [
    set entrant-schedule [[2.8032] [2.8032] [2.8032] [2.8032] [2.752] [2.752] [2.752] [2.752] [2.7504] [2.7504] [2.7504] [2.7504] [2.7086] [2.7086] [2.7086] [2.7086] [2.7474] [2.7474] [2.7474] [2.7474] [2.728] [2.728] [2.728] [2.728] [2.6801] [2.6801] [2.6801] [2.6801] [2.6422] [2.6422] [2.6422] [2.6422] [2.6178] [2.6178] [2.6178] [2.6178] [2.5927] [2.5927] [2.5927] [2.5927] [2.5677] [2.5677] [2.5677] [2.5677] [2.5468] [2.5468] [2.5468] [2.5468] [2.4969] [2.4969] [2.4969] [2.4969] [2.4514] [2.4514] [2.4514] [2.4514] [2.3785] [2.3785] [2.3785] [2.3785] [2.2976] [2.2976] [2.2976] [2.2976] [2.2037] [2.2037] [2.2037] [2.2037] [2.1384] [2.1384] [2.1384] [2.1384] [2.0889] [2.0889] [2.0889] [2.0889] [2.0509] [2.0509] [2.0509] [2.0509] [2.0063] [2.0063] [2.0063] [2.0063] [1.9897] [1.9897] [1.9897] [1.9897] [1.9945] [1.9945] [1.9945] [1.9945] [1.9932] [1.9932] [1.9932] [1.9932] [1.9926] [1.9926] [1.9926] [1.9926] [1.9958] [1.9958] [1.9958] [1.9958]]
    set cohort-rates-path [[0.00411 -0.00012 0.0001 0.00138 0.00092 0.00061 -0.00136 -0.00492 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00328 -0.00052 -0.00023 0.00113 0.00073 0.0003 -0.00168 -0.00496 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00324 -0.00055 -0.00039 0.00106 0.00066 0.00027 -0.00179 -0.00512 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00332 -0.00048 -0.00044 0.00109 0.00071 0.00034 -0.00153 -0.00471 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00351 -0.00031 -0.00042 0.00117 0.00081 0.00045 -0.00122 -0.00428 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00353 -0.00038 -0.00068 0.00098 0.00066 0.00027 -0.00145 -0.00455 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00323 -0.00075 -0.00124 0.00049 0.0002 -0.00019 -0.00202 -0.00541 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00326 -0.00089 -0.00147 0.00032 4e-05 -0.00032 -0.0022 -0.00518 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00341 -0.00085 -0.00154 0.00032 5e-05 -0.00029 -0.00215 -0.00493 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00364 -0.00077 -0.00156 0.00034 0.00011 -0.00024 -0.00203 -0.00478 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0041 -0.00056 -0.00139 0.0006 0.00043 9e-05 -0.00163 -0.00448 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00434 -0.00056 -0.0014 0.00069 0.00056 0.00024 -0.00143 -0.00436 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00429 -0.00064 -0.00159 0.00055 0.00044 0.00012 -0.00149 -0.00434 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0044 -0.00058 -0.00162 0.00058 0.00047 0.00016 -0.00135 -0.00414 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00452 -0.00051 -0.00166 0.00061 0.00052 0.0002 -0.0012 -0.00391 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00427 -0.00107 -0.00225 0.00012 -4e-05 -0.00038 -0.00182 -0.00466 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00399 -0.00163 -0.00286 -0.00039 -0.00062 -0.00097 -0.00251 -0.00542 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00395 -0.00165 -0.00288 -0.00039 -0.0006 -0.00096 -0.00254 -0.00538 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00393 -0.00166 -0.0029 -0.00038 -0.00061 -0.00097 -0.00256 -0.00535 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00388 -0.00168 -0.00292 -0.0004 -0.00061 -0.00098 -0.00252 -0.00527 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00387 -0.00169 -0.00292 -0.00041 -0.00061 -0.00099 -0.0025 -0.00523 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00389 -0.00169 -0.00291 -0.0004 -0.00061 -0.00101 -0.00247 -0.00518 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00388 -0.00171 -0.00292 -0.00041 -0.00062 -0.00099 -0.00243 -0.00508 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00386 -0.00174 -0.00292 -0.00043 -0.00063 -0.00099 -0.00242 -0.00489 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00389 -0.00176 -0.00292 -0.00044 -0.00064 -0.00098 -0.00236 -0.00481 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00392 -0.00177 -0.00292 -0.00043 -0.00064 -0.00097 -0.00231 -0.0048 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]]
    set cohort-rates item 0 cohort-rates-path
  ]
  if female-participation = "current" [
    set entrant-schedule [[2.6986] [2.6986] [2.6986] [2.6986] [2.6435] [2.6435] [2.6435] [2.6435] [2.6267] [2.6267] [2.6267] [2.6267] [2.5707] [2.5707] [2.5707] [2.5707] [2.5925] [2.5925] [2.5925] [2.5925] [2.5673] [2.5673] [2.5673] [2.5673] [2.5176] [2.5176] [2.5176] [2.5176] [2.469] [2.469] [2.469] [2.469] [2.4335] [2.4335] [2.4335] [2.4335] [2.3976] [2.3976] [2.3976] [2.3976] [2.3726] [2.3726] [2.3726] [2.3726] [2.3529] [2.3529] [2.3529] [2.3529] [2.3016] [2.3016] [2.3016] [2.3016] [2.2532] [2.2532] [2.2532] [2.2532] [2.1803] [2.1803] [2.1803] [2.1803] [2.115] [2.115] [2.115] [2.115] [2.0411] [2.0411] [2.0411] [2.0411] [1.9791] [1.9791] [1.9791] [1.9791] [1.9321] [1.9321] [1.9321] [1.9321] [1.8955] [1.8955] [1.8955] [1.8955] [1.8524] [1.8524] [1.8524] [1.8524] [1.8354] [1.8354] [1.8354] [1.8354] [1.8396] [1.8396] [1.8396] [1.8396] [1.8385] [1.8385] [1.8385] [1.8385] [1.8379] [1.8379] [1.8379] [1.8379] [1.8411] [1.8411] [1.8411] [1.8411]]
    set cohort-rates-path [[0.00266 -0.002 -0.00132 0.00016 -0.00049 -0.00093 -0.00332 -0.00674 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00165 -0.00274 -0.00188 -0.00046 -0.00099 -0.00156 -0.00396 -0.00718 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00144 -0.00287 -0.002 -0.00058 -0.00115 -0.00169 -0.00424 -0.00751 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00132 -0.0029 -0.00203 -0.00061 -0.00119 -0.00173 -0.00414 -0.00726 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00131 -0.00285 -0.002 -0.0006 -0.00119 -0.00174 -0.004 -0.00699 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00129 -0.00279 -0.00199 -0.00059 -0.00113 -0.00171 -0.00403 -0.00708 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00097 -0.00297 -0.00221 -0.00082 -0.00131 -0.0019 -0.00436 -0.00775 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00088 -0.00315 -0.00237 -0.00099 -0.00149 -0.00208 -0.00461 -0.00756 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00091 -0.00315 -0.00238 -0.00099 -0.00149 -0.0021 -0.00465 -0.0074 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00102 -0.00311 -0.00234 -0.00096 -0.00145 -0.00209 -0.0046 -0.00735 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00162 -0.00264 -0.00195 -0.00058 -0.00107 -0.00174 -0.00419 -0.00707 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00203 -0.00236 -0.00171 -0.00037 -0.00086 -0.00154 -0.00396 -0.00696 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0019 -0.00249 -0.00187 -0.00049 -0.00099 -0.00168 -0.00406 -0.00699 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00191 -0.00251 -0.00188 -0.00048 -0.00098 -0.00168 -0.00399 -0.00685 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00194 -0.00252 -0.00189 -0.00045 -0.00094 -0.00167 -0.0039 -0.00669 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00207 -0.00245 -0.00181 -0.00035 -0.00088 -0.00159 -0.00377 -0.00677 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00218 -0.00237 -0.00173 -0.00027 -0.00084 -0.00152 -0.00369 -0.00683 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00213 -0.00237 -0.00174 -0.00027 -0.00081 -0.00149 -0.00371 -0.00678 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00209 -0.00239 -0.00177 -0.00027 -0.00081 -0.00148 -0.00373 -0.00674 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00203 -0.00241 -0.00179 -0.00029 -0.0008 -0.00148 -0.0037 -0.00665 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.002 -0.00242 -0.0018 -0.00029 -0.00081 -0.00151 -0.00369 -0.00662 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00203 -0.00242 -0.00178 -0.00027 -0.00082 -0.00156 -0.00368 -0.00656 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00202 -0.00243 -0.00178 -0.00028 -0.00083 -0.00152 -0.00362 -0.00645 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00199 -0.00245 -0.00178 -0.0003 -0.00084 -0.00151 -0.0036 -0.00623 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00202 -0.00245 -0.00178 -0.00031 -0.00085 -0.0015 -0.00353 -0.00613 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00207 -0.00245 -0.00178 -0.0003 -0.00085 -0.0015 -0.00349 -0.00612 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]]
    set cohort-rates item 0 cohort-rates-path
  ]
  ;; v4.5 migration scenario (medium fertility and mortality, 労働参加漸進): the 2024 valuation's insured-person projections under
  ;; alternative net foreign inflows (被保険者数推計 17: 入国超過数25万人; 20: 6.9万人; base file 02: IPSS 2023 assumption 16.4万人 a year).
  ;; Entrants, coverage-change rates and the macro-slide path all switch together; derived exactly as for the base case.
  ;; Actual net foreign inflow (Statistics Bureau 人口推計): 24.0万 (Oct 2022-Sep 2023), 34.2万 (Oct 2023-Sep 2024).
  if migration-scenario = "25" [
    set entrant-schedule [[2.8688] [2.8688] [2.8688] [2.8688] [2.8017] [2.8017] [2.8017] [2.8017] [2.7887] [2.7887] [2.7887] [2.7887] [2.7369] [2.7369] [2.7369] [2.7369] [2.7671] [2.7671] [2.7671] [2.7671] [2.7451] [2.7451] [2.7451] [2.7451] [2.6964] [2.6964] [2.6964] [2.6964] [2.6531] [2.6531] [2.6531] [2.6531] [2.6238] [2.6238] [2.6238] [2.6238] [2.5938] [2.5938] [2.5938] [2.5938] [2.5695] [2.5695] [2.5695] [2.5695] [2.5505] [2.5505] [2.5505] [2.5505] [2.5008] [2.5008] [2.5008] [2.5008] [2.4552] [2.4552] [2.4552] [2.4552] [2.3842] [2.3842] [2.3842] [2.3842] [2.3125] [2.3125] [2.3125] [2.3125] [2.2291] [2.2291] [2.2291] [2.2291] [2.1667] [2.1667] [2.1667] [2.1667] [2.1196] [2.1196] [2.1196] [2.1196] [2.0846] [2.0846] [2.0846] [2.0846] [2.0437] [2.0437] [2.0437] [2.0437] [2.0305] [2.0305] [2.0305] [2.0305] [2.0403] [2.0403] [2.0403] [2.0403] [2.045] [2.045] [2.045] [2.045] [2.0505] [2.0505] [2.0505] [2.0505] [2.0601] [2.0601] [2.0601] [2.0601]]
    set cohort-rates-path [[0.00484 -2e-05 -0.00022 0.00098 0.00053 0.00023 -0.00168 -0.00517 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00404 -0.0003 -0.00062 0.00063 0.00022 -0.00018 -0.00203 -0.0053 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00405 -0.00037 -0.00083 0.00053 0.00012 -0.00023 -0.00214 -0.00552 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00416 -0.00036 -0.00096 0.00052 0.00013 -0.00019 -0.00189 -0.00518 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00439 -0.00025 -0.00102 0.00055 0.0002 -0.00012 -0.00161 -0.00481 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00441 -0.00052 -0.00136 0.00036 5e-05 -0.00031 -0.00187 -0.00513 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00412 -0.00109 -0.00197 -0.00011 -0.00038 -0.00077 -0.00246 -0.00607 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00415 -0.00129 -0.00221 -0.0003 -0.00056 -0.00093 -0.00262 -0.00585 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00433 -0.00129 -0.00228 -0.0003 -0.00054 -0.0009 -0.00255 -0.00562 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00457 -0.00125 -0.0023 -0.00029 -0.00048 -0.00087 -0.00241 -0.0055 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00508 -0.00104 -0.00207 1e-05 -0.00016 -0.00057 -0.00205 -0.00536 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00538 -0.00103 -0.00201 0.00014 -2e-05 -0.00044 -0.00188 -0.00539 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00532 -0.00114 -0.0022 -2e-05 -0.00015 -0.00057 -0.00195 -0.00543 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00541 -0.00111 -0.00223 -2e-05 -0.00014 -0.00056 -0.00184 -0.00528 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00551 -0.00108 -0.00227 -1e-05 -0.00011 -0.00053 -0.00171 -0.0051 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00542 -0.00139 -0.00257 -0.00024 -0.00034 -0.00079 -0.00198 -0.00556 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00529 -0.00171 -0.00288 -0.00048 -0.00061 -0.00105 -0.0023 -0.00601 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00525 -0.00173 -0.0029 -0.00048 -0.00059 -0.00104 -0.00233 -0.00597 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00522 -0.00174 -0.00293 -0.00048 -0.00058 -0.00104 -0.00234 -0.00593 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00517 -0.00176 -0.00295 -0.00049 -0.00058 -0.00105 -0.00231 -0.00584 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00516 -0.00177 -0.00295 -0.00049 -0.00058 -0.00106 -0.00229 -0.0058 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00518 -0.00177 -0.00294 -0.00047 -0.00059 -0.00109 -0.00227 -0.00576 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00518 -0.00179 -0.00294 -0.00048 -0.00059 -0.00107 -0.00223 -0.00566 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00516 -0.00182 -0.00294 -0.0005 -0.00061 -0.00106 -0.00221 -0.00546 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0052 -0.00185 -0.00295 -0.00052 -0.00062 -0.00105 -0.00216 -0.00536 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00524 -0.00185 -0.00294 -0.00051 -0.00062 -0.00105 -0.0021 -0.00535 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]]
    set cohort-rates item 0 cohort-rates-path
    set slide-path [-0.1 -0.0886 -0.1079 -0.1529 -0.1916 -0.6587 -0.7172 -0.7795 -0.8351 -0.9144 -1.0082 -1.0876 -1.1286 -1.1365 -1.1576 -1.2159 -1.2894 -1.3434 -1.3818 -1.4315 -1.4793 -1.4934 -1.4576 -1.3847 -1.3045 -1.2372]
  ]
  if migration-scenario = "6.9" [
    set entrant-schedule [[2.6706] [2.6706] [2.6706] [2.6706] [2.592] [2.592] [2.592] [2.592] [2.5725] [2.5725] [2.5725] [2.5725] [2.5193] [2.5193] [2.5193] [2.5193] [2.5479] [2.5479] [2.5479] [2.5479] [2.5269] [2.5269] [2.5269] [2.5269] [2.479] [2.479] [2.479] [2.479] [2.4358] [2.4358] [2.4358] [2.4358] [2.406] [2.406] [2.406] [2.406] [2.3755] [2.3755] [2.3755] [2.3755] [2.3485] [2.3485] [2.3485] [2.3485] [2.3261] [2.3261] [2.3261] [2.3261] [2.2744] [2.2744] [2.2744] [2.2744] [2.2258] [2.2258] [2.2258] [2.2258] [2.1517] [2.1517] [2.1517] [2.1517] [2.078] [2.078] [2.078] [2.078] [1.9942] [1.9942] [1.9942] [1.9942] [1.9314] [1.9314] [1.9314] [1.9314] [1.8845] [1.8845] [1.8845] [1.8845] [1.8481] [1.8481] [1.8481] [1.8481] [1.805] [1.805] [1.805] [1.805] [1.7869] [1.7869] [1.7869] [1.7869] [1.7881] [1.7881] [1.7881] [1.7881] [1.783] [1.783] [1.783] [1.783] [1.7782] [1.7782] [1.7782] [1.7782] [1.7765] [1.7765] [1.7765] [1.7765]]
    set cohort-rates-path [[0.00306 -0.00053 -0.00023 0.00108 0.00068 0.00042 -0.00145 -0.00495 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00227 -0.00081 -0.00063 0.00073 0.00038 2e-05 -0.00179 -0.00505 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00229 -0.00089 -0.00085 0.00063 0.00028 -3e-05 -0.0019 -0.00527 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00242 -0.00087 -0.00098 0.00061 0.00029 1e-05 -0.00166 -0.00493 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00266 -0.00077 -0.00106 0.00064 0.00035 9e-05 -0.00137 -0.00456 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00267 -0.00104 -0.00139 0.00047 0.00021 -0.0001 -0.00162 -0.00487 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00236 -0.00164 -0.002 1e-05 -0.00021 -0.00055 -0.0022 -0.00578 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00237 -0.00183 -0.00224 -0.00018 -0.00039 -0.00071 -0.00237 -0.00557 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00253 -0.00183 -0.00231 -0.00019 -0.00037 -0.00068 -0.00229 -0.00534 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00276 -0.00178 -0.00234 -0.00017 -0.00032 -0.00065 -0.00215 -0.00522 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00327 -0.00158 -0.00211 0.00012 0.0 -0.00035 -0.00179 -0.00508 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00357 -0.00158 -0.00206 0.00023 0.00014 -0.00022 -0.00164 -0.00512 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0035 -0.00168 -0.00225 8e-05 -0.0 -0.00036 -0.00171 -0.00516 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00357 -0.00165 -0.00228 9e-05 1e-05 -0.00035 -0.0016 -0.005 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00367 -0.00161 -0.00232 0.0001 4e-05 -0.00032 -0.00147 -0.00482 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00355 -0.00195 -0.00266 -0.00016 -0.00024 -0.00063 -0.00179 -0.00532 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.0034 -0.00229 -0.00301 -0.00044 -0.00056 -0.00094 -0.00217 -0.00583 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00336 -0.00231 -0.00303 -0.00043 -0.00054 -0.00092 -0.00219 -0.00579 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00333 -0.00232 -0.00307 -0.00043 -0.00054 -0.00093 -0.00221 -0.00575 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00328 -0.00234 -0.00309 -0.00044 -0.00054 -0.00093 -0.00218 -0.00566 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00327 -0.00235 -0.00309 -0.00045 -0.00054 -0.00095 -0.00216 -0.00562 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00329 -0.00235 -0.00308 -0.00044 -0.00055 -0.00097 -0.00213 -0.00558 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00328 -0.00237 -0.00308 -0.00046 -0.00055 -0.00095 -0.00209 -0.00548 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00326 -0.00241 -0.00308 -0.00048 -0.00056 -0.00094 -0.00208 -0.00528 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00329 -0.00243 -0.00308 -0.00049 -0.00057 -0.00093 -0.00203 -0.00519 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0] [0.00333 -0.00243 -0.00308 -0.00049 -0.00057 -0.00092 -0.00198 -0.00518 0.00115 -0.00105 -0.0019 -0.00203 0.0 0.0]]
    set cohort-rates item 0 cohort-rates-path
    set slide-path [-0.1 -0.1252 -0.1963 -0.2715 -0.3044 -0.9362 -0.9998 -1.0676 -1.1291 -1.2151 -1.3169 -1.405 -1.4547 -1.4707 -1.5014 -1.5718 -1.659 -1.7275 -1.7762 -1.8319 -1.884 -1.9037 -1.8752 -1.8081 -1.7338 -1.6739]
  ]
  set forecast-mortality-path (ifelse-value mortality-scenario = "high" [ forecast-mortality-high ] mortality-scenario = "low" [ forecast-mortality-low ] [ forecast-mortality-medium ])
  set death-prob forecast-death-prob-at 0
end

to trim-firm-density
  ;; v4.5 forecast: firm population indexed to the covered labour force. Once a year, when firms per covered
  ;; working-age person exceed the opening density, the lowest-equity firms exit; workers return to the
  ;; covered unemployed and unrecovered debt is written off to the bank (the symmetric counterpart of maintain-firm-density).
  if ticks mod 4 != 0 or not is-number? firm-density0 [ stop ]
  let lf count households with [in-lf?]
  let excess count firms with [not liquidating?] - round (firm-density0 * lf)
  if excess > 0 [
    let exiting min-n-of (min list excess count firms with [not liquidating?]) (firms with [not liquidating?]) [equity]
    ask exiting [
      foreach workers [ w -> ask w [ set employed? false set employer nobody set contract-end 0 ] ]
      set workers []
      settle-bank-and-record-baddebt
      set permanent-firm-exits-this-tick permanent-firm-exits-this-tick + 1
      die
    ]
  ]
end

to-report pension-reserve-coverage-current
  let b sum [pension-expenditure] of governments
  if b <= 0 [ report false ]
  report (sum [pension-balance] of governments) / (4 * b)
end

to-report pension-reserve-coverage-annual
  report cov-annual
end

to-report forecast-death-prob-at [t]
  let row item (min list t 103) forecast-mortality-path
  report (map [ [i pr] -> (list (i * 20) (i * 20 + 20) (min list 1 (max list 0 (pr * death-prob-shift)))) ] (range 18) row)
end

to-report forecast-baseline-growth
  ;; quarterly baseline growth; 1994-2025 log-linear (JPC index 1994-2024 + 2025 CAO/LFS): exp(beta/4)-1, beta = 0.00553243; 2004-2025 CAGR
  report (ifelse-value
    baseline-productivity = "2004-2025 CAGR" [ 0.0006306458755 ]
    baseline-productivity = "zero growth"    [ 0 ]
    [ 0.0013840646 ])
end

to-report forecast-ai-multiplier
  ;; M(q) = 1 + c[p(q) - p0], q = 0..104; p from Mori (2025) logit fit; c from OECD (2025) Japan gain compounded to 2034 Q4
  report (ifelse-value
    ai-scenario = "slow"   [ [1 1.000253062 1.000523732 1.000812546 1.001119938 1.001446218 1.001791554 1.002155949 1.002539224 1.002940999 1.003360681 1.003797452 1.004250264 1.004717839 1.005198677 1.005691067 1.006193106 1.006702728 1.007217734 1.007735829 1.00825466 1.008771864 1.009285104 1.009792118 1.010290752 1.010778998 1.011255023 1.011717194 1.012164093 1.012594528 1.013007539 1.013402394 1.013778581 1.014135798 1.014473936 1.014793064 1.015093404 1.015375317 1.015639278 1.015885854 1.016115693 1.016329496 1.016528009 1.016712002 1.016882262 1.017039577 1.017184731 1.017318492 1.01744161 1.017554807 1.017658781 1.017754195 1.01784168 1.017921833 1.017995217 1.01806236 1.018123756 1.018179868 1.018231124 1.018277923 1.018320636 1.018359605 1.018395145 1.018427548 1.018457082 1.018483995 1.018508514 1.018530846 1.018551182 1.018569698 1.018586554 1.018601896 1.018615858 1.018628564 1.018640124 1.018650641 1.018660208 1.01866891 1.018676825 1.018684024 1.01869057 1.018696524 1.018701937 1.018706859 1.018711335 1.018715404 1.018719103 1.018722466 1.018725524 1.018728303 1.01873083 1.018733127 1.018735215 1.018737113 1.018738839 1.018740407 1.018741832 1.018743128 1.018744306 1.018745376 1.018746349 1.018747233 1.018748037 1.018748768 1.018749432] ]
    ai-scenario = "medium" [ [1 1.000819475 1.00169597 1.00263122 1.003626629 1.004683203 1.005801484 1.006981484 1.008222621 1.009523667 1.010882699 1.012297068 1.013763382 1.015277504 1.016834574 1.01842905 1.020054775 1.021705055 1.023372769 1.025050484 1.026730586 1.028405416 1.030067413 1.031709247 1.033323943 1.034905001 1.036446486 1.037943107 1.039390274 1.040784128 1.042121559 1.043400194 1.044618378 1.045775132 1.046870106 1.047903518 1.048876093 1.049788996 1.050643763 1.051442238 1.052186511 1.052878858 1.053521689 1.054117504 1.054668847 1.055178272 1.055648315 1.056081466 1.05648015 1.056846712 1.057183404 1.057492377 1.057775674 1.058035229 1.058272864 1.05849029 1.058689106 1.058870809 1.059036788 1.059188336 1.059326651 1.05945284 1.059567927 1.059672856 1.059768496 1.059855647 1.059935044 1.06000736 1.060073214 1.060133174 1.060187757 1.060237438 1.060282652 1.060323795 1.060361229 1.060395285 1.060426266 1.060454446 1.060480077 1.060503388 1.060524587 1.060543865 1.060561395 1.060577334 1.060591826 1.060605003 1.060616982 1.060627874 1.060637775 1.060646776 1.060654958 1.060662396 1.060669158 1.060675304 1.060680891 1.060685969 1.060690585 1.060694781 1.060698595 1.060702061 1.060705212 1.060708076 1.060710679 1.060713044 1.060715195] ]
    ai-scenario = "fast"   [ [1 1.001336199 1.002765371 1.004290346 1.005913414 1.007636215 1.009459633 1.011383687 1.013407427 1.015528853 1.017744828 1.020051034 1.022441938 1.024910795 1.027449681 1.030049561 1.032700392 1.035391264 1.038110562 1.040846167 1.043585663 1.046316564 1.04902654 1.051703638 1.054336488 1.056914489 1.059427963 1.061868284 1.064227967 1.066500722 1.068681475 1.070766358 1.072752673 1.074638823 1.076424237 1.078109272 1.079695108 1.081183646 1.082577389 1.083879346 1.085092923 1.086221831 1.087270003 1.088241511 1.089140505 1.089971151 1.090737581 1.091443857 1.092093933 1.092691632 1.093240626 1.093744423 1.094206355 1.094629573 1.09501705 1.095371574 1.095695756 1.095992031 1.096262669 1.096509777 1.096735306 1.096941064 1.09712872 1.097299813 1.097455759 1.097597863 1.097727324 1.097845239 1.097952618 1.098050385 1.098139386 1.098220394 1.098294117 1.098361203 1.098422242 1.098477773 1.098528288 1.098574238 1.098616031 1.09865404 1.098688606 1.09872004 1.098748623 1.098774613 1.098798243 1.098819728 1.098839262 1.09885702 1.098873165 1.098887841 1.098901183 1.098913312 1.098924337 1.098934358 1.098943468 1.098951749 1.098959275 1.098966117 1.098972335 1.098977987 1.098983125 1.098987794 1.098992038 1.098995896 1.098999402] ]
    [ n-values 105 [1] ])
end

to-report forecast-mortality-medium
  report [
    [5.868854081e-05 9.361147039e-05 9.590083965e-05 0.0001151697119 0.00015828026 0.0002281754557 0.0003545986287 0.0005725072842 0.0008938828623 0.001394853478 0.002242165788 0.003742095451 0.005989665953 0.01067899424 0.01993479802 0.03634805997 0.06108262315 0.09355937464]
    [5.844321193e-05 9.330865434e-05 9.56908478e-05 0.0001148270505 0.0001577925813 0.0002274270889 0.0003534457737 0.000570640318 0.0008911873371 0.001390705863 0.002235424354 0.003731577573 0.005971643384 0.01064705754 0.01987278855 0.03626165137 0.06096941763 0.09343771709]
    [5.819890855e-05 9.300681779e-05 9.548131574e-05 0.0001144854084 0.0001573064051 0.0002266811763 0.0003522966661 0.0005687794383 0.0008884999367 0.001386570573 0.002228703166 0.003721089202 0.005953674881 0.01061521584 0.01981097001 0.03617544431 0.06085641505 0.09331620945]
    [5.795562637e-05 9.270595759e-05 9.527224246e-05 0.0001141447828 0.0001568217267 0.0002259377098 0.0003511512938 0.0005669246253 0.0008858206366 0.00138244757 0.002222002164 0.003710630255 0.005935760283 0.01058346886 0.01974934182 0.03608943834 0.06074361507 0.09319485157]
    [5.771336113e-05 9.240607057e-05 9.506362697e-05 0.0001138051706 0.0001563385415 0.0002251966815 0.0003500096446 0.0005650758592 0.0008831494125 0.001378336818 0.002215321288 0.003700200652 0.00591789943 0.01055181631 0.01968790342 0.036003633 0.06063101734 0.09307364329]
    [5.746806388e-05 9.210672228e-05 9.478246227e-05 0.0001135323771 0.0001558508548 0.0002245852347 0.0003487930164 0.0005632752039 0.0008805252021 0.00137427201 0.002208610765 0.003690110058 0.005900203741 0.01052058956 0.01962721968 0.03591851073 0.06051916367 0.09295170782]
    [5.722380918e-05 9.180834369e-05 9.450212911e-05 0.0001132602375 0.0001553646894 0.0002239754478 0.0003475806164 0.000561480285 0.0008779087859 0.001370219181 0.002201920547 0.003680046931 0.005882560809 0.01048945472 0.01956672111 0.03583358595 0.06040750965 0.09282992378]
    [5.69805926e-05 9.151093165e-05 9.422262504e-05 0.0001129887501 0.0001548800403 0.0002233673165 0.00034637243 0.0005596910841 0.0008753001408 0.001366178296 0.002195250572 0.003670011196 0.005864970478 0.01045841154 0.01950640716 0.03574885822 0.06029605494 0.09270829102]
    [5.673840972e-05 9.121448302e-05 9.39439476e-05 0.0001127179135 0.000154396903 0.0002227608361 0.0003451684425 0.000557907583 0.0008726992438 0.00136214932 0.002188600779 0.003660002779 0.005847432591 0.01042745974 0.01944627728 0.03566432709 0.06018479922 0.09258680937]
    [5.665467084e-05 9.091209967e-05 9.373421221e-05 0.00011237546 0.0001539130538 0.0002220138364 0.0003440827737 0.000556180344 0.0008702152403 0.00135802358 0.002182216212 0.003650089734 0.005830318889 0.01039683543 0.01938689793 0.03558028167 0.06007288428 0.09246277549]
    [5.657105554e-05 9.06107187e-05 9.352494504e-05 0.0001120340469 0.0001534307207 0.0002212693415 0.000343000519 0.000554458451 0.000867738304 0.001353910328 0.00217585025 0.003640203489 0.005813255127 0.01036630058 0.01932769809 0.03549643063 0.05996117074 0.09233889918]
    [5.648756364e-05 9.031033678e-05 9.331614505e-05 0.000111693671 0.0001529498991 0.0002205273428 0.0003419216679 0.0005527418873 0.000865268415 0.001349809526 0.002169502839 0.003630343971 0.00579624116 0.01033585495 0.01926867725 0.03541277356 0.05984965826 0.09221518026]
    [5.640419497e-05 9.001095061e-05 9.31078112e-05 0.0001113543292 0.0001524705842 0.0002197878321 0.0003408462095 0.0005510306365 0.000862805553 0.001345721137 0.002163173923 0.00362051111 0.005779276844 0.01030549827 0.01920983487 0.03532931001 0.05973834651 0.09209161856]
    [5.615905893e-05 8.970871432e-05 9.28307719e-05 0.0001110778194 0.0001521267208 0.0002191083216 0.000339631841 0.0005493723943 0.0008602551362 0.001341891051 0.002156888063 0.003610854356 0.005762730469 0.01027530553 0.01915166635 0.03524673405 0.05962751458 0.09196618934]
    [5.591498825e-05 8.940749282e-05 9.255455688e-05 0.0001108019963 0.0001517836328 0.0002184309118 0.0003384217983 0.000547719141 0.0008577122551 0.001338071858 0.002150620449 0.003601223311 0.00574623133 0.01024520078 0.01909367225 0.03516434756 0.0595168817 0.09184092218]
    [5.567197827e-05 8.91072827e-05 9.22791637e-05 0.000110526858 0.0001514413186 0.000217755596 0.0003372160661 0.0005460708616 0.0008551768874 0.001334263527 0.002144371028 0.003591617909 0.005729779292 0.01021518379 0.01903585206 0.03508215011 0.05940644754 0.09171581688]
    [5.543002441e-05 8.880808058e-05 9.20045899e-05 0.0001102524028 0.0001510997763 0.0002170823679 0.0003360146289 0.000544427541 0.000852649011 0.001330466029 0.002138139748 0.00358203808 0.005713374224 0.01018525428 0.01897820526 0.0350001413 0.05929621177 0.09159087328]
    [5.518484982e-05 8.858035397e-05 9.172376412e-05 0.0001099800222 0.0001506843966 0.0002163367316 0.0003349980001 0.0005427713857 0.0008502389935 0.001326644385 0.002132029745 0.003572637577 0.005697392558 0.01015550752 0.01892145062 0.03491871127 0.05918605453 0.09146789716]
    [5.494075963e-05 8.835321128e-05 9.144379547e-05 0.0001097083144 0.0001502701587 0.0002155936562 0.0003339844467 0.0005411202672 0.0008478357851 0.001322833712 0.002125937182 0.0035632617 0.005681455469 0.0101258472 0.01886486407 0.03483746725 0.05907609545 0.09134507773]
    [5.469774906e-05 8.812665102e-05 9.116468133e-05 0.0001094372778 0.0001498570594 0.0002148531328 0.0003329739593 0.00053947417 0.0008454393664 0.001319033977 0.002119862012 0.003553910384 0.005665562833 0.01009627306 0.01880844512 0.03475640884 0.05896633419 0.0912224148]
    [5.445581333e-05 8.790067169e-05 9.088641909e-05 0.0001091669108 0.0001494450958 0.0002141151527 0.0003319665287 0.0005378330789 0.0008430497185 0.001315245149 0.002113804184 0.003544583566 0.005649714527 0.01006678486 0.01875219328 0.03467553562 0.05885677042 0.09109990821]
    [5.421047423e-05 8.767868271e-05 9.066982673e-05 0.0001088919812 0.0001489515189 0.0002135053413 0.0003310435299 0.0005361696885 0.0008405966805 0.001311498116 0.002107866499 0.003535448918 0.005633968644 0.01003579815 0.01870291637 0.03458998672 0.05874973712 0.09097529758]
    [5.396624043e-05 8.745725433e-05 9.045375051e-05 0.0001086177439 0.0001484595721 0.0002128972666 0.000330123097 0.0005345114413 0.0008381507773 0.00130776175 0.002101945475 0.003526337769 0.005618266521 0.01000490635 0.01865376771 0.03450464508 0.05864289233 0.09085084874]
    [5.372310693e-05 8.723638514e-05 9.02381892e-05 0.0001083441973 0.0001479692499 0.0002122909234 0.0003292052228 0.0005328583212 0.0008357119879 0.001304036022 0.002096041066 0.003517250059 0.005602608037 0.009974109148 0.01860474698 0.03441951023 0.05853623576 0.09072656152]
    [5.34810688e-05 8.701607371e-05 9.002314158e-05 0.0001080713395 0.0001474805471 0.000211686307 0.0003282899003 0.0005312103126 0.0008332802918 0.001300320901 0.002090153226 0.003508185727 0.005586993072 0.009943406273 0.01855585385 0.03433458168 0.05842976709 0.09060243571]
    [5.323572036e-05 8.693916032e-05 8.973940135e-05 0.000107796464 0.0001470550017 0.0002110766843 0.0003272364721 0.0005296847265 0.0008308327759 0.001296859983 0.002084234895 0.003499186519 0.005571867891 0.009913181047 0.01850679793 0.03425049279 0.05832398971 0.0904792639]
    [5.299149744e-05 8.686231491e-05 8.945655539e-05 0.0001075222876 0.0001466306841 0.0002104688169 0.0003261864236 0.0005281635206 0.0008283924458 0.00129340827 0.002078333305 0.003490210356 0.005556783543 0.009883047237 0.01845787048 0.03416660618 0.05821839785 0.09035625108]
    [5.274839489e-05 8.678553742e-05 8.917460089e-05 0.0001072488086 0.0001462075908 0.0002098627 0.0003251397439 0.0005266466823 0.0008259592806 0.001289965738 0.002072448408 0.003481257178 0.005541739918 0.009853004571 0.01840907117 0.03408292138 0.0581129912 0.09023339709]
    [5.250640756e-05 8.670882778e-05 8.889353502e-05 0.0001069760251 0.0001457857182 0.0002092583284 0.0003240964223 0.0005251341991 0.0008235332591 0.001286532363 0.002066580158 0.003472326927 0.005526736907 0.009823052775 0.01836039966 0.03399943792 0.05800776946 0.09011070173]
    [5.242261258e-05 8.634109971e-05 8.874445182e-05 0.0001067054314 0.0001453603917 0.0002085825134 0.0003231759739 0.0005236086489 0.0008212292381 0.001283007161 0.002060902659 0.003463626606 0.005511882532 0.009793633866 0.01831221876 0.0339165877 0.05790334422 0.08998688008]
    [5.233895133e-05 8.597493108e-05 8.859561864e-05 0.0001064355221 0.000144936306 0.0002079088808 0.0003222581392 0.0005220875293 0.0008189316604 0.001279491613 0.002055240741 0.003454948047 0.005497067972 0.009764302628 0.01826416311 0.03383393582 0.05779910113 0.08986322005]
    [5.225542359e-05 8.561031529e-05 8.844703505e-05 0.0001061662956 0.0001445134574 0.0002072374236 0.0003213429108 0.0005205708276 0.0008166405081 0.001275985691 0.002049594363 0.003446291196 0.00548229312 0.009735058803 0.01821623239 0.03375148181 0.05769503991 0.08973972144]
    [5.217202915e-05 8.524724576e-05 8.829870064e-05 0.00010589775 0.0001440918424 0.0002065681346 0.0003204302812 0.0005190585308 0.0008143557633 0.00127248937 0.002043963481 0.003437655998 0.00546755787 0.009705902132 0.0181684263 0.03366922522 0.05759116027 0.08961638407]
    [5.200592187e-05 8.502539598e-05 8.808252383e-05 0.0001055574028 0.0001437386148 0.0002059589946 0.0003194439009 0.0005176046853 0.0008121947876 0.001268965258 0.002038379118 0.003429167902 0.005453144129 0.009677479701 0.01812044342 0.03358799246 0.0574874946 0.08949469425]
    [5.184034344e-05 8.480412354e-05 8.786687625e-05 0.0001052181493 0.000143386253 0.0002053516506 0.0003184605565 0.0005161549108 0.0008100395439 0.0012654509 0.002032809997 0.003420700728 0.005438768281 0.009649140095 0.01807258609 0.03350695227 0.0573840098 0.08937316144]
    [5.167529217e-05 8.458342691e-05 8.765175661e-05 0.0001048799862 0.000143034755 0.0002047460974 0.0003174802387 0.0005147091961 0.0008078900171 0.001261946269 0.002027256076 0.003412254426 0.005424430228 0.009620883076 0.018024854 0.0334261042 0.05728070556 0.08925178545]
    [5.151076639e-05 8.436330461e-05 8.743716361e-05 0.0001045429098 0.0001426841185 0.0002041423298 0.0003165029381 0.0005132675296 0.000805746192 0.001258451338 0.002021717314 0.003403828943 0.005410129871 0.009592708404 0.01797724681 0.03334544783 0.0571775816 0.08913056611]
    [5.126890718e-05 8.42128133e-05 8.715354094e-05 0.0001043381992 0.0001422591022 0.0002036691192 0.0003155848333 0.0005117458168 0.0008034537961 0.001255285538 0.00201622268 0.003395385693 0.005396229114 0.009564877492 0.01793030443 0.03326501052 0.05707513386 0.08901289689]
    [5.102818355e-05 8.406259043e-05 8.687083822e-05 0.0001041338895 0.0001418353518 0.0002031970055 0.0003146693913 0.0005102286143 0.0008011679195 0.001252127697 0.002010742964 0.003386963352 0.005382363977 0.009537126936 0.0178834835 0.03318476389 0.05697286407 0.08889537532]
    [5.078859017e-05 8.391263553e-05 8.658905247e-05 0.0001039299798 0.0001414128635 0.000202725986 0.0003137566043 0.0005087159088 0.0007988885438 0.001248977796 0.002005278127 0.003378561867 0.005368534368 0.009509456505 0.01783678373 0.03310470751 0.05687077196 0.08877800124]
    [5.055012172e-05 8.376294812e-05 8.630818072e-05 0.0001037264693 0.0001409916336 0.0002022560583 0.0003128464648 0.0005072076869 0.0007966156505 0.001245835813 0.001999828126 0.003370181186 0.005354740199 0.009481865971 0.01779020479 0.03302484094 0.05676885723 0.08866077447]
    [5.038588494e-05 8.353969555e-05 8.609647145e-05 0.0001035140324 0.0001406396728 0.0002016343659 0.0003119276076 0.0005058013779 0.0007945131637 0.00124245321 0.001994670141 0.003361859877 0.005341157003 0.009455052434 0.01773973205 0.03295597584 0.05666329869 0.08854241605]
    [5.022218176e-05 8.3317038e-05 8.588528148e-05 0.0001033020306 0.0001402885905 0.0002010145844 0.0003110114487 0.0005043989672 0.0007924162237 0.001239079785 0.001989525446 0.003353559078 0.005327608171 0.009428314362 0.01768940121 0.03288725189 0.05655793048 0.08842420785]
    [5.005901042e-05 8.309497386e-05 8.567460952e-05 0.0001030904629 0.0001399383845 0.0002003967077 0.0003100979803 0.0005030004438 0.000790324816 0.001235715515 0.001984394006 0.003345278741 0.005314093616 0.009401651542 0.01763921189 0.0328186688 0.0564527523 0.08830614971]
    [4.989636922e-05 8.287350157e-05 8.546445431e-05 0.0001028793285 0.0001395890527 0.00019978073 0.0003091871943 0.0005016057971 0.0007882389259 0.001232360373 0.001979275789 0.003337018815 0.005300613252 0.009375063767 0.01758916368 0.0327502263 0.05634776381 0.08818824144]
    [4.973552854e-05 8.265014723e-05 8.532016262e-05 0.0001025315826 0.0001392372363 0.000199229167 0.0003082687181 0.0005003331308 0.0007860719053 0.001229129463 0.001974054287 0.003329059248 0.005287386747 0.009348892753 0.01753995384 0.03268143816 0.05624236597 0.08807256948]
    [4.957520631e-05 8.242739483e-05 8.517611454e-05 0.000102185012 0.0001388863066 0.0001986791266 0.0003073529698 0.0004990636927 0.00078391084 0.001225907019 0.001968846546 0.003321118634 0.005274193158 0.009322794453 0.01749088045 0.03261279207 0.05613715936 0.0879570418]
    [4.941540087e-05 8.220524275e-05 8.503230965e-05 0.0001018396128 0.0001385362614 0.0001981306046 0.0003064399415 0.0004977974746 0.0007817557135 0.001222693018 0.00196365253 0.00331319693 0.005261032403 0.009296768666 0.01744194314 0.03254428772 0.05603214365 0.08784165825]
    [4.925611055e-05 8.198368937e-05 8.488874753e-05 0.0001014953811 0.0001381870982 0.0001975835969 0.000305529625 0.0004965344683 0.0007796065096 0.001219487438 0.001958472203 0.003305294089 0.005247904403 0.009270815193 0.01739314152 0.03247592483 0.05592731852 0.08772641868]
    [4.909190692e-05 8.183432212e-05 8.460958378e-05 0.0001012832184 0.0001377636043 0.0001970323172 0.0003047431568 0.0004951987568 0.0007775115487 0.001216268948 0.001953548812 0.003297292213 0.005235041095 0.009245451599 0.01734526994 0.03240736564 0.0558232368 0.08761345073]
    [4.892825068e-05 8.1685227e-05 8.433133804e-05 0.0001010714992 0.0001373414081 0.0001964825755 0.0003039587128 0.0004938666375 0.0007754222152 0.001213058948 0.001948637785 0.003289309678 0.005222209233 0.009220157072 0.01729752896 0.03233894876 0.05571934301 0.08750062117]
    [4.876514e-05 8.15364035e-05 8.405400729e-05 0.0001008602225 0.0001369205058 0.0001959343676 0.0003031762877 0.0004925381008 0.000773338494 0.001209857414 0.001943739093 0.003281346436 0.005209408742 0.009194931426 0.01724991822 0.03227067388 0.05561563682 0.08738792985]
    [4.860257306e-05 8.138785114e-05 8.377758854e-05 0.0001006493875 0.0001365008932 0.000195387689 0.0003023958764 0.000491213137 0.00077126037 0.001206664324 0.001938852703 0.003273402441 0.005196639545 0.009169774477 0.01720243737 0.03220254075 0.05551211794 0.08727537662]
    [4.852069431e-05 8.116443591e-05 8.356601597e-05 0.0001004373469 0.0001362170219 0.0001948367848 0.0003015458459 0.0004898795878 0.0007692381872 0.001203593724 0.001933939318 0.0032656747 0.005183952757 0.00914519708 0.01715560972 0.03213431698 0.05540991229 0.08716376497]
    [4.843895348e-05 8.094163394e-05 8.335497768e-05 0.0001002257531 0.000135933741 0.0001942874337 0.0003006982046 0.0004885496579 0.0007672213043 0.001200530933 0.001929038373 0.003257965172 0.00517129686 0.009120685254 0.01710890844 0.03206623534 0.05530788926 0.08705228915]
    [4.835735037e-05 8.071944356e-05 8.314447233e-05 0.000100014605 0.0001356510491 0.0001937396314 0.0002998529455 0.0004872233377 0.0007652097075 0.001197475931 0.001924149835 0.003250273814 0.005158671782 0.009096238824 0.01706233317 0.03199829555 0.05520604853 0.08694094901]
    [4.827588472e-05 8.049786308e-05 8.293449856e-05 9.980390166e-05 0.0001353689451 0.0001931933735 0.0002990100622 0.0004859006173 0.000763203383 0.001194428698 0.001919273674 0.003242600585 0.005146077446 0.009071857619 0.0170158836 0.03193049731 0.05510438981 0.0868297444]
    [4.80324268e-05 8.034588746e-05 8.272302217e-05 9.952616324e-05 0.0001350176473 0.0001927085622 0.0002981603001 0.0004847031417 0.0007613218736 0.00119122927 0.001914515531 0.003234988965 0.005133824571 0.009047875156 0.01697022685 0.03186278654 0.05500368545 0.08671742276]
    [4.779019661e-05 8.019419876e-05 8.2512085e-05 9.924919768e-05 0.0001346672611 0.0001922249674 0.0002973129527 0.0004835086164 0.0007594450009 0.001188038407 0.001909769172 0.003227395183 0.005121600796 0.009023955805 0.01692469155 0.03179521699 0.05490315973 0.08660523943]
    [4.754918798e-05 8.004279642e-05 8.230168568e-05 9.897300284e-05 0.0001343177841 0.0001917425861 0.0002964680129 0.0004823170343 0.0007575727535 0.001184856086 0.001905034569 0.003219819197 0.005109406051 0.0090000994 0.01687927738 0.03172778837 0.05480281236 0.08649319426]
    [4.730939475e-05 7.989167991e-05 8.209182285e-05 9.869757657e-05 0.000133969214 0.0001912614152 0.0002956254741 0.000481128388 0.0007557051199 0.001181682284 0.001900311693 0.003212260967 0.005097240268 0.008976305778 0.01683398403 0.03166050039 0.05470264304 0.08638128708]
    [4.7226832e-05 7.960060869e-05 8.201761246e-05 9.849027626e-05 0.0001336103181 0.0001907118761 0.0002948212291 0.0004799289941 0.0007537695288 0.001178808104 0.001895425827 0.003204902035 0.00508517407 0.00895299074 0.01679044699 0.03158743435 0.0546146088 0.08626903909]
    [4.714441334e-05 7.931059788e-05 8.194346917e-05 9.828341134e-05 0.0001332523835 0.0001901639158 0.0002940191717 0.0004787325894 0.0007518388934 0.00117594091 0.00189055251 0.003197559935 0.005073136362 0.008929735987 0.01674702159 0.03151453417 0.05452671211 0.08615692999]
    [4.706213851e-05 7.902164365e-05 8.186939289e-05 9.807698088e-05 0.0001328954077 0.0001896175298 0.0002932192959 0.0004775391666 0.0007499132011 0.001173080685 0.001885691712 0.003190234627 0.005061127078 0.008906541365 0.01670370755 0.03144179949 0.05443895277 0.08604495961]
    [4.698000726e-05 7.873374212e-05 8.179538358e-05 9.787098399e-05 0.0001325393883 0.0001890727135 0.0002924215959 0.000476348718 0.0007479924392 0.001170227414 0.001880843399 0.003182926075 0.00504914615 0.008883406719 0.01666050458 0.03136922995 0.05435133058 0.0859331278]
    [4.673579677e-05 7.865953425e-05 8.158297252e-05 9.766376108e-05 0.000132108909 0.0001885933344 0.0002916818144 0.0004750855918 0.0007462008884 0.001167289057 0.001876125479 0.003175749251 0.005037484461 0.008860541594 0.01661777063 0.03129803504 0.05426325744 0.08581972735]
    [4.64928557e-05 7.858539631e-05 8.137111305e-05 9.745697691e-05 0.0001316798278 0.0001881151706 0.0002909439041 0.0004738258142 0.0007444136269 0.001164358074 0.001871419382 0.003168588584 0.005025849639 0.008837735059 0.01657514538 0.0312269991 0.05417532289 0.08570646943]
    [4.625117746e-05 7.851132825e-05 8.115980372e-05 9.725063055e-05 0.0001312521402 0.000187638219 0.0002902078604 0.0004725693763 0.0007426306447 0.001161434447 0.001866725079 0.003161444037 0.00501424162 0.008814986965 0.01653262853 0.03115612178 0.05408752673 0.08559335387]
    [4.601075547e-05 7.843733e-05 8.094904311e-05 9.704472106e-05 0.0001308258415 0.0001871624766 0.0002894736785 0.0004713162694 0.0007408519314 0.001158518156 0.00186204254 0.003154315574 0.005002660345 0.008792297164 0.01649021983 0.03108540274 0.05399986876 0.08548038052]
    [4.593173789e-05 7.814393078e-05 8.080735528e-05 9.683752875e-05 0.0001305391049 0.0001866793603 0.00028867388 0.000470119111 0.0007391326861 0.001155655231 0.00185741957 0.003147315671 0.004991074404 0.008769969788 0.01644873307 0.0310154271 0.05391236522 0.08536567213]
    [4.5852856e-05 7.785162898e-05 8.066591545e-05 9.663077878e-05 0.0001302529967 0.0001861974909 0.0002878762911 0.0004689249927 0.0007374174291 0.001152799377 0.001852808068 0.003140331276 0.004979515228 0.00874769886 0.0164073498 0.03094560646 0.05382499941 0.08525111038]
    [4.577410959e-05 7.756042052e-05 8.052472317e-05 9.64244702e-05 0.0001299675156 0.0001857168653 0.0002870809055 0.0004677339067 0.0007357061511 0.001149950577 0.001848208003 0.003133362357 0.004967982755 0.008725484238 0.01636606979 0.03087594049 0.05373777112 0.08513669512]
    [4.56954984e-05 7.72703013e-05 8.038377802e-05 9.621860207e-05 0.0001296826601 0.0001852374802 0.0002862877172 0.0004665458455 0.0007339988428 0.001147108812 0.00184361935 0.003126408878 0.004956476925 0.008703325783 0.01632489277 0.03080642884 0.05365068015 0.08502242617]
    [4.553061952e-05 7.712490424e-05 8.017137194e-05 9.601155087e-05 0.0001293921731 0.0001847583521 0.0002854848771 0.0004654863125 0.0007322141543 0.001144254604 0.001839235686 0.003119349645 0.00494529234 0.008681603072 0.01628438114 0.03073804921 0.05356283469 0.08491333454]
    [4.536633555e-05 7.697978076e-05 7.99595271e-05 9.58049452e-05 0.0001291023367 0.0001842804632 0.0002846842881 0.0004644291851 0.0007304338035 0.001141407494 0.001834862436 0.003112306326 0.004934132931 0.008659934342 0.01624396922 0.03066981895 0.05347512896 0.0848043763]
    [4.520264433e-05 7.683493035e-05 7.974824202e-05 9.55987841e-05 0.0001288131496 0.0001838038103 0.0002838859439 0.000463374458 0.0007286577801 0.001138567464 0.001830499576 0.003105278886 0.004922998642 0.008638319461 0.01620365675 0.03060173774 0.05338756276 0.0846955513]
    [4.503954373e-05 7.669035249e-05 7.953751522e-05 9.539306661e-05 0.0001285246101 0.0001833283901 0.0002830898382 0.0004623221256 0.0007268860734 0.001135734496 0.001826147079 0.003098267288 0.004911889416 0.008616758294 0.0161634435 0.03053380526 0.05330013588 0.08458685941]
    [4.49570746e-05 7.647112362e-05 7.93250221e-05 9.525536892e-05 0.0001281664971 0.0001828456911 0.0002824222827 0.000461192048 0.0007252452376 0.001133027805 0.001821636879 0.00309146785 0.00490085611 0.008595549349 0.01612413442 0.03046637071 0.05321303403 0.08447782323]
    [4.487475648e-05 7.625252142e-05 7.911309666e-05 9.511786997e-05 0.0001278093819 0.0001823642629 0.0002817563012 0.000460064732 0.0007236081044 0.001130327562 0.001817137809 0.003084683311 0.004889847527 0.008574392381 0.01608492015 0.03039908274 0.05312607049 0.08436892103]
    [4.479258907e-05 7.60345441e-05 7.890173737e-05 9.49805695e-05 0.0001274532616 0.0001818841021 0.0002810918899 0.000458940171 0.0007219746654 0.00112763375 0.00181264984 0.003077913638 0.004878863611 0.008553287263 0.01604580048 0.03033194105 0.05303924505 0.08426015266]
    [4.471057212e-05 7.581718987e-05 7.869094274e-05 9.484346721e-05 0.0001270981336 0.0001814052055 0.0002804290452 0.0004578183582 0.0007203449124 0.001124946354 0.001808172946 0.003071158799 0.004867904307 0.00853223387 0.01600677517 0.03026494532 0.05295255751 0.08415151798]
    [4.454933171e-05 7.574308742e-05 7.84814912e-05 9.456953537e-05 0.0001268126683 0.0001809838157 0.0002796289672 0.0004566630766 0.0007186992572 0.001122453209 0.001803841913 0.003064251012 0.00485727997 0.008511451359 0.01596810822 0.03020129467 0.05286002053 0.08405097272]
    [4.438867277e-05 7.566905739e-05 7.827259713e-05 9.429639468e-05 0.0001265278441 0.0001805634047 0.0002788311716 0.0004555107096 0.0007170573603 0.001119965586 0.001799521244 0.003057358738 0.004846678763 0.008490719252 0.01592953392 0.03013777578 0.05276764071 0.083950542]
    [4.42285932e-05 7.559509971e-05 7.806425906e-05 9.402404285e-05 0.0001262436596 0.0001801439702 0.0002780356518 0.0004543612499 0.0007154192131 0.001117483473 0.001795210916 0.003050481943 0.004836100638 0.008470037428 0.01589105205 0.03007438841 0.05267541781 0.08385022572]
    [4.406909092e-05 7.552121432e-05 7.78564755e-05 9.375247761e-05 0.0001259601133 0.0001797255099 0.0002772424014 0.0004532146902 0.0007137848069 0.001115006858 0.001790910902 0.003043620591 0.004825545544 0.008449405766 0.0158526624 0.03001113229 0.05258335158 0.08375002375]
    [4.390439503e-05 7.537585347e-05 7.771787101e-05 9.3610039e-05 0.0001256069449 0.0001792384987 0.0002766416352 0.000452121664 0.0007121434368 0.001112452391 0.001786744695 0.003036753284 0.004815212833 0.008429100822 0.01581478889 0.02994861517 0.05249309799 0.08364781392]
    [4.374031463e-05 7.523077241e-05 7.757951326e-05 9.346781678e-05 0.0001252547667 0.0001787528071 0.0002760421706 0.0004510312733 0.0007105058398 0.001109903773 0.001782588172 0.003029901447 0.004804902194 0.008408844466 0.01577700513 0.02988622626 0.05240299499 0.08354572307]
    [4.357684743e-05 7.508597057e-05 7.744140182e-05 9.332581063e-05 0.0001249035758 0.0001782684315 0.0002754440048 0.0004499435118 0.0007088720072 0.00110736099 0.001778441309 0.003023065047 0.004794613579 0.008388636583 0.01573931092 0.02982396532 0.05231304234 0.08344375106]
    [4.341399112e-05 7.494144744e-05 7.730353624e-05 9.318402023e-05 0.0001245533695 0.0001777853683 0.000274847135 0.000448858373 0.0007072419302 0.00110482403 0.001774304085 0.003016244048 0.004784346942 0.008368477058 0.01570170605 0.02976183208 0.05222323981 0.08334189778]
    [4.325277554e-05 7.472225055e-05 7.723235019e-05 9.290997716e-05 0.000124339629 0.0001773645411 0.0002741154755 0.0004477013229 0.0007057401761 0.001102419501 0.001770149102 0.003009583143 0.00477414079 0.008348616805 0.01566458159 0.02970055766 0.05213449532 0.08324097897]
    [4.309215861e-05 7.450369477e-05 7.716122968e-05 9.263673999e-05 0.0001241262553 0.0001769447099 0.0002733857634 0.0004465472547 0.0007042416096 0.001100020203 0.001766003841 0.003002936925 0.004763956357 0.008328803486 0.0156275442 0.02963940746 0.05204589746 0.08314017674]
    [4.293213811e-05 7.428577822e-05 7.709017467e-05 9.236430634e-05 0.0001239132477 0.0001765258723 0.0002726579935 0.0004453961608 0.000702746224 0.001097626123 0.001761868278 0.002996305362 0.004753793598 0.008309036993 0.01559059369 0.02957838124 0.051957446 0.08303949098]
    [4.277271182e-05 7.406849903e-05 7.701918508e-05 9.209267384e-05 0.0001237006057 0.0001761080261 0.0002719321608 0.0004442480335 0.0007012540127 0.001095237251 0.001757742392 0.002989688422 0.004743652467 0.008289317214 0.01555372985 0.02951747874 0.05186914072 0.08293892155]
    [4.269389824e-05 7.392081486e-05 7.674212514e-05 9.195030658e-05 0.0001234869641 0.0001755516012 0.0002712682932 0.0004433579227 0.0006996176655 0.001092840483 0.001753677418 0.002983227008 0.004733656447 0.008269919488 0.01551720374 0.02945770565 0.05178163201 0.08284009335]
    [4.261522989e-05 7.377342515e-05 7.646606182e-05 9.18081594e-05 0.0001232736916 0.0001749969342 0.000270606046 0.0004424695949 0.0006979851354 0.001090448956 0.001749621836 0.002976779538 0.004723681441 0.008250566966 0.01548076274 0.02939805176 0.05169426687 0.08274137752]
    [4.253670648e-05 7.36263293e-05 7.619099155e-05 9.166623196e-05 0.0001230607873 0.0001744440195 0.0002699454153 0.0004415830467 0.0006963564133 0.001088062661 0.001745575625 0.002970345982 0.004713727405 0.008231259543 0.01544440663 0.02933851684 0.05160704508 0.08264277395]
    [4.245832777e-05 7.347952674e-05 7.591691074e-05 9.152452391e-05 0.0001228482507 0.0001738928516 0.0002692863973 0.0004406982744 0.0006947314906 0.001085681584 0.001741538764 0.002963926309 0.004703794295 0.008211997115 0.01540813524 0.02927910066 0.05151996643 0.08254428252]
    [4.229363327e-05 7.340553777e-05 7.570772054e-05 9.138556699e-05 0.0001224954372 0.0001735422648 0.0002686194307 0.0004396115492 0.0006933005401 0.00108336748 0.001737485316 0.002957508759 0.004694092993 0.008192864034 0.01537264932 0.02922027925 0.05143441454 0.08244373044]
    [4.21295776e-05 7.333162331e-05 7.549910675e-05 9.124682102e-05 0.0001221436368 0.0001731923847 0.0002679541159 0.0004385275032 0.0006918725359 0.001081058305 0.001733441295 0.002951105083 0.004684411653 0.008173775348 0.01533724449 0.02916157422 0.05134900084 0.08234329526]
    [4.196615829e-05 7.325778327e-05 7.529106778e-05 9.11082857e-05 0.0001217928468 0.00017284321 0.0002672904486 0.0004374461299 0.0006904474721 0.00107875405 0.001729406678 0.002944715253 0.004674750233 0.008154730954 0.01530192057 0.02910298537 0.05126372512 0.08224297688]
    [4.180337286e-05 7.318401757e-05 7.508360204e-05 9.09699607e-05 0.0001214430641 0.0001724947392 0.000266628425 0.0004363674225 0.0006890253424 0.001076454704 0.001725381444 0.002938339237 0.004665108693 0.00813573075 0.01526667737 0.02904451245 0.05117858716 0.08214277517]
    [4.180337286e-05 7.318401757e-05 7.508360204e-05 9.09699607e-05 0.0001214430641 0.0001724947392 0.000266628425 0.0004363674225 0.0006890253424 0.001076454704 0.001725381444 0.002938339237 0.004665108693 0.00813573075 0.01526667737 0.02904451245 0.05117858716 0.08214277517]
    [4.180337286e-05 7.318401757e-05 7.508360204e-05 9.09699607e-05 0.0001214430641 0.0001724947392 0.000266628425 0.0004363674225 0.0006890253424 0.001076454704 0.001725381444 0.002938339237 0.004665108693 0.00813573075 0.01526667737 0.02904451245 0.05117858716 0.08214277517]
    [4.180337286e-05 7.318401757e-05 7.508360204e-05 9.09699607e-05 0.0001214430641 0.0001724947392 0.000266628425 0.0004363674225 0.0006890253424 0.001076454704 0.001725381444 0.002938339237 0.004665108693 0.00813573075 0.01526667737 0.02904451245 0.05117858716 0.08214277517]
  ]
end

to-report forecast-mortality-high
  report [
    [5.899721488e-05 9.334286769e-05 9.56585471e-05 0.0001153306257 0.0001587101279 0.0002283812641 0.0003550928886 0.0005728753856 0.000895200709 0.001396775625 0.002244880146 0.003744117447 0.005997730895 0.01070141517 0.01996765748 0.03637376428 0.06110402101 0.09353393272]
    [5.874098703e-05 9.303446291e-05 9.537351137e-05 0.0001150103337 0.0001582414583 0.0002276542684 0.0003539511588 0.0005710894495 0.0008925622212 0.001392674099 0.002238297936 0.003733460315 0.005980187287 0.01067282567 0.01991060897 0.03628912325 0.06099139051 0.09340280737]
    [5.848587196e-05 9.272707705e-05 9.508932493e-05 0.0001146909311 0.0001577741725 0.0002269295866 0.0003528130992 0.0005693090796 0.0008899315064 0.001388584607 0.002231735005 0.00372283346 0.005962694841 0.01064431213 0.0198537218 0.03620467545 0.06087896081 0.09327185623]
    [5.823186483e-05 9.242070674e-05 9.480598524e-05 0.0001143724155 0.0001573082664 0.0002262072114 0.0003516786983 0.0005675342583 0.000887308542 0.001384507116 0.002225191295 0.003712236797 0.005945253408 0.01061587436 0.01979699551 0.03612042046 0.06076673159 0.09314107911]
    [5.797896084e-05 9.211534864e-05 9.452348979e-05 0.0001140547844 0.0001568437361 0.0002254871355 0.0003505479442 0.0005657649685 0.000884693305 0.00138044159 0.00221866675 0.00370167024 0.005927862841 0.01058751215 0.01974042967 0.03603635787 0.06065470251 0.09301047579]
    [5.77360393e-05 9.182589291e-05 9.425683101e-05 0.000113756443 0.0001564039769 0.0002248028451 0.0003494722512 0.0005640864327 0.0008822225998 0.001376610937 0.002212524441 0.003691751213 0.005911466355 0.01056034406 0.01968611084 0.0359550841 0.06054452148 0.09287920559]
    [5.749413553e-05 9.153734669e-05 9.399092447e-05 0.0001134588818 0.0001559654507 0.0002241206311 0.0003483998585 0.0005624128754 0.0008797587916 0.001372790907 0.002206399118 0.003681858717 0.005895115087 0.0105332453 0.01963193997 0.0358739902 0.06043453409 0.09274811104]
    [5.725324527e-05 9.124970714e-05 9.372576804e-05 0.000113162099 0.0001555281538 0.0002234404872 0.0003473307559 0.0005607442819 0.0008773018611 0.00136898147 0.002200290733 0.003671992679 0.005878808913 0.01050621572 0.01957791668 0.03579307579 0.06032474003 0.09261719192]
    [5.701336427e-05 9.09629714e-05 9.34613596e-05 0.0001128660924 0.000155092083 0.0002227624072 0.0003462649335 0.0005590806376 0.0008748517891 0.001365182597 0.002194199241 0.003662153031 0.005862547709 0.01047925513 0.01952404056 0.03571234047 0.06021513897 0.09248644802]
    [5.677407656e-05 9.067629079e-05 9.319697302e-05 0.000112569902 0.0001546560533 0.0002220849331 0.0003451990788 0.0005574170879 0.0008723978856 0.001361379678 0.002188102135 0.003652327746 0.005846321149 0.01045199876 0.01947000508 0.03563115624 0.06010401946 0.09235276999]
    [5.653579312e-05 9.039051364e-05 9.293333431e-05 0.0001122744888 0.0001542212493 0.0002214095191 0.0003441365044 0.0005557584867 0.000869950862 0.001357587346 0.002182021952 0.003642528774 0.005830139369 0.01042481291 0.01941611767 0.03555015314 0.05999309838 0.09221927519]
    [5.629850974e-05 9.010563711e-05 9.267044135e-05 0.0001119798508 0.0001537876677 0.000220736159 0.0003430772002 0.0005541048194 0.0008675106993 0.001353805571 0.002175958646 0.003632756044 0.005814002246 0.01039769741 0.01936237792 0.03546933079 0.05988237542 0.09208596341]
    [5.606222222e-05 8.982165836e-05 9.240829204e-05 0.0001116859859 0.0001533553049 0.0002200648465 0.0003420211562 0.0005524560713 0.0008650773781 0.001350034324 0.00216991217 0.003623009486 0.005797909659 0.01037065206 0.01930878545 0.03538868879 0.05977185025 0.09195283443]
    [5.58355557e-05 8.955321227e-05 9.216172711e-05 0.0001114110709 0.0001529473107 0.000219428622 0.0003410187834 0.0005508960863 0.0008627863141 0.001346493846 0.002164241753 0.003613903771 0.005782804817 0.01034488005 0.01925745821 0.0353109845 0.05966374873 0.09182063619]
    [5.560980559e-05 8.928556844e-05 9.191582003e-05 0.0001111368325 0.0001525404019 0.0002187942368 0.0003400193478 0.0005493405052 0.0008605013151 0.001342962646 0.002158586137 0.0036048209 0.005767739211 0.01031917175 0.01920626607 0.03523344769 0.05955583646 0.09168861827]
    [5.538496819e-05 8.901872447e-05 9.167056905e-05 0.0001108632692 0.0001521345755 0.0002181616853 0.0003390228408 0.0005477893154 0.0008582223651 0.001339440701 0.002152945285 0.003595760816 0.005752712742 0.01029352701 0.01915520868 0.03515607802 0.05944811314 0.09155678043]
    [5.516103982e-05 8.875267797e-05 9.142597242e-05 0.0001105903792 0.0001517298287 0.0002175309625 0.0003380292538 0.0005462425045 0.0008559494481 0.001335927986 0.002147319158 0.003586723461 0.005737725307 0.01026794567 0.01910428569 0.03507887514 0.05934057846 0.09142512247]
    [5.493457496e-05 8.847959606e-05 9.117489353e-05 0.0001103087619 0.0001513175433 0.0002168909406 0.0003370197613 0.0005446661687 0.0008536117112 0.001332300293 0.002141498704 0.003577411353 0.005722414662 0.01024180347 0.01905347069 0.03500374239 0.05923946021 0.09130730087]
    [5.470903983e-05 8.820735436e-05 9.092450413e-05 0.0001100278618 0.0001509063781 0.0002162528015 0.000336013283 0.0005430943806 0.0008512803562 0.001328682444 0.002135694009 0.003568123377 0.005707144754 0.01021572749 0.01900278955 0.03492876763 0.05913850881 0.09118962336]
    [5.448443062e-05 8.793595027e-05 9.067480233e-05 0.0001097476769 0.0001504963301 0.0002156165398 0.0003350098099 0.0005415271271 0.0008489553659 0.001325074413 0.002129905032 0.003558859473 0.005691915477 0.01018971755 0.0189522419 0.03485395054 0.05903772398 0.0910720898]
    [5.426074352e-05 8.766538123e-05 9.042578624e-05 0.0001094682055 0.0001500873962 0.0002149821499 0.0003340093332 0.0005399643951 0.0008466367228 0.001321476173 0.00212413173 0.003549619577 0.005676726722 0.0101637735 0.01890182742 0.0347792908 0.05893710548 0.09095470002]
    [5.404613531e-05 8.741493018e-05 9.018580922e-05 0.0001092087331 0.0001496927656 0.0002143811336 0.000333085964 0.0005384789404 0.0008444146241 0.001318168705 0.002118728181 0.00354102801 0.005662453683 0.01013701523 0.01885973142 0.03470250765 0.0588414326 0.09083819805]
    [5.383237589e-05 8.716519461e-05 8.994646902e-05 0.0001089498757 0.0001492991726 0.0002137817973 0.0003321651471 0.0005369975712 0.0008421983551 0.001314869509 0.002113338364 0.0035324572 0.00564821643 0.01011032704 0.01881772828 0.03462589096 0.05874591012 0.09072183773]
    [5.361946189e-05 8.691617248e-05 8.970776397e-05 0.0001086916318 0.0001489066143 0.0002131841364 0.0003312468753 0.0005355202761 0.0008399879005 0.001311578566 0.002107962243 0.003523907099 0.005634014872 0.01008370876 0.01877581778 0.03454944038 0.05865053783 0.09060561893]
    [5.340738997e-05 8.666786175e-05 8.946969239e-05 0.0001084340001 0.0001485150882 0.0002125881461 0.0003303311417 0.000534047044 0.0008377832451 0.001308295854 0.002102599785 0.003515377657 0.005619848921 0.0100571602 0.01873399973 0.03447315557 0.05855531551 0.09048954148]
    [5.319579332e-05 8.641961795e-05 8.923149935e-05 0.0001081761992 0.0001481234112 0.0002119923108 0.0003294160747 0.0005325732793 0.0008355781801 0.00130500504 0.002097228677 0.003506835594 0.005605711495 0.01003066991 0.01869145665 0.0343965358 0.05845924114 0.09037198937]
    [5.298503499e-05 8.617208517e-05 8.899394042e-05 0.0001079190112 0.000147732767 0.0002113981453 0.0003285035422 0.0005311035805 0.0008333789164 0.001301722497 0.002091871275 0.003498314252 0.005591609533 0.01000424904 0.01864900925 0.03432008328 0.05836331946 0.09025458228]
    [5.277511164e-05 8.592526137e-05 8.875701391e-05 0.0001076624346 0.000147343153 0.0002108056449 0.0003275935371 0.0005296379365 0.0008311854389 0.001298448206 0.002086527544 0.003489813579 0.005577542947 0.009977897412 0.01860665733 0.03424379767 0.05826755026 0.09013732004]
    [5.256601998e-05 8.567914452e-05 8.852071814e-05 0.000107406468 0.0001469545665 0.0002102148049 0.0003266860524 0.000528176336 0.0008289977323 0.001295182145 0.00208119745 0.003481333526 0.005563511649 0.009951614846 0.01856440069 0.0341676786 0.0581719333 0.0900202025]
    [5.235739492e-05 8.543309478e-05 8.828430204e-05 0.000107150336 0.0001465658327 0.0002096241247 0.0003257792787 0.0005267141936 0.0008268096709 0.001291908521 0.002075859153 0.003472841256 0.005549511196 0.009925395929 0.01852151257 0.03409124991 0.05807551562 0.08990177266]
    [5.214959783e-05 8.518775161e-05 8.804851731e-05 0.0001068948148 0.0001461781272 0.0002090351041 0.0003248750215 0.0005252560978 0.0008246273822 0.001288643166 0.002070534535 0.003464369666 0.005535545876 0.009899245743 0.01847872259 0.03401498915 0.05797925277 0.08978349081]
    [5.194262543e-05 8.494311297e-05 8.781336228e-05 0.0001066399029 0.0001457914472 0.0002084477383 0.0003239732739 0.0005238020374 0.0008224508511 0.001285386058 0.00206522356 0.003455918706 0.005521615603 0.009873164111 0.01843603054 0.03393889597 0.05788314453 0.0896653568]
    [5.173647444e-05 8.469917685e-05 8.757883526e-05 0.0001063855988 0.00014540579 0.0002078620228 0.0003230740288 0.0005223520011 0.0008202800624 0.001282137178 0.002059926195 0.003447488325 0.005507720288 0.009847150854 0.0183934362 0.03386297001 0.05778719066 0.08954737046]
    [5.153078122e-05 8.445530788e-05 8.734418887e-05 0.0001061311328 0.000145019989 0.0002072764716 0.0003221755419 0.000520901411 0.0008181089764 0.001278881225 0.002054621042 0.003439046112 0.005493858346 0.009821207259 0.0183502886 0.03378675672 0.05769048176 0.08942819952]
    [5.132590578e-05 8.421214103e-05 8.711017112e-05 0.0001058772754 0.0001446352115 0.0002066925697 0.0003212795534 0.0005194548481 0.0008159436343 0.001275633535 0.002049329538 0.003430624536 0.005480031196 0.009795331678 0.01830724128 0.03371071195 0.05759392971 0.08930917928]
    [5.112184485e-05 8.396967429e-05 8.687678035e-05 0.0001056240253 0.000144251455 0.0002061103125 0.0003203860562 0.0005180123014 0.0008137840211 0.001272394087 0.002044051649 0.003422223548 0.005466238751 0.009769523933 0.01826429399 0.03363483534 0.05749753428 0.08919030957]
    [5.09185952e-05 8.372790564e-05 8.664401486e-05 0.0001053713808 0.0001438687165 0.0002055296953 0.0003194950435 0.0005165737596 0.0008116301215 0.00126916286 0.002038787338 0.003413843097 0.005452480924 0.009743783849 0.01822144652 0.03355912653 0.05740129521 0.08907159022]
    [5.072954353e-05 8.35086737e-05 8.643444171e-05 0.0001051468903 0.0001435247764 0.0002050049195 0.0003186913486 0.0005152742505 0.000809694181 0.001266264769 0.002034059935 0.003406362767 0.005440216658 0.009720724414 0.01818295456 0.0334919998 0.05731914387 0.08897406223]
    [5.054119375e-05 8.329001576e-05 8.622537545e-05 0.000104922878 0.0001431816585 0.0002044814834 0.000317889675 0.0005139780096 0.0008077628562 0.001263373292 0.002029343483 0.0033988988 0.005427979903 0.009697719284 0.01814454316 0.033425005 0.0572371065 0.08887663574]
    [5.035354326e-05 8.307193034e-05 8.601681485e-05 0.000104699343 0.0001428393609 0.0002039593837 0.0003170900177 0.0005126850287 0.0008058361363 0.001260488414 0.002024637957 0.003391451159 0.005415770597 0.009674768331 0.01810621215 0.03335814189 0.05715518294 0.08877931065]
    [5.016658947e-05 8.285441592e-05 8.58087587e-05 0.0001044762841 0.0001424978815 0.0002034386169 0.0003162923716 0.0005113952997 0.0008039140103 0.001257610119 0.00201994333 0.00338401981 0.005403588679 0.00965187143 0.01806796137 0.03329141022 0.05707337306 0.08868208687]
    [4.996802994e-05 8.261324877e-05 8.558122865e-05 0.0001042169991 0.0001421184729 0.000202850304 0.000315407524 0.0005100084409 0.0008017541645 0.001254310185 0.002014795816 0.003375664174 0.005389968717 0.009626538165 0.01802051891 0.03322518539 0.05697068436 0.08856636802]
    [4.97702563e-05 8.237278356e-05 8.535430189e-05 0.0001039583575 0.0001417400745 0.0002022636922 0.0003145251515 0.0005086253421 0.0007996001192 0.001251018905 0.002009661406 0.003367329135 0.005376382991 0.009601271069 0.01797319989 0.03315909003 0.05686817479 0.08845079272]
    [4.957326543e-05 8.213301826e-05 8.512797682e-05 0.0001037003577 0.0001413626835 0.0002016787767 0.0003136452471 0.0005072459932 0.0007974518588 0.001247736255 0.002004540067 0.003359014641 0.005362831417 0.009576069972 0.01792600398 0.03309312389 0.05676584407 0.08833536082]
    [4.937705423e-05 8.189395082e-05 8.490225185e-05 0.0001034429982 0.0001409862973 0.0002010955524 0.0003127678038 0.0005058703841 0.0007953093678 0.001244462214 0.001999431766 0.003350720643 0.005349313909 0.009550934702 0.01787893087 0.03302728673 0.0566636919 0.08822007216]
    [4.919471847e-05 8.16769133e-05 8.469939695e-05 0.0001032132997 0.0001406481129 0.0002005670679 0.0003119755596 0.0005046330309 0.0007933803387 0.001241522306 0.001994845557 0.00334330783 0.005337212374 0.009528425259 0.01783671668 0.03296890057 0.05657566547 0.08812579265]
    [4.901305602e-05 8.146045096e-05 8.44970267e-05 0.0001029841111 0.0001403107396 0.000200039972 0.0003111853218 0.0005033987036 0.0007914559867 0.001238589339 0.001990269857 0.003335911389 0.005325138143 0.009505968611 0.01779460126 0.03291061585 0.05648777165 0.08803160896]
    [4.883206438e-05 8.124456227e-05 8.429513995e-05 0.0001027554315 0.0001399741755 0.0001995142613 0.0003103970854 0.0005021673946 0.0007895363003 0.001235663296 0.001985704642 0.003328531285 0.005313091154 0.009483564635 0.01775258437 0.03285243241 0.05640001026 0.08793752099]
    [4.865174107e-05 8.102924571e-05 8.409373554e-05 0.0001025272596 0.0001396384187 0.0001989899319 0.0003096108453 0.0005009390966 0.0007876212683 0.001232744161 0.001981149888 0.00332116748 0.005301071346 0.009461213209 0.0177106658 0.03279435008 0.05631238111 0.08784352867]
    [4.847185312e-05 8.081385334e-05 8.389224383e-05 0.0001022988273 0.0001393025145 0.0001984655752 0.0003088246733 0.0004997117093 0.0007857047862 0.001229824488 0.001976581758 0.003313786772 0.005289031455 0.009438926171 0.01766884005 0.03273515634 0.05622424717 0.08774849772]
    [4.829263029e-05 8.05990335e-05 8.369123489e-05 0.000102070904 0.0001389674183 0.0001979426 0.0003080404972 0.0004984873286 0.0007837929655 0.001226911726 0.001972024151 0.00330642244 0.005277018836 0.009416691382 0.01762711219 0.03267606762 0.05613624702 0.08765356455]
    [4.811407011e-05 8.038478467e-05 8.349070755e-05 0.0001018434885 0.0001386331282 0.0001974210028 0.000307258312 0.000497265947 0.0007818857949 0.001224005858 0.001967477043 0.003299074446 0.005265033428 0.009394508722 0.01758548199 0.03261708376 0.05604838047 0.08755872909]
    [4.793617014e-05 8.017110534e-05 8.329066066e-05 0.0001016165796 0.0001382996421 0.0001969007799 0.0003064781127 0.0004960475573 0.0007799832632 0.001221106868 0.001962940408 0.003291742755 0.00525307517 0.009372378069 0.01754394923 0.03255820457 0.05596064734 0.08746399123]
    [4.776394158e-05 7.996490649e-05 8.309873409e-05 0.0001013992115 0.0001379813649 0.0001964028986 0.0003057324276 0.0004948841905 0.0007781571349 0.001218320302 0.001958565344 0.003284695429 0.005241620062 0.009351389547 0.01750487454 0.03250361799 0.05588304779 0.08738656684]
    [4.759233181e-05 7.975923796e-05 8.290724977e-05 0.0001011823084 0.0001376638201 0.0001959062761 0.0003049885566 0.0004937235514 0.0007763352805 0.001215540091 0.001954200022 0.003277663166 0.005230189867 0.009330447804 0.0174658861 0.03244912139 0.05580555263 0.08730920764]
    [4.742133859e-05 7.955409838e-05 8.271620667e-05 0.0001009658692 0.000137347006 0.0001954109093 0.0003042464952 0.0004925656336 0.0007745176897 0.001212766221 0.001949844419 0.003270645934 0.005218784533 0.009309552739 0.01742698373 0.03239471463 0.05572816174 0.08723191361]
    [4.725095972e-05 7.93494864e-05 8.252560376e-05 0.000100749893 0.000137030921 0.0001949167949 0.000303506239 0.0004914104309 0.0007727043528 0.001209998676 0.001945498515 0.003263643701 0.005207404005 0.009288704247 0.01738816723 0.03234039755 0.05565087498 0.08715468469]
    [4.708352497e-05 7.915126486e-05 8.234101989e-05 0.000100541514 0.0001367216402 0.0001944315741 0.0003027806401 0.0004902830732 0.0007709446122 0.00120733372 0.001941319142 0.003256908206 0.005196370595 0.009268303313 0.01734945328 0.03228338851 0.05556651858 0.08706208103]
    [4.691668351e-05 7.895353848e-05 8.215684886e-05 0.000100333566 0.0001364130575 0.0001939475611 0.0003020567755 0.0004891583012 0.0007691888776 0.001204674629 0.001937148739 0.00325018659 0.005185360502 0.009247946977 0.01731082477 0.03222647827 0.05548228627 0.086969571]
    [4.675043324e-05 7.875630601e-05 8.197308974e-05 0.000100126048 0.0001361051711 0.0001934647529 0.0003013346413 0.0004880361089 0.00076743714 0.001202021392 0.001932987286 0.003243478823 0.005174373677 0.009227635141 0.0172722815 0.03216966669 0.05539817786 0.08687715453]
    [4.658477207e-05 7.855956623e-05 8.178974162e-05 9.991895928e-05 0.0001357979797 0.0001929831465 0.0003006142333 0.0004869164905 0.0007656893902 0.001199373994 0.001928834764 0.003236784877 0.00516341007 0.00920736771 0.01723382329 0.03211295358 0.05531419318 0.08678483152]
    [4.641120902e-05 7.835247396e-05 8.159120482e-05 9.969875225e-05 0.0001354613878 0.0001924714579 0.0002998267204 0.000485714508 0.0007638883433 0.001196475424 0.001924187995 0.003229635066 0.005151556373 0.009185649921 0.01719391813 0.03204655335 0.05523747586 0.08668463464]
    [4.623829261e-05 7.814592759e-05 8.139314994e-05 9.94790305e-05 0.0001351256301 0.000191961126 0.0002990412702 0.0004845154919 0.0007620915313 0.001193583855 0.001919552409 0.003222501022 0.005139729819 0.009163983121 0.01715410457 0.03198028813 0.0551608618 0.08658454788]
    [4.606602043e-05 7.793992568e-05 8.119557579e-05 9.925979297e-05 0.0001347907047 0.000191452147 0.0002982578774 0.0004833194349 0.000760298944 0.00119069927 0.001914927981 0.003215382712 0.005127930345 0.009142367192 0.01711438239 0.03191415767 0.05508435088 0.08648457112]
    [4.589439008e-05 7.77344668e-05 8.099848122e-05 9.904103858e-05 0.0001344566093 0.0001909445175 0.0002974765365 0.0004821263298 0.0007585105717 0.001187821652 0.001910314683 0.003208280101 0.00511615789 0.009120802016 0.01707475139 0.03184816169 0.05500794297 0.08638470426]
    [4.573571969e-05 7.755020006e-05 8.082329944e-05 9.884903985e-05 0.0001341591873 0.000190489331 0.0002967766838 0.0004810652325 0.0007569303268 0.001185264109 0.00190621824 0.003202019697 0.005105740723 0.009101670527 0.01703983305 0.03179076846 0.0549440266 0.08630601179]
    [4.557759785e-05 7.73663701e-05 8.064849653e-05 9.865741331e-05 0.0001338624233 0.0001900352294 0.0002960784774 0.0004800064699 0.0007553533728 0.001182712069 0.001902130573 0.003195771489 0.005095344713 0.009082578983 0.0170049855 0.03173347695 0.05488018232 0.08622738756]
    [4.542002268e-05 7.718297588e-05 8.047407166e-05 9.846615824e-05 0.0001335663156 0.0001895822103 0.0002953819134 0.000478950037 0.0007537797029 0.001180165521 0.001898051663 0.003189535454 0.005084969816 0.009063527302 0.01697020861 0.03167628699 0.05481641005 0.08614883153]
    [4.526299228e-05 7.700001638e-05 8.030002402e-05 9.827527391e-05 0.0001332708629 0.000189130271 0.0002946869879 0.0004778959286 0.0007522093104 0.001177624453 0.001893981492 0.003183311568 0.00507461599 0.009044515401 0.01693550222 0.03161919841 0.05475270973 0.08607034365]
    [4.510631141e-05 7.681708851e-05 8.01257927e-05 9.808416704e-05 0.0001329751741 0.0001886782817 0.0002939918471 0.0004768417035 0.0007506403547 0.001175080986 0.001889911453 0.003177063484 0.005064233192 0.00902546691 0.01690091058 0.0315622172 0.05468740346 0.08599117513]
    [4.495017289e-05 7.66345952e-05 7.995193942e-05 9.789343178e-05 0.0001326801413 0.0001882273724 0.0002932983457 0.0004757898035 0.0007490746702 0.001172543009 0.001885850152 0.003170827643 0.005053871583 0.009006458354 0.016866389 0.03150533699 0.05462217281 0.08591207595]
    [4.479457484e-05 7.645253542e-05 7.977846333e-05 9.770306741e-05 0.0001323857631 0.0001877775407 0.0002926064801 0.0004747402234 0.0007475122503 0.001170010511 0.00188179757 0.003164604023 0.005043531121 0.008987489651 0.01683193732 0.03144855761 0.0545570177 0.08583304607]
    [4.463951539e-05 7.627090814e-05 7.960536364e-05 9.75130732e-05 0.000132092038 0.0001873287838 0.0002919162463 0.0004736929581 0.0007459530881 0.001167483479 0.001877753688 0.003158392599 0.005033211762 0.008968560717 0.01679755542 0.0313918789 0.05449193805 0.08575408543]
    [4.448480109e-05 7.608931372e-05 7.943207573e-05 9.732285812e-05 0.0001317980784 0.000186879979 0.0002912258014 0.0004726455922 0.0007443955306 0.001164954034 0.001873710235 0.003152158464 0.005022864878 0.008949596505 0.01676329601 0.03133532283 0.05442548445 0.08567447582]
    [4.4330623e-05 7.590815164e-05 7.925916502e-05 9.713301405e-05 0.000131504773 0.0001864322493 0.0002905369895 0.0004716005416 0.0007428412241 0.001162430067 0.001869675481 0.003145936616 0.005012539211 0.008930672213 0.01672910588 0.031278867 0.05435910953 0.08559493661]
    [4.417697926e-05 7.572742088e-05 7.90866307e-05 9.69435403e-05 0.0001312121203 0.0001859855922 0.0002898498064 0.0004705578011 0.0007412901618 0.001159911565 0.001865649406 0.003139727028 0.005002234717 0.008911787757 0.01669498489 0.03122251124 0.05429281321 0.08551546773]
    [4.402386801e-05 7.55471204e-05 7.891447194e-05 9.675443612e-05 0.0001309201188 0.000185540005 0.0002891642485 0.0004695173656 0.0007397423369 0.001157398516 0.001861631994 0.003133529679 0.004991951354 0.008892943054 0.0166609329 0.03116625537 0.05422659541 0.08543606914]
    [4.387109755e-05 7.536685402e-05 7.874211987e-05 9.656511262e-05 0.0001306278844 0.0001850943718 0.0002884784836 0.0004684768454 0.0007381962975 0.001154883036 0.001857615336 0.003127310972 0.004981641809 0.008874064321 0.01662701174 0.0311101392 0.05415918699 0.08535604806]
    [4.371885721e-05 7.518701777e-05 7.85701442e-05 9.637615956e-05 0.0001303363023 0.0001846498087 0.0002877943449 0.0004674386306 0.000736653488 0.001152373021 0.001853607337 0.003121104588 0.004971353502 0.008855225487 0.01659315907 0.03105412244 0.05409185994 0.08527609838]
    [4.356714516e-05 7.500761062e-05 7.839854412e-05 9.618757622e-05 0.000130045371 0.0001842063134 0.0002871118284 0.0004664027161 0.0007351139018 0.001149868457 0.001849607978 0.003114910501 0.00496108639 0.008836426467 0.01655937473 0.03099820492 0.05402461418 0.08519622005]
    [4.341595957e-05 7.482863154e-05 7.822731881e-05 9.599936186e-05 0.0001297550891 0.0001837638831 0.0002864309303 0.0004653690969 0.0007335775321 0.001147369334 0.001845617239 0.003108728688 0.00495084043 0.008817667178 0.01652565861 0.03094238647 0.0539574496 0.08511641301]
    [4.326521597e-05 7.464962799e-05 7.805872115e-05 9.580972534e-05 0.0001294690055 0.0001833128283 0.0002857517441 0.0004643031567 0.0007320357156 0.001145004783 0.001841570299 0.003102319555 0.004940741078 0.00879889486 0.01649180721 0.0308884298 0.05388397764 0.08504326695]
    [4.311499576e-05 7.447105263e-05 7.789048685e-05 9.56204634e-05 0.0001291835526 0.0001828628806 0.0002850741683 0.0004632396576 0.0007304971385 0.001142645102 0.001837532225 0.003095923615 0.004930662277 0.008780162331 0.01645802458 0.0308345657 0.05381060285 0.08497018079]
    [4.29652971e-05 7.429290444e-05 7.772261512e-05 9.543157531e-05 0.000128898729 0.0001824140372 0.0002843981988 0.0004621785938 0.000728961794 0.001140290281 0.001833502996 0.003089540842 0.004920603985 0.008761469506 0.01642431057 0.03078079404 0.05373732511 0.08489715448]
    [4.281611821e-05 7.41151824e-05 7.755510518e-05 9.524306033e-05 0.0001286145334 0.0001819662954 0.000283723832 0.0004611199599 0.0007274296753 0.001137940311 0.001829482595 0.003083171206 0.004910566161 0.008742816301 0.01639066504 0.03072711465 0.0536641443 0.08482418797]
    [4.26720796e-05 7.394453146e-05 7.739521106e-05 9.506360777e-05 0.0001283447399 0.0001815396739 0.0002830818337 0.0004601115617 0.0007259707081 0.001135700077 0.001825623786 0.003077084848 0.004900972411 0.008725095452 0.01635909265 0.03067848652 0.05360101948 0.08476727477]
    [4.252852555e-05 7.377427344e-05 7.723564657e-05 9.488449331e-05 0.0001280755124 0.0001811140525 0.0002824412878 0.0004591053681 0.000724514666 0.001133464252 0.001821773109 0.003071010485 0.004891397359 0.008707410364 0.01632758056 0.03062993412 0.05353796679 0.08471039795]
    [4.238545442e-05 7.360440741e-05 7.707641105e-05 9.470571632e-05 0.0001278068496 0.0001806894289 0.0002818021911 0.0004581013745 0.0007230615431 0.001131232826 0.001817930546 0.003064948095 0.004881840968 0.008689760965 0.01629612867 0.03058145734 0.05347498616 0.08465355751]
    [4.224286459e-05 7.34349325e-05 7.691750381e-05 9.452727615e-05 0.0001275387503 0.0001802658008 0.0002811645403 0.0004570995759 0.0007216113336 0.00112900579 0.001814096081 0.003058897654 0.004872303201 0.008672147183 0.01626473687 0.03053305606 0.05341207751 0.08459675342]
    [4.210277855e-05 7.327165587e-05 7.676444192e-05 9.43559412e-05 0.0001272768249 0.0001798500938 0.0002805401799 0.0004561228897 0.0007202134142 0.001126878766 0.001810429026 0.003053126911 0.004863097214 0.008654892211 0.01623336457 0.03048324364 0.0533432252 0.08452469899]
    [4.196315704e-05 7.310874226e-05 7.661168461e-05 9.418491679e-05 0.0001270154374 0.0001794353453 0.0002799172057 0.0004551482899 0.0007188182018 0.001124755746 0.001806769376 0.003047367037 0.004853908578 0.008637671421 0.01620205229 0.0304335112 0.05327445913 0.08445270305]
    [4.182399854e-05 7.294619086e-05 7.645923126e-05 9.401420235e-05 0.0001267545867 0.0001790215532 0.0002792956148 0.000454175772 0.0007174256914 0.001122636725 0.001803117118 0.003041618013 0.004844737262 0.008620484746 0.01617079991 0.03038385862 0.05320577919 0.08438076557]
    [4.168530151e-05 7.278400087e-05 7.630708127e-05 9.384379733e-05 0.0001264942717 0.0001786087153 0.000278675404 0.0004532053317 0.0007160358775 0.001120521693 0.001799472235 0.003035879818 0.004835583233 0.00860333212 0.01613960731 0.03033428578 0.05313718529 0.0843088865]
    [4.155160644e-05 7.262876398e-05 7.616244236e-05 9.368233829e-05 0.0001262481614 0.0001782166615 0.0002780870656 0.0004522843921 0.0007147182984 0.001118515626 0.001795986682 0.003030422614 0.004826872064 0.008587104391 0.01611046874 0.03028973625 0.05307862864 0.0842535029]
    [4.141834015e-05 7.247385817e-05 7.601807759e-05 9.352115703e-05 0.0001260025299 0.0001778254683 0.0002774999691 0.0004513653236 0.0007134031428 0.001116513148 0.001792507873 0.003024975204 0.004818176551 0.008570907137 0.01608138235 0.03024525113 0.0530201347 0.08419815398]
    [4.128550127e-05 7.231928274e-05 7.587398646e-05 9.336025307e-05 0.0001257573763 0.0001774351337 0.0002769141119 0.0004504481223 0.0007120904065 0.001114514253 0.001789035797 0.003019537572 0.004809496664 0.008554740304 0.01605234804 0.03020083032 0.05296170341 0.08414283973]
    [4.115308843e-05 7.216503698e-05 7.573016844e-05 9.319962594e-05 0.0001255126997 0.0001770456558 0.0002763294914 0.0004495327843 0.0007107800848 0.001112518934 0.001785570441 0.003014109699 0.004800832377 0.008538603834 0.01602336573 0.03015647374 0.05290333469 0.08408756013]
    [4.101419269e-05 7.19977857e-05 7.557286516e-05 9.302216713e-05 0.0001252472213 0.0001766275694 0.0002756996348 0.0004485418362 0.0007093450579 0.001110325913 0.001781773765 0.003008135026 0.004791289688 0.008521035902 0.01599202468 0.0301088976 0.05284088539 0.08402714262]
    [4.087576574e-05 7.183092202e-05 7.541588861e-05 9.284504621e-05 0.0001249823044 0.0001762104703 0.0002750712138 0.000447553072 0.0007079129272 0.001108137212 0.001777985154 0.003002172178 0.004781765921 0.008503503961 0.01596074445 0.03006139535 0.05277850773 0.0839667665]
    [4.073780598e-05 7.166444506e-05 7.525923811e-05 9.266826252e-05 0.0001247179478 0.000175794356 0.0002744442249 0.000446566487 0.0007064836869 0.001105952823 0.001774204593 0.002996221132 0.00477226104 0.008486007936 0.01592952489 0.03001396689 0.05271620165 0.08390643175]
    [4.060031183e-05 7.149835391e-05 7.510291299e-05 9.249181542e-05 0.0001244541503 0.0001753792242 0.000273818665 0.0004455820763 0.0007050573312 0.001103772738 0.001770432062 0.002990281865 0.004762775007 0.008468547757 0.01589836591 0.02996661209 0.05265396705 0.08384613834]
    [4.060031183e-05 7.149835391e-05 7.510291299e-05 9.249181542e-05 0.0001244541503 0.0001753792242 0.000273818665 0.0004455820763 0.0007050573312 0.001103772738 0.001770432062 0.002990281865 0.004762775007 0.008468547757 0.01589836591 0.02996661209 0.05265396705 0.08384613834]
    [4.060031183e-05 7.149835391e-05 7.510291299e-05 9.249181542e-05 0.0001244541503 0.0001753792242 0.000273818665 0.0004455820763 0.0007050573312 0.001103772738 0.001770432062 0.002990281865 0.004762775007 0.008468547757 0.01589836591 0.02996661209 0.05265396705 0.08384613834]
    [4.060031183e-05 7.149835391e-05 7.510291299e-05 9.249181542e-05 0.0001244541503 0.0001753792242 0.000273818665 0.0004455820763 0.0007050573312 0.001103772738 0.001770432062 0.002990281865 0.004762775007 0.008468547757 0.01589836591 0.02996661209 0.05265396705 0.08384613834]
  ]
end

to-report forecast-mortality-low
  report [
    [5.886955676e-05 9.314171168e-05 9.545425956e-05 0.0001150832963 0.0001583748603 0.0002278917493 0.0003543337652 0.0005716542819 0.0008932685139 0.001393752573 0.002240029142 0.003736110762 0.005985281305 0.01067948435 0.0199294548 0.03630847191 0.06100216685 0.09338057923]
    [5.860124013e-05 9.281572997e-05 9.515104836e-05 0.0001147409848 0.0001578736712 0.0002271168185 0.0003531165875 0.0005697501346 0.0008904569962 0.001389390727 0.002233040017 0.003724766149 0.005966574003 0.010648756 0.01986759828 0.03621439839 0.06087170377 0.09322112317]
    [5.833414641e-05 9.249088908e-05 9.484880027e-05 0.0001143996914 0.000157374068 0.0002263445226 0.0003519035903 0.0005678523282 0.0008876543238 0.001385042522 0.002226072675 0.003713455921 0.005947924996 0.0106181156 0.01980593179 0.03612056402 0.06074151059 0.09306192519]
    [5.806827001e-05 9.216718504e-05 9.454751222e-05 0.0001140594132 0.0001568760458 0.0002255748526 0.0003506947592 0.0005659608414 0.0008848604687 0.001380707915 0.002219127048 0.003702179972 0.005929334105 0.01058756288 0.01974445478 0.03602696821 0.06061158679 0.09290298493]
    [5.780360539e-05 9.184461387e-05 9.424718118e-05 0.000113720147 0.0001563795994 0.0002248077994 0.0003494900797 0.0005640756533 0.0008820754032 0.001376386865 0.002212203068 0.003690938199 0.005910801148 0.01055709761 0.01968316666 0.03593361037 0.06048193185 0.09274430202]
    [5.753960842e-05 9.152214367e-05 9.394690502e-05 0.0001133807108 0.0001558832425 0.0002240414495 0.0003482854805 0.0005621907265 0.0008792863236 0.001372061861 0.002205273896 0.003679711133 0.005892302948 0.01052628243 0.01962169836 0.03583972601 0.06035030758 0.09258120474]
    [5.727681712e-05 9.120080562e-05 9.364758551e-05 0.0001130422876 0.000155388461 0.0002232777117 0.0003470850325 0.0005603120966 0.000876506059 0.001367750439 0.002198366403 0.003668518156 0.005873862467 0.01049555672 0.01956042009 0.03574608236 0.06021896047 0.09241837944]
    [5.701522599e-05 9.088059575e-05 9.33492196e-05 0.0001127048745 0.0001548952498 0.0002225165771 0.0003458887214 0.0005584397426 0.0008737345817 0.001363452555 0.002191480523 0.003657359162 0.005855479528 0.01046492021 0.01949933128 0.03565267884 0.06008789 0.0922558257]
    [5.675482955e-05 9.056151011e-05 9.305180425e-05 0.0001123684685 0.0001544036039 0.0002217580369 0.0003446965329 0.0005565736436 0.0008709718638 0.001359168167 0.002184616188 0.00364623405 0.005837153951 0.01043437267 0.01943843137 0.03555951485 0.05995709561 0.09209354315]
    [5.651051183e-05 9.026698654e-05 9.277965747e-05 0.0001120622859 0.00015395415 0.0002210607395 0.0003435984145 0.0005548592552 0.0008684411193 0.001355246306 0.002178334074 0.003636105757 0.005820439466 0.01040633619 0.01938260486 0.03547540714 0.05984042999 0.09195148087]
    [5.626724583e-05 8.997342077e-05 9.250830659e-05 0.0001117569376 0.0001535060043 0.0002203656344 0.0003425037938 0.0005531501461 0.0008659177251 0.001351335753 0.002172070005 0.003626005545 0.005803772702 0.01037837464 0.0193269371 0.0353914947 0.05972398409 0.09180962648]
    [5.6025027e-05 8.968080969e-05 9.223774929e-05 0.0001114524212 0.0001530591631 0.0002196727149 0.0003414126597 0.0005514463001 0.0008634016599 0.001347436477 0.00216582393 0.003615933339 0.005787153524 0.01035048783 0.01927142765 0.03530777709 0.05960775753 0.09166797971]
    [5.578385084e-05 8.93891502e-05 9.196798324e-05 0.0001111487345 0.0001526136224 0.0002189819739 0.0003403250011 0.0005497477009 0.0008608929023 0.001343548445 0.002159595797 0.00360588906 0.005770581797 0.01032267556 0.01921607606 0.03522425387 0.05949174993 0.09152654028]
    [5.552806078e-05 8.907332824e-05 9.167325311e-05 0.0001108147132 0.0001521264032 0.0002182319675 0.000339144171 0.0005478991742 0.0008581468086 0.001339293391 0.002152780091 0.003594888343 0.005752489926 0.01029179373 0.01915537365 0.03513077287 0.05935842258 0.09135846871]
    [5.527344358e-05 8.875862205e-05 9.137946745e-05 0.0001104816957 0.0001516407393 0.0002174845295 0.0003379674373 0.0005460568616 0.0008554094707 0.001335051803 0.002145985872 0.003583921126 0.005734454612 0.0102610038 0.01909486113 0.03503753543 0.05922538454 0.09119069004]
    [5.501999386e-05 8.844502772e-05 9.108662325e-05 0.0001101496788 0.0001511566257 0.0002167396513 0.0003367947858 0.000544220742 0.0008526808607 0.00133082364 0.002139213073 0.003572987307 0.00571647568 0.0102303055 0.01903453791 0.03494454093 0.0590926352 0.09102320381]
    [5.476770627e-05 8.813254129e-05 9.079471749e-05 0.0001098186597 0.0001506740576 0.000215997324 0.0003356262025 0.0005423907947 0.0008499609508 0.001326608859 0.002132461626 0.003562086786 0.005698552955 0.01019969858 0.01897440341 0.03485178877 0.058960174 0.09085600958]
    [5.452191891e-05 8.782844036e-05 9.051182498e-05 0.0001094979575 0.0001502082053 0.0002152801171 0.0003344953104 0.0005406197437 0.0008473213705 0.00132251261 0.002125895417 0.003551534132 0.005681254164 0.01017004922 0.01891679072 0.03476449667 0.05883802511 0.09070629585]
    [5.427723456e-05 8.752538868e-05 9.022981386e-05 0.0001091781917 0.0001497437931 0.0002145652914 0.0003333682282 0.0005388544741 0.0008446899841 0.001318429 0.002119349405 0.003541012685 0.005664007736 0.0101404856 0.01885935127 0.03467741925 0.0587161213 0.09055681634]
    [5.403364828e-05 8.722338263e-05 8.994868137e-05 0.0001088593597 0.0001492808168 0.0002138528391 0.0003322449431 0.000537094967 0.0008420667661 0.001314357992 0.002112823527 0.003530522353 0.005646813514 0.01011100748 0.01880208456 0.03459055601 0.05859446212 0.09040757073]
    [5.379115514e-05 8.69224186e-05 8.966842477e-05 0.0001085414588 0.0001488192717 0.0002131427521 0.0003311254423 0.0005353412037 0.0008394516912 0.001310299546 0.002106317723 0.003520063043 0.00562967134 0.01008161462 0.01874499008 0.03450390644 0.05847304711 0.09025855869]
    [5.355216349e-05 8.663386038e-05 8.938839233e-05 0.0001082335753 0.0001483554854 0.000212442684 0.0003300484685 0.0005336079917 0.0008368514485 0.001306417605 0.002100001157 0.00350993998 0.005612893301 0.0100501662 0.01869400185 0.03440897161 0.05834527743 0.09009022343]
    [5.331423363e-05 8.634626005e-05 8.91092344e-05 0.000107926565 0.0001478931444 0.0002117449151 0.0003289749969 0.0005318803898 0.0008342592568 0.001302547158 0.002093703514 0.003499845978 0.005596165124 0.01001881538 0.018643151 0.03431429332 0.05821777821 0.08992218636]
    [5.307736087e-05 8.605961444e-05 8.883094822e-05 0.0001076204256 0.0001474322441 0.0002110494378 0.0003279050161 0.0005301583796 0.0008316750913 0.001298688171 0.002087424736 0.003489780953 0.005579486663 0.009987561868 0.01859243715 0.0342198709 0.05809054894 0.08975444702]
    [5.284154049e-05 8.577392036e-05 8.855353109e-05 0.0001073151545 0.00014697278 0.0002103562445 0.0003268385149 0.000528441943 0.000829098927 0.001294840608 0.002081164769 0.003479744824 0.00556285777 0.009956405358 0.01854185996 0.03412570368 0.05796358907 0.08958700493]
    [5.261195279e-05 8.549645016e-05 8.828480028e-05 0.0001070200198 0.0001465294896 0.000209687134 0.0003258097311 0.0005267825129 0.0008266044884 0.001291104686 0.002075082877 0.003470019816 0.005546827932 0.009926487886 0.01849313501 0.03403697629 0.05784720007 0.08943754326]
    [5.238336259e-05 8.521987751e-05 8.801688494e-05 0.0001067256966 0.0001460875361 0.0002090201516 0.0003247841851 0.0005251282924 0.0008241175516 0.001287379536 0.002069018741 0.00346032194 0.005530844157 0.009896659862 0.0184445369 0.03394847552 0.05773103754 0.08928831852]
    [5.215576555e-05 8.494419951e-05 8.77497826e-05 0.0001064321829 0.0001456469155 0.0002083552905 0.0003237618667 0.0005234792651 0.0008216380939 0.001283665126 0.002062972308 0.00345065112 0.005514906313 0.009866921021 0.0183960653 0.03386020081 0.05761510107 0.08913933038]
    [5.192915735e-05 8.466941326e-05 8.748349079e-05 0.0001061394763 0.0001452076238 0.0002076925441 0.0003227427657 0.0005218354149 0.0008191660929 0.001279961427 0.002056943526 0.003441007281 0.005499014269 0.009837271099 0.01834771988 0.0337721516 0.05749939026 0.08899057852]
    [5.170305783e-05 8.439472147e-05 8.721709203e-05 0.0001058466035 0.0001447681938 0.0002070300141 0.0003217244908 0.0005201910653 0.0008166938304 0.001276250162 0.002050906765 0.003431351406 0.00548315496 0.009807689118 0.01829870854 0.03368375699 0.05738274796 0.08884019783]
    [5.147794271e-05 8.412092082e-05 8.695150445e-05 0.0001055545388 0.0001443300936 0.0002063695973 0.0003207094282 0.000518551896 0.0008142290262 0.001272549651 0.002044887702 0.00342172258 0.005467341264 0.009778195655 0.0182498269 0.0335955897 0.05726633503 0.08869005871]
    [5.125380772e-05 8.384800842e-05 8.668672559e-05 0.00010526328 0.0001438933191 0.000205711287 0.0003196975676 0.0005169178904 0.0008117716578 0.001268859863 0.002038886286 0.003412120727 0.005451573051 0.009748790446 0.01820107462 0.03350764916 0.05715015104 0.0885401608]
    [5.103064859e-05 8.357598139e-05 8.642275297e-05 0.0001049728248 0.0001434578662 0.0002050550764 0.0003186888991 0.0005152890325 0.0008093217028 0.001265180766 0.002032902465 0.003402545773 0.00543585019 0.009719473231 0.01815245137 0.03341993481 0.05703419556 0.08839050377]
    [5.080798633e-05 8.330404651e-05 8.615867229e-05 0.0001046822046 0.0001430222749 0.0002043990817 0.0003176810986 0.0005136596478 0.0008068715248 0.001261494585 0.002026911052 0.003392959116 0.005420162499 0.009690229886 0.01810324518 0.03333189877 0.05691735926 0.08823936866]
    [5.058629559e-05 8.30329964e-05 8.589539853e-05 0.0001043923889 0.0001425880062 0.0002037451853 0.0003166764846 0.000512035414 0.0008044287615 0.001257819137 0.002020937279 0.003383399423 0.005404519959 0.009661074096 0.01805417115 0.03324409063 0.05680075501 0.08808847929]
    [5.036557213e-05 8.276282819e-05 8.563292921e-05 0.0001041033756 0.0001421550559 0.0002030933805 0.000315675047 0.0005104163149 0.0008019933906 0.00125415439 0.002014981094 0.003373866619 0.005388922441 0.009632005603 0.01800522892 0.03315650981 0.05668438241 0.08793783532]
    [5.014581173e-05 8.249353899e-05 8.537126188e-05 0.0001038151624 0.0001417234202 0.0002024436608 0.0003146767758 0.0005088023343 0.0007995653897 0.001250500315 0.002009042446 0.003364360629 0.005373369816 0.009603024147 0.01795641815 0.03306915575 0.056568241 0.08778743637]
    [4.993202047e-05 8.223216254e-05 8.511797698e-05 0.0001035367953 0.0001413074678 0.0002018171981 0.0003137150654 0.0005072436734 0.0007972170069 0.001246955392 0.002003276417 0.003355154071 0.005358398965 0.009575246995 0.01790955955 0.032987094 0.05646241077 0.08765506923]
    [4.971914066e-05 8.197161422e-05 8.48654435e-05 0.0001032591746 0.0001408927362 0.0002011926739 0.0003127562937 0.0005056897861 0.0007948755188 0.001243420512 0.001997526919 0.003345972665 0.005343469713 0.009547549802 0.01786282211 0.0329052324 0.05635677256 0.08752289195]
    [4.950716841e-05 8.171189139e-05 8.461365923e-05 0.0001029822982 0.0001404792217 0.000200570082 0.0003118004517 0.0005041406578 0.000792540905 0.001239895647 0.001991793907 0.003336816341 0.005328581944 0.00951993234 0.01781620552 0.03282357048 0.05625132605 0.08739090429]
    [4.929609987e-05 8.145299145e-05 8.436262194e-05 0.0001027061642 0.0001400669207 0.0001999494166 0.0003108475305 0.0005025962739 0.0007902131455 0.001236380767 0.001986077332 0.003327685032 0.005313735544 0.009492394382 0.01776970949 0.03274210777 0.05614607091 0.08725910601]
    [4.908174767e-05 8.118497291e-05 8.410698488e-05 0.00010241175 0.0001396397362 0.0001992928981 0.0003098579391 0.0005010401262 0.0007877847013 0.001232665018 0.001980272214 0.003318226363 0.005298359124 0.009463895644 0.01771616149 0.03266505758 0.05602281677 0.08711227283]
    [4.88683275e-05 8.091783625e-05 8.385212241e-05 0.0001021181796 0.0001392138545 0.0001986385349 0.0003088714975 0.0004994887955 0.0007853637172 0.001228960429 0.001974484046 0.003308794536 0.005283027082 0.009435482059 0.01766277339 0.03258818563 0.05589982511 0.08696567478]
    [4.865583532e-05 8.065157855e-05 8.359803221e-05 0.0001018254508 0.0001387892715 0.0001979863202 0.0003078881958 0.0004979422668 0.0007829501702 0.001225266967 0.00196871278 0.003299389473 0.005267739288 0.009407153375 0.01760954473 0.03251149153 0.05577709542 0.08681931153]
    [4.844426709e-05 8.038619693e-05 8.334471192e-05 0.000101533561 0.0001383659834 0.0001973362467 0.000306908024 0.0004964005254 0.0007805440375 0.001221584598 0.001962958367 0.003290011099 0.005252495617 0.009378909341 0.01755647505 0.03243497489 0.05565462716 0.08667318274]
    [4.824134e-05 8.013530608e-05 8.310607219e-05 0.0001012595877 0.0001379655824 0.000196718612 0.0003059786684 0.0004949431547 0.0007782739132 0.001218124223 0.001957552516 0.003281214301 0.005238146033 0.009352221048 0.01750591893 0.03236053426 0.05553561044 0.08652949045]
    [4.803926292e-05 7.988519825e-05 8.286811573e-05 0.0001009863537 0.00013756634 0.0001961029102 0.0003050521267 0.0004934900617 0.0007760103886 0.001214673644 0.001952161538 0.003272440985 0.005223835548 0.009325608341 0.0174555071 0.0322862616 0.05541684069 0.08638602495]
    [4.78380323e-05 7.9635871e-05 8.263084058e-05 0.0001007138569 0.0001371682529 0.0001954891353 0.0003041283902 0.0004920412337 0.0007737534447 0.001211232833 0.001946785391 0.003263691089 0.005209564056 0.009299071007 0.01740523915 0.03221215657 0.05529831744 0.08624278592]
    [4.763764459e-05 7.938732188e-05 8.239424479e-05 0.0001004420954 0.0001367713176 0.0001948772812 0.0003032074504 0.0004905966582 0.0007715030624 0.001207801764 0.001941424036 0.00325496455 0.005195331452 0.009272608835 0.01735511467 0.03213821878 0.05518004021 0.08609977303]
    [4.74350039e-05 7.913194068e-05 8.215121358e-05 0.0001001618179 0.0001363668433 0.0001942557723 0.0003022711417 0.0004891248746 0.0007691930407 0.001204262817 0.001935864791 0.003245929291 0.0051807003 0.0092458244 0.01730507698 0.03206502782 0.0550679848 0.08597062954]
    [4.723322519e-05 7.887738097e-05 8.19088992e-05 9.988232247e-05 0.000135963565 0.0001936362453 0.0003013377239 0.0004876575051 0.0007668899331 0.001200734233 0.001930321449 0.003236919072 0.005166110245 0.009219116974 0.01725518229 0.03199200077 0.05495615025 0.08584167053]
    [4.703230477e-05 7.862364014e-05 8.166729952e-05 9.960360693e-05 0.0001355614793 0.000193018694 0.000300407188 0.0004861945367 0.0007645937187 0.001197215982 0.001924793965 0.003227933823 0.005151561173 0.009192486336 0.01720543019 0.03191913728 0.05484453617 0.08571289575]
    [4.683223902e-05 7.837071552e-05 8.142641243e-05 9.932566908e-05 0.0001351605826 0.000192403112 0.0002994795252 0.0004847359562 0.000762304377 0.001193708034 0.001919282294 0.003218973476 0.005137052968 0.009165932267 0.01715582028 0.031846437 0.05473314215 0.08558430498]
    [4.664054753e-05 7.813194838e-05 8.119991596e-05 9.906532481e-05 0.0001347821242 0.0001918192673 0.0002986016261 0.0004833602299 0.0007601482929 0.001190418053 0.001914114226 0.003210585513 0.005123423142 0.009140913583 0.0171086971 0.03177612245 0.05462523902 0.08545832915]
    [4.644964065e-05 7.789390865e-05 8.097404948e-05 9.880566289e-05 0.0001344047255 0.0001912371941 0.0002977263 0.0004819884071 0.0007579983046 0.001187137135 0.001908960061 0.003202219373 0.005109829386 0.009115962874 0.01706170222 0.0317059606 0.05451754242 0.08533252997]
    [4.625951516e-05 7.765659411e-05 8.074881124e-05 9.854668155e-05 0.0001340283834 0.000190656887 0.0002968535396 0.0004806204768 0.0007558543951 0.001183865255 0.001903819762 0.003193874997 0.005096271606 0.009091079957 0.01701483531 0.03163595112 0.05441005199 0.08520690722]
    [4.607016787e-05 7.742000255e-05 8.052419951e-05 9.828837899e-05 0.0001336530951 0.0001900783407 0.0002959833371 0.0004792564278 0.0007537165471 0.001180602386 0.00189869329 0.003185552331 0.005082749705 0.009066264648 0.01696809603 0.03156609369 0.05430276734 0.08508146068]
    [4.586839092e-05 7.716184839e-05 8.027710135e-05 9.800247998e-05 0.000133240194 0.0001894464219 0.0002950302558 0.0004777594561 0.000751367412 0.001177012393 0.001893031041 0.003176334573 0.005067802558 0.009039010553 0.01691676944 0.03148659003 0.05418006461 0.08493205411]
    [4.566749769e-05 7.6904555e-05 8.003076141e-05 9.771741255e-05 0.0001328285684 0.0001888166037 0.000294080243 0.0004762671591 0.0007490255957 0.001173433311 0.001887385662 0.003167143445 0.005052899255 0.009011838013 0.01686559678 0.03140728335 0.05405763114 0.08478289757]
    [4.546748431e-05 7.664811951e-05 7.978517737e-05 9.743317428e-05 0.0001324182145 0.0001881888792 0.0002931332888 0.0004747795222 0.0007466910755 0.001169865105 0.001881757102 0.003157978871 0.005038039668 0.008984746787 0.01681457758 0.03132817317 0.05393546637 0.08463399068]
    [4.526834692e-05 7.639253906e-05 7.954034689e-05 9.714976275e-05 0.0001320091281 0.0001875632413 0.0002921893835 0.0004732965309 0.0007443638288 0.001166307743 0.001876145312 0.003148840773 0.00502322367 0.008957736633 0.0167637114 0.03124925903 0.05381356976 0.08448533307]
    [4.508168164e-05 7.616186965e-05 7.931668588e-05 9.689790277e-05 0.0001316294464 0.0001869913291 0.0002913081066 0.0004719439363 0.0007423247303 0.001163036256 0.001870906432 0.003140697963 0.005009792328 0.008933201197 0.01671841031 0.03117225666 0.05371876725 0.08435440223]
    [4.489578607e-05 7.593189673e-05 7.909365377e-05 9.66466957e-05 0.0001312508567 0.0001864211605 0.0002904294875 0.0004705952063 0.0007402912157 0.00115977394 0.001865682166 0.003132576177 0.004996396808 0.008908732661 0.01667323059 0.03109544096 0.05362412697 0.08422366482]
    [4.471065703e-05 7.570261819e-05 7.887124877e-05 9.639613985e-05 0.0001308733558 0.0001858527302 0.0002895535179 0.0004692503298 0.0007382632696 0.001156520769 0.001860472475 0.00312447536 0.004983037016 0.008884330845 0.01662817194 0.03101881151 0.05352964868 0.0840931206]
    [4.452629135e-05 7.547403194e-05 7.864946914e-05 9.614623353e-05 0.0001304969406 0.0001852860331 0.00028868019 0.0004679092958 0.0007362408769 0.001153276718 0.001855277318 0.00311639546 0.004969712858 0.008859995569 0.01658323402 0.03094236788 0.05343533209 0.0839627693]
    [4.434234309e-05 7.5245516e-05 7.842753016e-05 9.589609374e-05 0.000130120292 0.0001847193366 0.0002878067186 0.0004665682783 0.0007342199439 0.001150030455 0.001850082543 0.003108289965 0.004956358952 0.008835623781 0.01653840904 0.03086600731 0.05333885656 0.08383143222]
    [4.415915475e-05 7.501769192e-05 7.820621745e-05 9.564660469e-05 0.0001297447304 0.0001841543731 0.0002869358897 0.0004652311031 0.0007322045562 0.001146793324 0.0018449023 0.003100205519 0.004943040841 0.008811318736 0.01649370421 0.03078983217 0.05324255026 0.08370029107]
    [4.397672318e-05 7.47905576e-05 7.798552922e-05 9.53977647e-05 0.0001293702527 0.0001835911374 0.0002860676953 0.0004638977594 0.0007301946987 0.0011435653 0.001839736549 0.003092142068 0.004929758427 0.008787080252 0.0164491192 0.03071384204 0.05314641292 0.08356934556]
    [4.379504526e-05 7.456411097e-05 7.776546373e-05 9.514957208e-05 0.0001289968557 0.0001830296242 0.0002852021274 0.0004625682361 0.000728190356 0.001140346357 0.001834585248 0.003084099557 0.004916511616 0.008762908149 0.0164046537 0.03063803647 0.05305044427 0.08343859546]
    [4.361871523e-05 7.434490715e-05 7.755304072e-05 9.491055642e-05 0.0001286379632 0.0001824895221 0.0002843693409 0.0004612902121 0.0007262620333 0.001137233213 0.001829600418 0.003076318363 0.004903731639 0.008739716302 0.01636255246 0.0305674252 0.05296310822 0.0833254708]
    [4.344309514e-05 7.412634773e-05 7.734119795e-05 9.467214115e-05 0.0001282800692 0.0001819510136 0.0002835389857 0.0004600157183 0.0007243388151 0.001134128562 0.001824629121 0.00306855677 0.0048909848 0.008716585564 0.01632055837 0.03049697409 0.05287591189 0.08321249245]
    [4.326818213e-05 7.39084308e-05 7.712993382e-05 9.443432474e-05 0.0001279231708 0.000181414094 0.0002827110549 0.000458744745 0.000722420688 0.001131032382 0.001819671318 0.00306081473 0.004878271015 0.008693515776 0.01627867116 0.03042668279 0.05278885509 0.08309966024]
    [4.309397334e-05 7.369115448e-05 7.691924675e-05 9.41971057e-05 0.0001275672652 0.0001808787588 0.0002818855412 0.0004574772824 0.0007205076385 0.00112794465 0.001814726975 0.003053092194 0.004865590197 0.008670506778 0.01623689057 0.03035655096 0.0527019376 0.082986974]
    [4.291528778e-05 7.346682412e-05 7.670063253e-05 9.395031352e-05 0.0001271965166 0.000180322198 0.0002810272401 0.0004561587249 0.000718522435 0.001124747498 0.00180961882 0.003045063335 0.004852389793 0.008646452208 0.01619300077 0.03028145735 0.05260299918 0.08285488943]
    [4.273734311e-05 7.324317664e-05 7.648263961e-05 9.370416789e-05 0.0001268268454 0.0001797673497 0.0002801715521 0.0004548439669 0.0007165426993 0.001121559403 0.00180452503 0.003037055558 0.004839225116 0.008622464083 0.01614922863 0.0302065466 0.05250424131 0.08272300546]
    [4.256013626e-05 7.302020997e-05 7.626526623e-05 9.345866712e-05 0.0001264582486 0.0001792142084 0.0002793184691 0.0004535329975 0.0007145684164 0.00111838034 0.001799445566 0.003029068808 0.004826096067 0.00859854222 0.01610557384 0.03013181827 0.05240566368 0.08259132184]
    [4.238366417e-05 7.279792202e-05 7.604851063e-05 9.321380953e-05 0.0001260907229 0.000178662769 0.0002784679833 0.0004522258058 0.0007125995714 0.001115210283 0.001794380387 0.003021103029 0.004813002553 0.008574686437 0.0160620361 0.03005727193 0.05230726597 0.08245983827]
    [4.221477206e-05 7.258910686e-05 7.584531905e-05 9.29856613e-05 0.0001257442208 0.0001781410348 0.0002776640181 0.0004509961681 0.0007107601635 0.00111224397 0.001789654368 0.003013679929 0.004800745814 0.008552212584 0.0160209508 0.02998628156 0.0522117217 0.08233150275]
    [4.204655295e-05 7.238089065e-05 7.564267035e-05 9.275807145e-05 0.0001253986708 0.0001776208241 0.0002768623736 0.0004497698733 0.000708925502 0.001109285542 0.001784940785 0.00300627504 0.004788520213 0.00852979738 0.01597996974 0.02991545626 0.05211634711 0.08220335788]
    [4.187900415e-05 7.217327168e-05 7.544056308e-05 9.253103863e-05 0.0001250540704 0.0001771021324 0.0002760630432 0.000448546912 0.0007070955745 0.001106334979 0.001780239606 0.002998888319 0.004776325671 0.008507440674 0.01593909266 0.02984479566 0.05202114192 0.08207540342]
    [4.171212299e-05 7.196624821e-05 7.523899579e-05 9.230456146e-05 0.0001247104168 0.0001765849552 0.0002752660203 0.0004473272754 0.0007052703689 0.00110339226 0.001775550798 0.00299151972 0.004764162109 0.008485142314 0.01589831929 0.02977429939 0.05192610584 0.0819476391]
    [4.153862173e-05 7.174593591e-05 7.502648671e-05 9.205979707e-05 0.0001243500431 0.0001760292197 0.0002744245207 0.0004459973435 0.0007033131494 0.001100380726 0.001770470481 0.002983364031 0.004751292166 0.008461431342 0.01585511415 0.02970236357 0.05181990163 0.08182355408]
    [4.136584213e-05 7.152629802e-05 7.481457783e-05 9.181568169e-05 0.0001239907107 0.0001754752329 0.0002735855932 0.0004446713647 0.0007013613595 0.001097377408 0.001765404687 0.002975230544 0.004738456906 0.008437786347 0.01581202546 0.02963059888 0.05171390866 0.08169964848]
    [4.119378119e-05 7.13073325e-05 7.460326746e-05 9.157221361e-05 0.0001236324166 0.0001749229895 0.00027274923 0.0004433493272 0.0006994149842 0.001094382282 0.001760353375 0.002967119197 0.004725656238 0.008414207145 0.01576905294 0.02955900493 0.05160812655 0.08157592204]
    [4.102243593e-05 7.108903727e-05 7.43925539e-05 9.13293911e-05 0.0001232751578 0.0001743724839 0.0002719154233 0.0004420312194 0.0006974740084 0.001091395327 0.001755316503 0.002959029932 0.004712890068 0.008390693556 0.01572619627 0.02948758132 0.05150255488 0.08145237456]
    [4.085617111e-05 7.087767276e-05 7.418928999e-05 9.109538723e-05 0.0001229319731 0.0001738426391 0.0002711133105 0.000440762249 0.000695604514 0.001088515629 0.001750437513 0.002951217493 0.004700557584 0.008368093678 0.01568537758 0.02942117497 0.05140705249 0.08134486107]
    [4.069058016e-05 7.066693666e-05 7.398658145e-05 9.086198289e-05 0.0001225897438 0.0001733144042 0.0002703135636 0.0004394969207 0.0006937400288 0.001085643524 0.001745572072 0.002943425651 0.004688257295 0.008345554416 0.015644664 0.0293549159 0.05131172236 0.08123748314]
    [4.052566034e-05 7.045682711e-05 7.378442674e-05 9.062917656e-05 0.0001222484672 0.0001727877743 0.0002695161756 0.000438235224 0.0006918805395 0.001082778994 0.001740720143 0.00293565435 0.004675989117 0.008323075607 0.01560405526 0.02928880378 0.05121656419 0.08113024059]
    [4.036140893e-05 7.024734224e-05 7.358282437e-05 9.039696669e-05 0.0001219081406 0.0001722627444 0.0002687211393 0.0004369771487 0.0006900260325 0.001079922018 0.001735881688 0.002927903537 0.004663752967 0.008300657092 0.01556355108 0.02922283831 0.05112157771 0.0810231333]
    [4.020440287e-05 7.005092834e-05 7.339456063e-05 9.018097281e-05 0.0001215883027 0.0001717664543 0.000267971321 0.0004357939582 0.0006882955743 0.001077269146 0.001731370237 0.002920705976 0.004652321956 0.008279569169 0.01552521795 0.02916037233 0.0510307045 0.08091826283]
    [4.004800756e-05 6.985506359e-05 7.320677856e-05 8.996549501e-05 0.0001212693039 0.000171271594 0.0002672235947 0.0004346139708 0.0006865694543 0.001074622787 0.001726870501 0.002913526083 0.004640918898 0.008258534597 0.01548697848 0.02909803786 0.05093998846 0.08081352204]
    [3.989222061e-05 6.965974647e-05 7.301947691e-05 8.975053204e-05 0.000120951142 0.0001707781592 0.0002664779545 0.0004334371776 0.0006848476616 0.001071982925 0.00172238245 0.002906363815 0.004629543724 0.008237553242 0.01544883246 0.02903583463 0.05084942932 0.0807089108]
    [3.973703966e-05 6.946497545e-05 7.283265446e-05 8.953608268e-05 0.0001206338147 0.0001702861458 0.0002657343946 0.0004322635702 0.0006831301854 0.001069349545 0.001717906053 0.002899219127 0.004618196367 0.00821662497 0.01541077966 0.02897376239 0.05075902684 0.08060442895]
    [3.957760124e-05 6.92634874e-05 7.263840632e-05 8.931228402e-05 0.0001203022093 0.0001697735888 0.000264959391 0.0004310405438 0.0006813417794 0.001066616889 0.001713269811 0.002891808286 0.004606350166 0.008194701104 0.01537053911 0.02890701907 0.05065852963 0.08048032057]
    [3.941880252e-05 6.906258377e-05 7.244467622e-05 8.908904473e-05 0.0001199715153 0.0001692625744 0.0002641866474 0.0004298209771 0.0006795580538 0.001063891212 0.00170864607 0.00288441636 0.004594534283 0.008172835495 0.01533040282 0.02884042721 0.05055822604 0.08035639481]
    [3.926064095e-05 6.886226285e-05 7.22514628e-05 8.886636341e-05 0.0001196417303 0.000168753098 0.0002634161571 0.0004286048602 0.0006777789963 0.001061172497 0.001704034798 0.002877043302 0.004582748638 0.008151027988 0.01529037052 0.02877398648 0.05045811573 0.08023265144]
    [3.910311396e-05 6.866252295e-05 7.205876467e-05 8.864423866e-05 0.0001193128518 0.0001682451549 0.0002626479137 0.0004273921834 0.0006760045948 0.001058460726 0.001699435959 0.002869689064 0.004570993156 0.008129278432 0.01525044195 0.02870769653 0.05035819835 0.08010909021]
    [3.89437701e-05 6.845668206e-05 7.186008836e-05 8.841443404e-05 0.0001189773529 0.0001677291575 0.000261866008 0.0004261532758 0.0006741772814 0.001055656064 0.001694666875 0.002862063288 0.004558831012 0.00810705099 0.01521023901 0.02864293962 0.05026405557 0.07999793867]
    [3.878507555e-05 6.825145824e-05 7.166195981e-05 8.818522515e-05 0.0001186427972 0.0001672147424 0.0002610864297 0.0004249179588 0.0006723549059 0.001052858829 0.001689911162 0.002854457747 0.004546701155 0.008084884074 0.01517014124 0.02857832664 0.0501700841 0.07988693457]
    [3.862702766e-05 6.804684962e-05 7.146437751e-05 8.795661044e-05 0.0001183091823 0.0001667019049 0.000260309172 0.0004236862218 0.0006705374548 0.001050069003 0.001685168783 0.002846872388 0.004534603497 0.008062777523 0.01513014835 0.02851385726 0.05007628364 0.07977607772]
    [3.84696238e-05 6.784285438e-05 7.126733995e-05 8.772858838e-05 0.0001179765055 0.0001661906401 0.0002595342279 0.0004224580547 0.0006687249148 0.001047286566 0.001680439702 0.002839307158 0.004522537956 0.008040731172 0.0150902601 0.02844953117 0.04998265391 0.07966536796]
    [3.84696238e-05 6.784285438e-05 7.126733995e-05 8.772858838e-05 0.0001179765055 0.0001661906401 0.0002595342279 0.0004224580547 0.0006687249148 0.001047286566 0.001680439702 0.002839307158 0.004522537956 0.008040731172 0.0150902601 0.02844953117 0.04998265391 0.07966536796]
    [3.84696238e-05 6.784285438e-05 7.126733995e-05 8.772858838e-05 0.0001179765055 0.0001661906401 0.0002595342279 0.0004224580547 0.0006687249148 0.001047286566 0.001680439702 0.002839307158 0.004522537956 0.008040731172 0.0150902601 0.02844953117 0.04998265391 0.07966536796]
    [3.84696238e-05 6.784285438e-05 7.126733995e-05 8.772858838e-05 0.0001179765055 0.0001661906401 0.0002595342279 0.0004224580547 0.0006687249148 0.001047286566 0.001680439702 0.002839307158 0.004522537956 0.008040731172 0.0150902601 0.02844953117 0.04998265391 0.07966536796]
  ]
end



;; ===== v4.5 forecast: EPI insured persons aged 65-69 (senior-work = "on") =====
to-report in-lf?
  ;; covered labour force: covered households below the retirement age, plus insured persons aged 65-69
  report covered? and (age < retirement-age or senior? = true)
end

to mark-initial-seniors
  ;; opening stock: EPI insured persons by single age 65-69 at FY2024 end (2024 valuation, 労働参加漸進: 520,311; 452,646;
  ;; 376,932; 341,424; 307,954) over old-age right holders per single age (bin 65-69 = 42 agents per n* x 73.27 thousand / 5).
  ;; Insured persons aged 65-69 are treated as a subset of the right holders.
  let shares [0.8453 0.7354 0.6124 0.5547 0.5003]
  ask households [ set senior? false ]
  ask households with [age >= retirement-age and age < retirement-age + 20] [
    if random-float 1 < item (floor ((age - retirement-age) / 4)) shares [ set senior? true  set covered? true ]
  ]
end

to senior-birthday
  ;; at real ages 65, 66, ..., 69 a covered household stays in the labour force with the valuation's continuation ratio
  ;; divided by the model's own one-year survival probability; it leaves at 70
  if age >= retirement-age + 20 [ set senior? false  stop ]
  if age < retirement-age or (age - retirement-age) mod 4 != 0 [ stop ]
  let k (age - retirement-age) / 4
  let eligible? ifelse-value (k = 0) [ covered? ] [ senior? = true ]
  if not eligible? [ set senior? false  stop ]
  let y-index max list 0 (min list (length senior-retention-path - 1) (ceiling (ticks / 4) - 1))
  let c item k (item y-index senior-retention-path)
  let p-q 0
  foreach death-prob [ b -> if age >= item 0 b and age < item 1 b [ set p-q item 2 b ] ]
  let p-stay min list 1 (c / ((1 - p-q) ^ 4))
  ifelse random-float 1 < p-stay [ set senior? true ] [
    set senior? false
    if employed? [ set employed? false  set employer nobody  set contract-end 0 ]
  ]
end
@#$#@#$#@
SLIDER
20
20
200
53
coverage-exit-hazard
coverage-exit-hazard
0
0.5
0.03
0.01
1
NIL
HORIZONTAL

SLIDER
20
60
200
93
coverage-return-rate
coverage-return-rate
0
0.3
0.03
0.01
1
NIL
HORIZONTAL

SLIDER
20
100
200
133
coverage-return-step
coverage-return-step
1
20
1
0.1
1
NIL
HORIZONTAL

SLIDER
20
140
200
173
policy-eligible-share
policy-eligible-share
0
0.5
0.148
0.01
1
NIL
HORIZONTAL

SLIDER
20
180
200
213
initial-history-scale
initial-history-scale
0.5
1
1
0.05
1
NIL
HORIZONTAL

SLIDER
20
220
200
253
pool-initial-quarters
pool-initial-quarters
0
80
0
5
1
NIL
HORIZONTAL

GRAPHICS-WINDOW
210
22
647
460
-1
-1
13.0
1
10
1
1
1
0
1
1
1
-16
16
-16
16
0
0
1
ticks
30.0

BUTTON
9
54
75
87
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
78
54
141
87
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

PLOT
7
179
207
342
Average Age
NIL
NIL
0.0
10.0
35.0
70.0
true
false
"" ""
PENS
"average age" 1.0 0 -16777216 true "" "plot 15 + mean [age] of households / 4"

MONITOR
117
283
204
328
Average Age
15 + mean [age] of households / 4
2
1
11

BUTTON
145
54
208
87
NIL
go
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

MONITOR
135
347
194
392
Retired
count households with [age >= retirement-age]
17
1
11

MONITOR
14
347
71
392
Young
count households with [age <= 80]
17
1
11

MONITOR
75
347
133
392
old
count households with [age > 80 and age < retirement-age]
17
1
11

PLOT
846
462
1057
612
Nominal gdp
NIL
NIL
0.0
45.0
1400.0
2100.0
true
false
"" ""
PENS
"N-gdp" 1.0 0 -16777216 true "" "plot nominal-gdp"

PLOT
845
614
1054
766
Real gdp
NIL
NIL
0.0
45.0
1400.0
2100.0
true
false
"" ""
PENS
"R-gdp" 1.0 0 -16777216 true "" "plot real-gdp"

MONITOR
216
122
413
167
total unemployed
count households with [age < retirement-age and employed? = false]
17
1
11

PLOT
655
189
1059
459
production, sale & inventories
NIL
NIL
0.0
45.0
0.0
2050.0
true
true
"" ""
PENS
"prodc" 1.0 0 -16777216 true "" "plot sum [production] of firms "
"sales" 1.0 0 -7500403 true "" "plot sum [sales] of firms"
"demand" 1.0 0 -12345184 true "" "plot total-demand"
"target" 1.0 0 -3508570 true "" "plot sum[production-target] of firms"
"capacity" 1.0 0 -955883 true "" "plot sum[production-capacity] of firms"
"inventories" 1.0 0 -2674135 true "" "plot sum[inventories] of firms"

MONITOR
844
592
918
637
R-gdp
real-gdp
2
1
11

MONITOR
975
376
1039
421
sales
sum [sales] of firms
0
1
11

MONITOR
975
330
1059
375
production
sum [production] of firms
0
1
11

PLOT
212
464
532
614
Unemployment
Tick
Rate
0.0
10.0
0.0
0.1
true
false
"" ""
PENS
"une%" 1.0 0 -12087248 true "" "plot total-unemployment"
"real" 1.0 0 -955883 true "" "if ticks < length real-unemp [plot item ticks real-unemp]"

MONITOR
846
442
923
487
N-gdp
nominal-gdp
2
1
11

MONITOR
244
463
309
508
Unemp%
total-unemployment * 100
2
1
11

PLOT
533
464
841
617
Inflation
NIL
NIL
0.0
10.0
-0.015
0.02
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot (cpi - previous-cpi) / previous-cpi"
"pen-1" 1.0 0 -955883 true "" "if ticks < length real-inflation [plot item ticks real-inflation / 100]"

MONITOR
523
528
581
573
Inf
(cpi - previous-cpi) / previous-cpi
2
1
11

PLOT
655
23
853
183
Cumulative PAYGO balance
NIL
NIL
0.0
10.0
4700.0
6800.0
true
false
"" ""
PENS
"" 1.0 0 -10899396 true "" "plot sum [pension-balance] of governments"

PLOT
533
618
842
767
Bankruptcy
Tick
Count
0.0
10.0
0.0
3.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot bankruptcies-this-tick"

MONITOR
568
619
647
664
Bankruptcy
bankruptcies-this-tick
17
1
11

MONITOR
742
43
849
88
Cumulative PAYGO balance
sum [pension-balance] of governments
2
1
11

TEXTBOX
9
13
207
62
Historical: 40 ticks; theory-neutral: 1000 ticks (burn-in 400)
10
0.0
1

MONITOR
216
75
413
120
active firms
count firms with [credit-rating >= default-tolerance ]
0
1
11

CHOOSER
7
92
207
137
simulation-period
simulation-period
"1994-2003" "2009-2018" "1994-2003 uniform" "1994-2003 Japan total" "1994-2003 India" "1994-2003 China" "1994-2003 Finland" "2024-2050"
1

CHOOSER
7
135
207
180
run-mode
run-mode
"historical (40 ticks)" "theory-neutral long run (1000 ticks; burn-in 400)"
0

MONITOR
14
397
196
442
Elderly Dependency Ratio*
count households with [age >= 200] / count households with [age < 200]
2
1
11

MONITOR
216
28
336
73
Household Total
count households
17
1
11

TEXTBOX
15
444
195
499
*这里elderly的定义是>=65岁。但是实际上1994-2003退休年龄60岁，2009-2018退休年龄65岁。
11
0.0
1

INPUTBOX
19
489
169
549
n*
4.0
1
0
Number

TEXTBOX
23
554
211
577
这里的n* 是人口/公司数量放大倍数
11
0.0
1

MONITOR
216
170
413
215
total employed
count households with [age < retirement-age and employed? = true]
0
1
11

PLOT
8
620
208
770
total loans
NIL
NIL
0.0
10.0
2340.0
10.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot sum [debt] of firms "

MONITOR
19
573
98
618
total loans
sum [debt] of firms
2
1
11

MONITOR
338
28
413
73
Firm Total
count firms
17
1
11

MONITOR
215
218
318
263
适龄劳动力人数
count households with [age < retirement-age]
17
1
11

MONITOR
323
218
415
263
失业率
count households with [age < retirement-age and employed? = false] / count households with [age < retirement-age]
4
1
11

INPUTBOX
1430
603
1580
667
price-adjustments
0.01
1
0
Number

PLOT
1255
27
1452
187
loss-making firms
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"loss-making" 1.0 0 -16777216 true "" "plot count firms with [profits < 0]"

MONITOR
215
264
310
309
NIL
vacancy-rate
4
1
11

MONITOR
215
310
358
355
NIL
delta-unemployment
4
1
11

INPUTBOX
1264
230
1414
291
consumer-choices
4.0
1
0
Number

INPUTBOX
1264
294
1414
355
job-applications
2.0
1
0
Number

MONITOR
115
573
197
618
NIL
loan-index
4
1
11

PLOT
855
24
1055
186
pension-growth
NIL
NIL
0.0
10.0
-0.1
0.2
false
false
"" ""
PENS
"simulated" 1.0 0 -16777216 true "" "if ticks mod 4 = 3  [let year-index (ticks - 3) / 4  if year-index < length real-pension-growth [ plotxy year-index annual-pension-growth]]"
"real" 1.0 0 -955883 true "" "if ticks mod 4 = 3  [let year-index (ticks - 3) / 4 if year-index < length real-pension-growth [ plotxy year-index (item year-index real-pension-growth)]]"

PLOT
1065
25
1250
187
Pension in&out
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"contribution" 1.0 0 -16777216 true "" "plot pension-contributions"
"benefits" 1.0 0 -7500403 true "" "plot pension-benefits"

PLOT
213
618
532
768
real gdp growth
NIL
NIL
0.0
10.0
0.0
0.05
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot gdp-growth"
"pen-1" 1.0 0 -955883 true "" "if ticks < length real-rgdp-growth [plot item ticks real-rgdp-growth]"

INPUTBOX
1073
418
1225
478
retirement-ages
180.0
1
0
Number

INPUTBOX
1430
229
1580
289
mpc-income
0.9
1
0
Number

INPUTBOX
1430
292
1580
352
mpc-wealth
0.05
1
0
Number

INPUTBOX
1430
354
1579
414
reorganization-prob
0.98
1
0
Number

INPUTBOX
1073
755
1225
815
paygo-rate-scale
1.0
1
0
Number

TEXTBOX
1257
210
1445
233
Category II (count-shift) 5
11
0.0
1

INPUTBOX
1265
359
1417
419
credit-thre
0.4
1
0
Number

INPUTBOX
1265
422
1415
482
default-tole
0.2
1
0
Number

INPUTBOX
1430
414
1580
474
profit-tax-rate
0.05
1
0
Number

INPUTBOX
1430
479
1580
539
credit-memory-window
12.0
1
0
Number

INPUTBOX
1265
484
1415
544
debt-repayment-rate
0.05
1
0
Number

INPUTBOX
1430
542
1580
602
contract-length
12.0
1
0
Number

INPUTBOX
1073
502
1223
562
death-prob-shift
1.0
1
0
Number

TEXTBOX
1347
364
1419
383
越大越难贷款
11
0.0
1

TEXTBOX
1345
429
1418
453
越大越难存活
11
0.0
1

INPUTBOX
1430
668
1580
728
production-adjustment
0.015
1
0
Number

TEXTBOX
1597
208
1785
231
Category III (require calibration)
11
0.0
1

INPUTBOX
1605
229
1755
289
ini-price-level
1.15
1
0
Number

INPUTBOX
1605
293
1755
353
ini-production-level
15.0
1
0
Number

INPUTBOX
1430
732
1580
792
wealth-tax-cap
0.1
1
0
Number

TEXTBOX
1064
209
1252
232
Category I (count-shift) 4
11
0.0
1

INPUTBOX
1073
565
1242
625
productivity-growth-scale
1.0
1
0
Number

INPUTBOX
1073
630
1223
690
wage-growth-scale
1.0
1
0
Number

INPUTBOX
1073
230
1223
290
birth-count-shift
0.0
1
0
Number

INPUTBOX
1073
693
1223
753
pension-replace-scale
0.6
1
0
Number

INPUTBOX
1073
293
1223
353
deposit-rate-shift
0.0
1
0
Number

INPUTBOX
1073
355
1223
415
lend-rate-shift
0.0
1
0
Number

INPUTBOX
1073
420
1223
480
policy-rate-shift
0.0
1
0
Number

TEXTBOX
1423
212
1611
235
Category II (rate-scale) 9
11
0.0
1

TEXTBOX
1064
484
1252
507
Category I (rate-scale) 5
11
0.0
1

INPUTBOX
1605
357
1755
417
ini-savings-level
3.0
1
0
Number

INPUTBOX
1605
421
1755
481
ini-firm-cash-level
3.0
1
0
Number

INPUTBOX
1605
485
1755
545
ini-inventory-level
0.3
1
0
Number

INPUTBOX
1605
549
1755
609
ini-debt-equity-level
1.5
1
0
Number

INPUTBOX
1605
620
1755
680
entrant-scale
1.0
1
0
Number

INPUTBOX
1605
685
1755
745
cohort-rate-scale
1.0
1
0
Number

INPUTBOX
1605
750
1755
810
theta-scale
1.0
1
0
Number

INPUTBOX
1605
815
1755
875
special-benefit-share
1.0
1
0
Number

INPUTBOX
1605
880
1755
940
productivity-growth-shift
0.0
1
0
Number

INPUTBOX
1605
945
1755
1005
wage-growth-shift
0.0
1
0
Number

CHOOSER
1780
20
2010
65
wage-mode
wage-mode
"exogenous (observed)" "endogenous two-sided" "endogenous one-sided" "estimated wage norm"
0

CHOOSER
1780
70
2010
115
ai-scenario
ai-scenario
"none" "slow" "medium" "fast"
0

CHOOSER
1780
120
2010
165
mortality-scenario
mortality-scenario
"medium" "high" "low"
0

CHOOSER
1780
170
2010
215
baseline-productivity
baseline-productivity
"1994-2025 log-linear" "2004-2025 CAGR" "zero growth"
0

CHOOSER
1780
220
2010
265
macro-slide
macro-slide
"on" "off"
0

SLIDER
1780
632
2010
665
contribution-base-factor
contribution-base-factor
0.5
2
1
0.001
1
NIL
HORIZONTAL

SLIDER
1780
670
2010
703
forecast-end-year
forecast-end-year
2025
2050
2040
1
1
NIL
HORIZONTAL

SLIDER
1780
708
2010
741
job-applications-forecast
job-applications-forecast
1
20
5
1
1
NIL
HORIZONTAL

CHOOSER
1780
746
2010
791
inputs-2025
inputs-2025
"observed" "model" "observed 2025-26"
0

CHOOSER
1780
922
2010
967
expectation-mode
expectation-mode
"off" "wage" "wage+price"
0

SLIDER
1780
972
2010
1005
expect-anchor
expect-anchor
0
0.05
0.025
0.001
1
NIL
HORIZONTAL

SLIDER
1780
1010
2010
1043
expect-lambda
expect-lambda
0
1
0.5
0.05
1
NIL
HORIZONTAL

CHOOSER
1780
1048
2010
1093
cost-pricing
cost-pricing
"off" "on"
0

SLIDER
1780
1098
2010
1131
wage-norm-theta
wage-norm-theta
0
0.03
0
0.0001
1
NIL
HORIZONTAL

CHOOSER
1780
1136
2010
1181
forecast-demand
forecast-demand
"v4.5" "SNA 2024"
0

SLIDER
1780
1186
2010
1219
forecast-ini-savings-sna
forecast-ini-savings-sna
0
60
20
0.1
1
NIL
HORIZONTAL

SLIDER
1780
1224
2010
1257
mpc-wealth-forecast
mpc-wealth-forecast
0
0.05
0.004
0.0001
1
NIL
HORIZONTAL

SLIDER
1780
1262
2010
1295
g-share
g-share
0
1
0
0.001
1
NIL
HORIZONTAL

CHOOSER
1780
1300
2010
1345
g-base
g-base
"GDP" "income" "potential"
0

CHOOSER
1780
586
2010
631
state-subsidy
state-subsidy
"off" "on"
0

CHOOSER
1780
270
2010
315
firm-population
firm-population
"indexed to labour force" "fixed (entry only)"
0

SLIDER
1780
320
2010
353
wage-adjustment-h
wage-adjustment-h
0
0.05
0.02
0.0025
1
NIL
HORIZONTAL

SLIDER
1780
358
2010
391
min-wage-ratio
min-wage-ratio
0
1
0.486
0.001
1
NIL
HORIZONTAL

SLIDER
1780
396
2010
429
pension-return-forecast
pension-return-forecast
0
0.08
0.0424
0.0001
1
NIL
HORIZONTAL

SLIDER
1780
434
2010
467
forecast-ini-savings
forecast-ini-savings
0
10
4.3
0.1
1
NIL
HORIZONTAL

SLIDER
1780
472
2010
505
wage-norm-const
wage-norm-const
-0.02
0.04
0.002
0.0005
1
NIL
HORIZONTAL

SLIDER
1780
510
2010
543
wage-norm-alpha
wage-norm-alpha
0
1.5
0.62
0.01
1
NIL
HORIZONTAL

SLIDER
1780
548
2010
581
wage-norm-beta
wage-norm-beta
0
1
0.21
0.01
1
NIL
HORIZONTAL

INPUTBOX
2020
20
2200
80
prod-target-pass
0.5
1
0
Number

INPUTBOX
2020
160
2200
220
wage-inertia
0.0
1
0
Number

CHOOSER
1780
320
2010
365
senior-work
senior-work
"off" "on"
0

CHOOSER
1780
440
2010
485
return-mode
return-mode
"fixed nominal" "wage + spread" "price + real"
0

INPUTBOX
1780
490
2010
550
return-spread
0.019
1
0
Number

CHOOSER
1780
555
2010
600
migration-scenario
migration-scenario
"16.4 (IPSS)" "25" "6.9"
0

CHOOSER
1780
605
2010
650
female-participation
female-participation
"gradual (base)" "advanced" "current"
0

@#$#@#$#@
## WHAT IS IT?

An agent-based macroeconomic model with households, firms, a bank, a
government, labor and goods markets, firm credit, and a PAYGO pension system.

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

Choose `historical (40 ticks)` to run either empirical Japanese validation
window selected under `simulation-period`.

Choose `theory-neutral long run (1000 ticks; burn-in 400)` to test whether the
model generates internally coherent dynamics without a Japanese historical
path. In this mode `simulation-period` is ignored. The economy starts from
positive normalized stocks and prices; exogenous productivity and wage growth,
Japanese demographic shocks, and pension returns are absent; institutional
rates remain constant; and initial employment follows firms' labor demand.

The neutral population represents real ages 15--85, with retirement at 65 and
one-for-one replacement at death. This gives a stationary structural old-age
dependency ratio of about 0.4. The constant PAYGO base contribution rate is
calculated at setup so that the synthetic economy's initial contributions equal
its initial benefits; `paygo-rate-scale` can then perturb that neutral rate.
Initial firm production is derived from a transparent 90% employment benchmark
for the synthetic working-age population, rather than an empirical output level.

For replicated results, run the BehaviorSpace experiment
`theory-neutral-long-run`. It performs 100 reproducible stochastic repetitions
(random seeds 1--100) and records every tick from 400 through 1000, treating
ticks 0--399 as burn-in. Use Table output when exporting the results to CSV.

## THINGS TO NOTICE

The neutral experiment is a pattern-oriented structural test, not a fit to
Japanese observations. Inspect boundedness, persistence, bankruptcies,
unemployment, inflation, leverage, population, firm survival, and pension-fund
solvency across repetitions. Do not interpret a single trajectory as evidence
of robustness. A negative cumulative PAYGO balance is an unfunded financing
gap: this version records the gap but does not automatically close it through a
government subsidy, new debt, a contribution-rate increase, or a benefit cut.

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

building institution
false
0
Rectangle -7500403 true true 0 60 300 270
Rectangle -16777216 true false 130 196 168 256
Rectangle -16777216 false false 0 255 300 270
Polygon -7500403 true true 0 60 150 15 300 60
Polygon -16777216 false false 0 60 150 15 300 60
Circle -1 true false 135 26 30
Circle -16777216 false false 135 25 30
Rectangle -16777216 false false 0 60 300 75
Rectangle -16777216 false false 218 75 255 90
Rectangle -16777216 false false 218 240 255 255
Rectangle -16777216 false false 224 90 249 240
Rectangle -16777216 false false 45 75 82 90
Rectangle -16777216 false false 45 240 82 255
Rectangle -16777216 false false 51 90 76 240
Rectangle -16777216 false false 90 240 127 255
Rectangle -16777216 false false 90 75 127 90
Rectangle -16777216 false false 96 90 121 240
Rectangle -16777216 false false 179 90 204 240
Rectangle -16777216 false false 173 75 210 90
Rectangle -16777216 false false 173 240 210 255
Rectangle -16777216 false false 269 90 294 240
Rectangle -16777216 false false 263 75 300 90
Rectangle -16777216 false false 263 240 300 255
Rectangle -16777216 false false 0 240 37 255
Rectangle -16777216 false false 6 90 31 240
Rectangle -16777216 false false 0 75 37 90
Line -16777216 false 112 260 184 260
Line -16777216 false 105 265 196 265

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

factory
false
0
Rectangle -7500403 true true 76 194 285 270
Rectangle -7500403 true true 36 95 59 231
Rectangle -16777216 true false 90 210 270 240
Line -7500403 true 90 195 90 255
Line -7500403 true 120 195 120 255
Line -7500403 true 150 195 150 240
Line -7500403 true 180 195 180 255
Line -7500403 true 210 210 210 240
Line -7500403 true 240 210 240 240
Line -7500403 true 90 225 270 225
Circle -1 true false 37 73 32
Circle -1 true false 55 38 54
Circle -1 true false 96 21 42
Circle -1 true false 105 40 32
Circle -1 true false 129 19 42
Rectangle -7500403 true true 14 228 78 270

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="scaling" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="n*">
      <value value="1"/>
      <value value="2"/>
      <value value="4"/>
      <value value="8"/>
      <value value="16"/>
      <value value="32"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-production-level">
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="lend-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wage-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-price-level">
      <value value="1.15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="180"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  <enumeratedValueSet variable="coverage-exit-hazard"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-rate"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-step"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="policy-eligible-share"><value value="0.148"/></enumeratedValueSet><enumeratedValueSet variable="initial-history-scale"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="pool-initial-quarters"><value value="0"/></enumeratedValueSet></experiment>
  <experiment name="olg-demography" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-production-level">
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="lend-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wage-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
      <value value="&quot;1994-2003 uniform&quot;"/>
      <value value="&quot;1994-2003 Japan total&quot;"/>
      <value value="&quot;1994-2003 India&quot;"/>
      <value value="&quot;1994-2003 China&quot;"/>
      <value value="&quot;1994-2003 Finland&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-price-level">
      <value value="1.15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="180"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  <enumeratedValueSet variable="coverage-exit-hazard"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-rate"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-step"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="policy-eligible-share"><value value="0.148"/></enumeratedValueSet><enumeratedValueSet variable="initial-history-scale"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="pool-initial-quarters"><value value="0"/></enumeratedValueSet></experiment>
  <experiment name="scaling-a" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="1"/>
      <value value="2"/>
      <value value="4"/>
      <value value="8"/>
      <value value="16"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-production-level">
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="lend-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wage-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-price-level">
      <value value="1.15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="180"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  <enumeratedValueSet variable="coverage-exit-hazard"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-rate"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-step"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="policy-eligible-share"><value value="0.148"/></enumeratedValueSet><enumeratedValueSet variable="initial-history-scale"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="pool-initial-quarters"><value value="0"/></enumeratedValueSet></experiment>
  <experiment name="scaling-b" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="32"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-production-level">
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="lend-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wage-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-price-level">
      <value value="1.15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="180"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  <enumeratedValueSet variable="coverage-exit-hazard"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-rate"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-step"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="policy-eligible-share"><value value="0.148"/></enumeratedValueSet><enumeratedValueSet variable="initial-history-scale"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="pool-initial-quarters"><value value="0"/></enumeratedValueSet></experiment>
  <experiment name="2009-2018" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-production-level">
      <value value="16"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="lend-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wage-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;2009-2018&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-price-level">
      <value value="1.15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="180"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  <enumeratedValueSet variable="coverage-exit-hazard"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-rate"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-step"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="policy-eligible-share"><value value="0.148"/></enumeratedValueSet><enumeratedValueSet variable="initial-history-scale"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="pool-initial-quarters"><value value="0"/></enumeratedValueSet></experiment>
  <experiment name="theory-neutral-long-run" repetitions="100" sequentialRunOrder="false" runMetricsEveryStep="true">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <metric>ticks</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>nominal-gdp</metric>
    <metric>real-gdp</metric>
    <metric>sum [production] of firms</metric>
    <metric>sum [sales] of firms</metric>
    <metric>sum [inventories] of firms</metric>
    <metric>total-demand</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [debt] of firms</metric>
    <metric>sum [bad-debt] of banks</metric>
    <metric>sum [profit] of banks</metric>
    <metric>count firms with [profits &lt; 0]</metric>
    <metric>ifelse-value any? firms [median [leverage] of firms] [0]</metric>
    <metric>ifelse-value any? firms [mean [price] of firms] [0]</metric>
    <metric>ifelse-value any? firms [mean [productivity] of firms] [0]</metric>
    <metric>ifelse-value any? firms [mean [wage-offer] of firms] [0]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [employed? and age &lt; retirement-age]</metric>
    <metric>count households with [not employed? and age &lt; retirement-age]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <metric>15 + ifelse-value (any? households) [(mean [age] of households / 4)] [0]</metric>
    <metric>ifelse-value (any? households with [age &lt; retirement-age]) [(count households with [age &gt;= retirement-age]) / (count households with [age &lt; retirement-age])] [0]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>count firms with [not liquidating? and credit-rating &gt;= credit-threshold]</metric>
    <metric>sum [savings] of households</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>pension-contributions</metric>
    <metric>pension-benefits</metric>
    <metric>pension-contributions - pension-benefits</metric>
    <metric>ifelse-value (pension-benefits &gt; 0) [pension-contributions / pension-benefits] [0]</metric>
    <metric>neutral-paygo-base-rate</metric>
    <metric>tau-w</metric>
    <metric>neutral-initial-employment-rate</metric>
    <runMetricsCondition>ticks &gt;= theory-burn-in and ticks &lt;= max-ticks</runMetricsCondition>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;theory-neutral long run (1000 ticks; burn-in 400)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003 surf mpc x productivity" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>Inflation</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.65"/>
      <value value="0.7"/>
      <value value="0.75"/>
      <value value="0.8"/>
      <value value="0.85"/>
      <value value="0.9"/>
      <value value="0.95"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="0.75"/>
      <value value="0.8"/>
      <value value="0.85"/>
      <value value="0.9"/>
      <value value="0.95"/>
      <value value="1"/>
      <value value="1.05"/>
      <value value="1.1"/>
      <value value="1.15"/>
      <value value="1.2"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003 surf replace x paygo" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>Inflation</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.45"/>
      <value value="0.475"/>
      <value value="0.5"/>
      <value value="0.525"/>
      <value value="0.55"/>
      <value value="0.575"/>
      <value value="0.6"/>
      <value value="0.625"/>
      <value value="0.65"/>
      <value value="0.675"/>
      <value value="0.7"/>
      <value value="0.725"/>
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="0.75"/>
      <value value="0.8"/>
      <value value="0.85"/>
      <value value="0.9"/>
      <value value="0.95"/>
      <value value="1"/>
      <value value="1.05"/>
      <value value="1.1"/>
      <value value="1.15"/>
      <value value="1.2"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003 surf mpc x birth" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>Inflation</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.65"/>
      <value value="0.7"/>
      <value value="0.75"/>
      <value value="0.8"/>
      <value value="0.85"/>
      <value value="0.9"/>
      <value value="0.95"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="-4"/>
      <value value="-3"/>
      <value value="-2"/>
      <value value="-1"/>
      <value value="0"/>
      <value value="1"/>
      <value value="2"/>
      <value value="3"/>
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003 surf mpc x retire" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>Inflation</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.65"/>
      <value value="0.7"/>
      <value value="0.75"/>
      <value value="0.8"/>
      <value value="0.85"/>
      <value value="0.9"/>
      <value value="0.95"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="168"/>
      <value value="172"/>
      <value value="176"/>
      <value value="180"/>
      <value value="184"/>
      <value value="188"/>
      <value value="192"/>
      <value value="196"/>
      <value value="200"/>
      <value value="204"/>
      <value value="208"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003 surf replace x retire" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>Inflation</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.45"/>
      <value value="0.475"/>
      <value value="0.5"/>
      <value value="0.525"/>
      <value value="0.55"/>
      <value value="0.575"/>
      <value value="0.6"/>
      <value value="0.625"/>
      <value value="0.65"/>
      <value value="0.675"/>
      <value value="0.7"/>
      <value value="0.725"/>
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="168"/>
      <value value="172"/>
      <value value="176"/>
      <value value="180"/>
      <value value="184"/>
      <value value="188"/>
      <value value="192"/>
      <value value="196"/>
      <value value="200"/>
      <value value="204"/>
      <value value="208"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="1994-2003 cube mpc x retire x replace" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>Inflation</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count households with [age &gt;= retirement-age]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.65"/>
      <value value="0.7"/>
      <value value="0.75"/>
      <value value="0.8"/>
      <value value="0.85"/>
      <value value="0.9"/>
      <value value="0.95"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="168"/>
      <value value="172"/>
      <value value="176"/>
      <value value="180"/>
      <value value="184"/>
      <value value="188"/>
      <value value="192"/>
      <value value="196"/>
      <value value="200"/>
      <value value="204"/>
      <value value="208"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.45"/>
      <value value="0.5"/>
      <value value="0.55"/>
      <value value="0.6"/>
      <value value="0.65"/>
      <value value="0.7"/>
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT baseline" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT entrant-scale" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="entrant-scale">
      <value value="0.75"/>
      <value value="0.9"/>
      <value value="1.1"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT cohort-rate-scale" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="cohort-rate-scale">
      <value value="0.75"/>
      <value value="0.9"/>
      <value value="1.1"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT policy-rate-shift" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="policy-rate-shift">
      <value value="-0.25"/>
      <value value="0.25"/>
      <value value="0.5"/>
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT deposit-rate-shift" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift"><value value="-0.25"/><value value="0.25"/><value value="0.5"/><value value="0.75"/></enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT credit-thre" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.2"/>
      <value value="0.3"/>
      <value value="0.5"/>
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT default-tole" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="default-tole">
      <value value="0.1"/>
      <value value="0.15"/>
      <value value="0.25"/>
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT debt-repayment-rate" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="debt-repayment-rate">
      <value value="0.03"/>
      <value value="0.04"/>
      <value value="0.06"/>
      <value value="0.07"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT consumer-choices" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="consumer-choices">
      <value value="2"/>
      <value value="3"/>
      <value value="5"/>
      <value value="6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT job-applications" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="job-applications">
      <value value="1"/>
      <value value="3"/>
      <value value="4"/>
      <value value="5"/>
      <value value="6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT retirement-ages" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="retirement-ages">
      <value value="172"/>
      <value value="176"/>
      <value value="184"/>
      <value value="188"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT death-prob-shift" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="0.75"/>
      <value value="0.9"/>
      <value value="1.1"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT productivity-growth-shift" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="productivity-growth-shift"><value value="-1"/><value value="-0.5"/><value value="0.5"/><value value="1"/></enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT wage-growth-shift" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="wage-growth-shift"><value value="-0.5"/><value value="-0.25"/><value value="0.25"/><value value="0.5"/></enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT pension-replace-scale" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.45"/>
      <value value="0.54"/>
      <value value="0.66"/>
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT paygo-rate-scale" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="0.75"/>
      <value value="0.9"/>
      <value value="1.1"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT mpc-income" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="mpc-income"><value value="0.8"/><value value="0.85"/><value value="0.95"/><value value="1.0"/></enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT mpc-wealth" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.0375"/>
      <value value="0.045"/>
      <value value="0.055"/>
      <value value="0.0625"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT reorganization-prob" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="reorganization-prob">
      <value value="0.9"/>
      <value value="0.94"/>
      <value value="0.99"/>
      <value value="1.0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT profit-tax-rate" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.0375"/>
      <value value="0.045"/>
      <value value="0.055"/>
      <value value="0.0625"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT credit-memory-window" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="9"/>
      <value value="11"/>
      <value value="13"/>
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT contract-length" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="contract-length">
      <value value="9"/>
      <value value="11"/>
      <value value="13"/>
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT price-adjustments" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.0075"/>
      <value value="0.009"/>
      <value value="0.011"/>
      <value value="0.0125"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT production-adjustment" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="production-adjustment">
      <value value="0.01125"/>
      <value value="0.0135"/>
      <value value="0.0165"/>
      <value value="0.01875"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT theta-scale" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="theta-scale">
      <value value="0.75"/>
      <value value="0.9"/>
      <value value="1.1"/>
      <value value="1.25"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT ini-savings-level" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="ini-savings-level">
      <value value="2.25"/>
      <value value="2.7"/>
      <value value="3.3"/>
      <value value="3.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="OAT ini-firm-cash-level" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>total-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>gdp-growth</metric>
    <metric>annual-pension-growth</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>vacancy-rate</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>loan-index</metric>
    <metric>count firms</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="ini-firm-cash-level">
      <value value="2"/>
      <value value="2.5"/>
      <value value="3.5"/>
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="demographic validation 1994-2003" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>count households with [age &gt;= 0 and age &lt; 20 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 20 and age &lt; 40 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 40 and age &lt; 60 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 60 and age &lt; 80 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 80 and age &lt; 100 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 100 and age &lt; 120 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 120 and age &lt; 140 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 140 and age &lt; 160 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 160 and age &lt; 180 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 180 and age &lt; 200 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 200 and age &lt; 220 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 220 and age &lt; 240 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 240 and age &lt; 260 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 260 and age &lt; 280 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 280 and age &lt; 300 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 300 and age &lt; 320 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 320 and age &lt; 340 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 340 and age &lt; 360 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>deaths-15-19</metric>
    <metric>deaths-20-24</metric>
    <metric>deaths-25-29</metric>
    <metric>deaths-30-34</metric>
    <metric>deaths-35-39</metric>
    <metric>deaths-40-44</metric>
    <metric>deaths-45-49</metric>
    <metric>deaths-50-54</metric>
    <metric>deaths-55-59</metric>
    <metric>deaths-60-64</metric>
    <metric>deaths-65-69</metric>
    <metric>deaths-70-74</metric>
    <metric>deaths-75-79</metric>
    <metric>deaths-80-84</metric>
    <metric>deaths-85-89</metric>
    <metric>deaths-90-94</metric>
    <metric>deaths-95-99</metric>
    <metric>deaths-100plus</metric>
    <metric>count households with [age &gt;= 200 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))] / count households with [age &lt; 200 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>count households with [age &gt;= 0 and age &lt; 20]</metric>
    <metric>count households with [age &gt;= 20 and age &lt; 40]</metric>
    <metric>count households with [age &gt;= 40 and age &lt; 60]</metric>
    <metric>count households with [age &gt;= 60 and age &lt; 80]</metric>
    <metric>count households with [age &gt;= 80 and age &lt; 100]</metric>
    <metric>count households with [age &gt;= 100 and age &lt; 120]</metric>
    <metric>count households with [age &gt;= 120 and age &lt; 140]</metric>
    <metric>count households with [age &gt;= 140 and age &lt; 160]</metric>
    <metric>count households with [age &gt;= 160 and age &lt; 180]</metric>
    <metric>count households with [age &gt;= 180 and age &lt; 200]</metric>
    <metric>count households with [age &gt;= 200 and age &lt; 220]</metric>
    <metric>count households with [age &gt;= 220 and age &lt; 240]</metric>
    <metric>count households with [age &gt;= 240 and age &lt; 260]</metric>
    <metric>count households with [age &gt;= 260 and age &lt; 280]</metric>
    <metric>count households with [age &gt;= 280 and age &lt; 300]</metric>
    <metric>count households with [age &gt;= 300 and age &lt; 320]</metric>
    <metric>count households with [age &gt;= 320 and age &lt; 340]</metric>
    <metric>count households with [age &gt;= 340 and age &lt; 360]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;1994-2003&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="demographic validation 2009-2018" repetitions="100" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>count households with [age &gt;= 0 and age &lt; 20 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 20 and age &lt; 40 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 40 and age &lt; 60 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 60 and age &lt; 80 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 80 and age &lt; 100 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 100 and age &lt; 120 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 120 and age &lt; 140 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 140 and age &lt; 160 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 160 and age &lt; 180 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 180 and age &lt; 200 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 200 and age &lt; 220 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 220 and age &lt; 240 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 240 and age &lt; 260 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 260 and age &lt; 280 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 280 and age &lt; 300 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 300 and age &lt; 320 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 320 and age &lt; 340 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 340 and age &lt; 360 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>deaths-15-19</metric>
    <metric>deaths-20-24</metric>
    <metric>deaths-25-29</metric>
    <metric>deaths-30-34</metric>
    <metric>deaths-35-39</metric>
    <metric>deaths-40-44</metric>
    <metric>deaths-45-49</metric>
    <metric>deaths-50-54</metric>
    <metric>deaths-55-59</metric>
    <metric>deaths-60-64</metric>
    <metric>deaths-65-69</metric>
    <metric>deaths-70-74</metric>
    <metric>deaths-75-79</metric>
    <metric>deaths-80-84</metric>
    <metric>deaths-85-89</metric>
    <metric>deaths-90-94</metric>
    <metric>deaths-95-99</metric>
    <metric>deaths-100plus</metric>
    <metric>count households with [age &gt;= 200 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))] / count households with [age &lt; 200 and (covered? or (age &gt;= retirement-age and covered-employment-quarters &gt;= 80))]</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>count households with [age &gt;= 0 and age &lt; 20]</metric>
    <metric>count households with [age &gt;= 20 and age &lt; 40]</metric>
    <metric>count households with [age &gt;= 40 and age &lt; 60]</metric>
    <metric>count households with [age &gt;= 60 and age &lt; 80]</metric>
    <metric>count households with [age &gt;= 80 and age &lt; 100]</metric>
    <metric>count households with [age &gt;= 100 and age &lt; 120]</metric>
    <metric>count households with [age &gt;= 120 and age &lt; 140]</metric>
    <metric>count households with [age &gt;= 140 and age &lt; 160]</metric>
    <metric>count households with [age &gt;= 160 and age &lt; 180]</metric>
    <metric>count households with [age &gt;= 180 and age &lt; 200]</metric>
    <metric>count households with [age &gt;= 200 and age &lt; 220]</metric>
    <metric>count households with [age &gt;= 220 and age &lt; 240]</metric>
    <metric>count households with [age &gt;= 240 and age &lt; 260]</metric>
    <metric>count households with [age &gt;= 260 and age &lt; 280]</metric>
    <metric>count households with [age &gt;= 280 and age &lt; 300]</metric>
    <metric>count households with [age &gt;= 300 and age &lt; 320]</metric>
    <metric>count households with [age &gt;= 320 and age &lt; 340]</metric>
    <metric>count households with [age &gt;= 340 and age &lt; 360]</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;2009-2018&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="special-benefit-share 2009-2018" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>mean [age] of households / 4</metric>
    <metric>count households with [age &gt;= 200] / count households with [age &lt; 200]</metric>
    <metric>total-unemployment</metric>
    <metric>delta-unemployment</metric>
    <metric>young-unemployment</metric>
    <metric>old-unemployment</metric>
    <metric>Inflation</metric>
    <metric>vacancy-rate</metric>
    <metric>gdp-growth</metric>
    <metric>loan-index</metric>
    <metric>bankruptcies-this-tick</metric>
    <metric>sum [pension-balance] of governments</metric>
    <metric>annual-pension-growth</metric>
    <metric>median [leverage] of firms</metric>
    <metric>mean [price] of firms</metric>
    <metric>mean [productivity] of firms</metric>
    <metric>mean [wage-offer] of firms</metric>
    <metric>sum [savings] of households / count households</metric>
    <metric>sum [production-capacity] of firms / count households</metric>
    <metric>mean [income] of households with [employed?]</metric>
    <metric>count households</metric><metric>count households with [age &lt; retirement-age]</metric><metric>count households with [age &lt; retirement-age and covered?]</metric><metric>pol-attempts</metric><metric>pol-matched</metric><metric>pol-blocked</metric><metric>count households with [not covered? and policy-eligible? and age &lt; retirement-age]</metric><metric>count households with [not covered? and age &lt; retirement-age]</metric><metric>count households with [employed? and not is-agent? employer]</metric><metric>mean [pension] of households with [age &gt;= retirement-age]</metric><metric>sum [pension] of households with [age &gt;= retirement-age]</metric><metric>mean [covered-employment-quarters] of households with [age &lt; retirement-age and covered?]</metric>
    <metric>count firms</metric>
    <metric>count firms with [not liquidating?]</metric>
    <metric>firm-entries-this-tick</metric>
    <metric>firm-closures-this-tick</metric>
    <metric>permanent-firm-exits-this-tick</metric>
    <metric>firm-entry-opportunity</metric>
    <metric>startup-opportunity-stock</metric>
    <metric>firm-entry-labor-signal</metric>
    <metric>firm-entry-labor-growth-signal</metric>
    <metric>firm-entry-demand-signal</metric>
    <metric>firm-entry-growth-signal</metric>
    <metric>firm-entry-profit-signal</metric>
    <metric>firm-entry-credit-signal</metric>
    <metric>sum [savings] of households</metric>
    <runMetricsCondition>ticks &gt;= 1</runMetricsCondition>
    <enumeratedValueSet variable="deposit-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="profit-tax-rate">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="run-mode">
      <value value="&quot;historical (40 ticks)&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="death-prob-shift">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mpc-wealth">
      <value value="0.05"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="production-adjustment"><value value="0.015"/></enumeratedValueSet>
    <enumeratedValueSet variable="mpc-income">
      <value value="0.9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="n*">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="consumer-choices">
      <value value="4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pension-replace-scale">
      <value value="0.6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-production-level">
      <value value="16"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="birth-count-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="price-adjustments">
      <value value="0.01"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="job-applications"><value value="2"/></enumeratedValueSet>
    <enumeratedValueSet variable="lend-rate-shift">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debt-repayment-rate"><value value="0.05"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-thre">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="contract-length"><value value="12"/></enumeratedValueSet>
    <enumeratedValueSet variable="credit-memory-window">
      <value value="12"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="productivity-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wage-growth-scale">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="simulation-period">
      <value value="&quot;2009-2018&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="ini-price-level">
      <value value="1.15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="retirement-ages">
      <value value="180"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="wealth-tax-cap">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="default-tole"><value value="0.2"/></enumeratedValueSet>
    <enumeratedValueSet variable="reorganization-prob"><value value="0.98"/></enumeratedValueSet>
    <enumeratedValueSet variable="paygo-rate-scale">
      <value value="1"/>
    </enumeratedValueSet>
  <enumeratedValueSet variable="coverage-exit-hazard"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-rate"><value value="0.03"/></enumeratedValueSet><enumeratedValueSet variable="coverage-return-step"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="policy-eligible-share"><value value="0.148"/></enumeratedValueSet><enumeratedValueSet variable="initial-history-scale"><value value="1"/></enumeratedValueSet><enumeratedValueSet variable="pool-initial-quarters"><value value="0"/></enumeratedValueSet><enumeratedValueSet variable="special-benefit-share"><value value="0"/><value value="0.25"/><value value="0.5"/><value value="0.75"/><value value="1"/></enumeratedValueSet></experiment>
<experiment name="S1_AI" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;slow&quot;"/><value value="&quot;medium&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.0025"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="1.0"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;wage + spread&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.019"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;16.4 (IPSS)&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;gradual (base)&quot;"/></enumeratedValueSet></experiment><experiment name="S2_Migration" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.0025"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="1.0"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;wage + spread&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.019"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;6.9&quot;"/><value value="&quot;25&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;gradual (base)&quot;"/></enumeratedValueSet></experiment><experiment name="S3_Female" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.0025"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="1.0"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;wage + spread&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.019"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;16.4 (IPSS)&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;current&quot;"/><value value="&quot;advanced&quot;"/></enumeratedValueSet></experiment><experiment name="S4a_prodpass05" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;slow&quot;"/><value value="&quot;medium&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.0025"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;wage + spread&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.019"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;16.4 (IPSS)&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;gradual (base)&quot;"/></enumeratedValueSet></experiment><experiment name="S4b_return_spread17" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.0025"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="1.0"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;wage + spread&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.017"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;16.4 (IPSS)&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;gradual (base)&quot;"/></enumeratedValueSet></experiment><experiment name="S4c_return_cpi22" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.0025"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="1.0"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;price + real&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.022"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;16.4 (IPSS)&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;gradual (base)&quot;"/></enumeratedValueSet></experiment><experiment name="S4d_priceadj001" repetitions="30" runMetricsEveryStep="true"><setup>setup</setup><go>go</go><metric>total-unemployment</metric><metric>young-unemployment</metric><metric>inflation</metric><metric>gdp-growth</metric><metric>real-gdp</metric><metric>nominal-gdp</metric><metric>cpi</metric><metric>mean [wage-offer] of firms</metric><metric>sum [[wage-offer] of employer] of households with [employed? and covered? and age &lt; retirement-age and is-agent? employer]</metric><metric>count firms</metric><metric>count households with [covered? and age &lt; retirement-age]</metric><metric>count households with [covered? and employed? and age &lt; retirement-age]</metric><metric>count households with [age &gt;= retirement-age and pension &gt; 0]</metric><metric>theta-current</metric><metric>pension-reserve-coverage-current</metric><metric>cov-annual</metric><metric>annual-pension-growth</metric><metric>pension-contributions</metric><metric>pension-benefits</metric><metric>[pension-balance] of one-of governments</metric><metric>minimum-wage</metric><metric>cum-slide</metric><metric>mean [productivity] of firms</metric><metric>count firms with [inventories &lt; production-target * initial-inventory-ratio] / count firms</metric><enumeratedValueSet variable="simulation-period"><value value="&quot;2024-2050&quot;"/></enumeratedValueSet><enumeratedValueSet variable="n*"><value value="4"/></enumeratedValueSet><enumeratedValueSet variable="wage-mode"><value value="&quot;estimated wage norm&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-end-year"><value value="2035"/></enumeratedValueSet><enumeratedValueSet variable="ai-scenario"><value value="&quot;none&quot;"/><value value="&quot;fast&quot;"/></enumeratedValueSet><enumeratedValueSet variable="inputs-2025"><value value="&quot;observed 2025-26&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-demand"><value value="&quot;SNA 2024&quot;"/></enumeratedValueSet><enumeratedValueSet variable="forecast-ini-savings-sna"><value value="20"/></enumeratedValueSet><enumeratedValueSet variable="g-base"><value value="&quot;potential&quot;"/></enumeratedValueSet><enumeratedValueSet variable="g-share"><value value="0.10"/></enumeratedValueSet><enumeratedValueSet variable="cost-pricing"><value value="&quot;on&quot;"/></enumeratedValueSet><enumeratedValueSet variable="price-adjustments"><value value="0.01"/></enumeratedValueSet><enumeratedValueSet variable="expectation-mode"><value value="&quot;wage&quot;"/></enumeratedValueSet><enumeratedValueSet variable="expect-lambda"><value value="0.5"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-const"><value value="0.0026"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-alpha"><value value="0.2437"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-beta"><value value="0.3029"/></enumeratedValueSet><enumeratedValueSet variable="wage-norm-theta"><value value="0.0091"/></enumeratedValueSet><enumeratedValueSet variable="prod-target-pass"><value value="1.0"/></enumeratedValueSet><enumeratedValueSet variable="wage-inertia"><value value="0.5197"/></enumeratedValueSet><enumeratedValueSet variable="return-mode"><value value="&quot;wage + spread&quot;"/></enumeratedValueSet><enumeratedValueSet variable="return-spread"><value value="0.019"/></enumeratedValueSet><enumeratedValueSet variable="migration-scenario"><value value="&quot;16.4 (IPSS)&quot;"/></enumeratedValueSet><enumeratedValueSet variable="female-participation"><value value="&quot;gradual (base)&quot;"/></enumeratedValueSet></experiment></experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
