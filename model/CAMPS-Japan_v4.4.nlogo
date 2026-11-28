;; Baseline revision 2026-11-09: firm entry and exit after setup are fully
;; endogenous. Historical covered-establishment counts are validation data only.
extensions [array]

globals [
  entrant-schedule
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
  [ ;; 2009-2018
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

]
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
  ][
    ;; 100% 官方一手厚生年金被用者基本手当受给率（FY2009: 2.22%，绝无人为常数乘数折算）
    set initial-young-unemp 4.29   ;; MHLW 官方受给率基准青年初始值 (加权总失业率严格等于 2.22%)
    set initial-old-unemp   2.05   ;; MHLW 官方受给率基准中老年初始值 (加权总失业率严格等于 2.22%)
  ]

  let initial-young-emp-rate 1 - (initial-young-unemp / 100)
  let initial-old-emp-rate 1 - (initial-old-unemp / 100)
  let young-workers households with [age < retirement-age and young? and covered?]
  let old-workers households with [age < retirement-age and not young? and covered?]

  ask households with [age >= retirement-age] [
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
    let u0 count households with [covered? and not employed? and age < retirement-age]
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
  let labour-force households with [age < retirement-age and covered?]
  let unemployed-labour-force labour-force with [not employed?]

  let young-labour-force households with [age <= youth-age-limit and age < retirement-age and covered?]
  let old-labour-force households with [age > youth-age-limit and age < retirement-age and covered?]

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
let historical-retirees-count (ifelse-value simulation-period = "2009-2018" [137 + 25] [75]) * n*   ;; 2009: plus the 25 non-insured old-age right holders aged 60-64 (special benefit)   ;; full-career old-age right holders at the start of each window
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
  count households with [covered? and age < retirement-age]
set initial-total-loans sum [debt] of firms
set previous-year-pension-balance [pension-balance] of one-of governments
set annual-pension-growth 0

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
  let contributors households with [employed? and covered? and age < retirement-age]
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
      set production-target production-target * (1 + 0.5 * growth)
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

  let covered-labour-force households with [covered? and age < retirement-age]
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
  let potential-workforce count households with [age < retirement-age]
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
    if [age] of w >= retirement-age [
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
  ][
  if ticks < length wage-increase-rates [
  let g item ticks wage-increase-rates   ;; g 是本季度增长率，例如 0.003 代表 +0.3%
  set wage-offer wage-offer * (1 + g)
  ]
  ]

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
  let seekers households with [just-laid-off? = true and covered? and age < retirement-age and not employed?]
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
  let unemployed-workers households with [age < retirement-age and not employed? and covered?]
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
  if age >= retirement-age and employed? [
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
        if age < retirement-age [ set pension pension * special-benefit-share ]   ;; special benefit (ages 60-64, 2009-2018): 1 = paid in full (baseline); sensitivity only
      ][
        set pension 0
      ]
      set income pension + interest-income
    ][

      set income  interest-income


    ]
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
    set actual-consumption consumed
    set savings savings + income - consumed
  ]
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
          if any? tmpl [ repeat k [ ask one-of tmpl [ hatch 1 [ set age lo + random 20  set employed? false  set employer nobody  set covered? false  set initial-category3? false  set policy-eligible? false  set color red ] ] ] ]
        ][
          ifelse hi >= retirement-age [
            let tmpl households with [age >= lo and age < hi]
            if any? tmpl [ repeat k [ ask one-of tmpl [ hatch 1 [ set age lo + random 20  set employed? false  set employer nobody  set covered? false  set pool-origin "exit"  set initial-category3? false  set policy-eligible? false  set color gray ] ] ] ]
          ][
            let pool households with [not covered? and age >= lo and age < hi]
            let from-pool n-of (min list k count pool) pool
            ask from-pool [ set joiners lput self joiners ]
            let extra k - count from-pool
            let tmpl households with [covered? and age >= lo and age < hi]
            if extra > 0 and any? tmpl [ repeat extra [ ask one-of tmpl [ hatch 1 [ set age lo + random 20  set employed? false  set employer nobody  set covered? false  set initial-category3? false  set policy-eligible? false  set joiners lput self joiners ] ] ] ]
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
  let lf count households with [covered? and age < retirement-age]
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

  let contributors households with [employed? and covered? and age < retirement-age]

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
  let old-workers households with [age > youth-age-limit and age < retirement-age and covered?]
  let unemployed-young young-workers with [not employed?]
  let unemployed-old old-workers with [not employed?]
  let total-unemployed households with [age < retirement-age and not employed? and covered?]
  set young-unemployment ifelse-value (count young-workers > 0)
    [count unemployed-young / count young-workers] [0]
  set old-unemployment ifelse-value (count old-workers > 0)
    [count unemployed-old / count old-workers] [0]
  set total-unemployment ifelse-value (count young-workers + count old-workers > 0)
    [count total-unemployed / (count young-workers + count old-workers)] [0]

  let labour-force count households with [age < retirement-age and covered?]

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
"1994-2003" "2009-2018" "1994-2003 uniform" "1994-2003 Japan total" "1994-2003 India" "1994-2003 China" "1994-2003 Finland"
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
</experiments>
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
