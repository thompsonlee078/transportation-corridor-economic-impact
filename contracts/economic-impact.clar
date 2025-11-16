;; Transportation Corridor Economic Impact Analysis Smart Contract
;; Manages project analysis, benefit-cost calculations, and impact metrics

(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-INSUFFICIENT-DATA (err u103))

(define-data-var analysis-counter uint u0)
(define-data-var owner principal tx-sender)

(define-map analyses 
  { id: uint }
  { corridor-name: (string-ascii 128),
    investment-cost: uint,
    projected-jobs: uint,
    annual-tax-revenue: uint,
    benefit-cost-ratio: uint,
    analysis-period: uint,
    created-by: principal,
    timestamp: uint }
)

(define-map analysis-metrics
  { analysis-id: uint }
  { gdp-impact: uint,
    employment-multiplier: uint,
    cost-savings: uint,
    accessibility-improvement: uint }
)

(define-public (submit-analysis (corridor-name (string-ascii 128)) 
                                (investment uint) 
                                (jobs uint) 
                                (tax-revenue uint))
  (let ((analysis-id (var-get analysis-counter)))
    (map-insert analyses
      { id: analysis-id }
      { corridor-name: corridor-name,
        investment-cost: investment,
        projected-jobs: jobs,
        annual-tax-revenue: tax-revenue,
        benefit-cost-ratio: (if (> investment u0) (/ tax-revenue investment) u0),
        analysis-period: u30,
        created-by: tx-sender,
        timestamp: u0 })
    (var-set analysis-counter (+ analysis-id u1))
    (ok analysis-id)))

(define-public (record-metrics (analysis-id uint) 
                              (gdp-impact uint)
                              (employment-multiplier uint)
                              (cost-savings uint)
                              (accessibility uint))
  (let ((analysis (map-get? analyses { id: analysis-id })))
    (if (is-some analysis)
      (begin
        (map-insert analysis-metrics
          { analysis-id: analysis-id }
          { gdp-impact: gdp-impact,
            employment-multiplier: employment-multiplier,
            cost-savings: cost-savings,
            accessibility-improvement: accessibility })
        (ok true))
      ERR-NOT-FOUND)))

(define-read-only (get-analysis (analysis-id uint))
  (map-get? analyses { id: analysis-id }))

(define-read-only (get-metrics (analysis-id uint))
  (map-get? analysis-metrics { analysis-id: analysis-id }))

(define-read-only (get-analysis-count)
  (var-get analysis-counter))

(define-read-only (calculate-roi (analysis-id uint))
  (let ((analysis (map-get? analyses { id: analysis-id }))
        (metrics (map-get? analysis-metrics { analysis-id: analysis-id })))
    (if (and (is-some analysis) (is-some metrics))
      (let ((a (unwrap-panic analysis))
            (m (unwrap-panic metrics)))
        (ok (/ (* (get annual-tax-revenue a) (get analysis-period a)) (get investment-cost a))))
      ERR-INSUFFICIENT-DATA)))

