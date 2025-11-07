;; title: tenant-screener
;; version: 1.0.0
;; summary: Rental property platform conducting background checks, credit verification, and rental history validation
;; description: Conduct background checks, verify credit history, validate rental references, assess risk scores, and generate screening reports

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-completed (err u103))
(define-constant err-invalid-score (err u104))
(define-constant err-screening-not-started (err u105))

;; Screening status
(define-constant status-pending u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)
(define-constant status-approved u4)
(define-constant status-rejected u5)

;; Risk levels
(define-constant risk-low u1)
(define-constant risk-medium u2)
(define-constant risk-high u3)

;; data vars
(define-data-var screening-counter uint u0)
(define-data-var background-check-counter uint u0)
(define-data-var credit-report-counter uint u0)
(define-data-var rental-history-counter uint u0)

;; data maps
;; Screening requests
(define-map screening-requests
  { screening-id: uint }
  {
    tenant-name-hash: (string-ascii 64),
    requested-by: principal,
    requested-block: uint,
    status: uint,
    background-check-completed: bool,
    credit-check-completed: bool,
    rental-history-completed: bool,
    composite-risk-score: uint,
    approved: bool,
    completed-block: uint
  }
)

;; Background checks
(define-map background-checks
  { check-id: uint }
  {
    screening-id: uint,
    criminal-record-clear: bool,
    identity-verified: bool,
    employment-verified: bool,
    public-records-clear: bool,
    submitted-by: principal,
    submitted-block: uint,
    notes-hash: (string-ascii 64)
  }
)

;; Credit reports
(define-map credit-reports
  { report-id: uint }
  {
    screening-id: uint,
    credit-score: uint,
    payment-history-score: uint,
    debt-to-income-ratio: uint,
    financial-risk-level: uint,
    submitted-by: principal,
    submitted-block: uint,
    report-hash: (string-ascii 64)
  }
)

;; Rental history
(define-map rental-histories
  { history-id: uint }
  {
    screening-id: uint,
    previous-landlord-verified: bool,
    payment-history-clear: bool,
    eviction-record-found: bool,
    lease-violations: uint,
    rental-years: uint,
    submitted-by: principal,
    submitted-block: uint,
    reference-hash: (string-ascii 64)
  }
)

;; Risk assessments
(define-map risk-assessments
  { screening-id: uint }
  {
    background-risk: uint,
    credit-risk: uint,
    rental-risk: uint,
    composite-score: uint,
    recommendation: uint,
    assessed-block: uint
  }
)

;; public functions

;; Initiate tenant screening
(define-public (initiate-screening (tenant-name-hash (string-ascii 64)))
  (let
    (
      (screening-id (+ (var-get screening-counter) u1))
    )
    (map-set screening-requests
      { screening-id: screening-id }
      {
        tenant-name-hash: tenant-name-hash,
        requested-by: tx-sender,
        requested-block: block-height,
        status: status-in-progress,
        background-check-completed: false,
        credit-check-completed: false,
        rental-history-completed: false,
        composite-risk-score: u0,
        approved: false,
        completed-block: u0
      }
    )
    (var-set screening-counter screening-id)
    (ok screening-id)
  )
)

;; Submit background check
(define-public (submit-background-check 
  (screening-id uint) 
  (criminal-clear bool) 
  (identity-verified bool) 
  (employment-verified bool) 
  (public-records-clear bool) 
  (notes-hash (string-ascii 64)))
  (let
    (
      (check-id (+ (var-get background-check-counter) u1))
      (screening (unwrap! (map-get? screening-requests { screening-id: screening-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get requested-by screening))) err-unauthorized)
    (asserts! (not (get background-check-completed screening)) err-already-completed)
    
    (map-set background-checks
      { check-id: check-id }
      {
        screening-id: screening-id,
        criminal-record-clear: criminal-clear,
        identity-verified: identity-verified,
        employment-verified: employment-verified,
        public-records-clear: public-records-clear,
        submitted-by: tx-sender,
        submitted-block: block-height,
        notes-hash: notes-hash
      }
    )
    
    (map-set screening-requests
      { screening-id: screening-id }
      (merge screening { background-check-completed: true })
    )
    
    (var-set background-check-counter check-id)
    (try! (check-and-calculate-risk screening-id))
    (ok check-id)
  )
)

;; Submit credit report
(define-public (submit-credit-report 
  (screening-id uint) 
  (credit-score uint) 
  (payment-history-score uint) 
  (debt-to-income-ratio uint) 
  (financial-risk-level uint) 
  (report-hash (string-ascii 64)))
  (let
    (
      (report-id (+ (var-get credit-report-counter) u1))
      (screening (unwrap! (map-get? screening-requests { screening-id: screening-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get requested-by screening))) err-unauthorized)
    (asserts! (not (get credit-check-completed screening)) err-already-completed)
    (asserts! (<= credit-score u850) err-invalid-score)
    
    (map-set credit-reports
      { report-id: report-id }
      {
        screening-id: screening-id,
        credit-score: credit-score,
        payment-history-score: payment-history-score,
        debt-to-income-ratio: debt-to-income-ratio,
        financial-risk-level: financial-risk-level,
        submitted-by: tx-sender,
        submitted-block: block-height,
        report-hash: report-hash
      }
    )
    
    (map-set screening-requests
      { screening-id: screening-id }
      (merge screening { credit-check-completed: true })
    )
    
    (var-set credit-report-counter report-id)
    (try! (check-and-calculate-risk screening-id))
    (ok report-id)
  )
)

;; Submit rental history
(define-public (submit-rental-history 
  (screening-id uint) 
  (landlord-verified bool) 
  (payment-clear bool) 
  (eviction-found bool) 
  (lease-violations uint) 
  (rental-years uint) 
  (reference-hash (string-ascii 64)))
  (let
    (
      (history-id (+ (var-get rental-history-counter) u1))
      (screening (unwrap! (map-get? screening-requests { screening-id: screening-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get requested-by screening))) err-unauthorized)
    (asserts! (not (get rental-history-completed screening)) err-already-completed)
    
    (map-set rental-histories
      { history-id: history-id }
      {
        screening-id: screening-id,
        previous-landlord-verified: landlord-verified,
        payment-history-clear: payment-clear,
        eviction-record-found: eviction-found,
        lease-violations: lease-violations,
        rental-years: rental-years,
        submitted-by: tx-sender,
        submitted-block: block-height,
        reference-hash: reference-hash
      }
    )
    
    (map-set screening-requests
      { screening-id: screening-id }
      (merge screening { rental-history-completed: true })
    )
    
    (var-set rental-history-counter history-id)
    (try! (check-and-calculate-risk screening-id))
    (ok history-id)
  )
)

;; Approve or reject screening
(define-public (approve-screening (screening-id uint) (approved bool))
  (let
    (
      (screening (unwrap! (map-get? screening-requests { screening-id: screening-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status screening) status-completed) err-screening-not-started)
    
    (map-set screening-requests
      { screening-id: screening-id }
      (merge screening 
        { 
          approved: approved,
          status: (if approved status-approved status-rejected)
        }
      )
    )
    (ok true)
  )
)

;; read only functions

(define-read-only (get-screening-status (screening-id uint))
  (ok (map-get? screening-requests { screening-id: screening-id }))
)

(define-read-only (get-background-check (check-id uint))
  (ok (map-get? background-checks { check-id: check-id }))
)

(define-read-only (get-credit-report (report-id uint))
  (ok (map-get? credit-reports { report-id: report-id }))
)

(define-read-only (get-rental-history (history-id uint))
  (ok (map-get? rental-histories { history-id: history-id }))
)

(define-read-only (get-risk-score (screening-id uint))
  (ok (map-get? risk-assessments { screening-id: screening-id }))
)

(define-read-only (get-screening-counter)
  (ok (var-get screening-counter))
)

(define-read-only (get-screening-report (screening-id uint))
  (let
    (
      (screening (map-get? screening-requests { screening-id: screening-id }))
      (risk (map-get? risk-assessments { screening-id: screening-id }))
    )
    (ok { screening: screening, risk-assessment: risk })
  )
)

;; private functions

;; Calculate risk and complete screening if all checks done
(define-private (check-and-calculate-risk (screening-id uint))
  (let
    (
      (screening (unwrap! (map-get? screening-requests { screening-id: screening-id }) err-not-found))
    )
    (if (and 
      (get background-check-completed screening)
      (get credit-check-completed screening)
      (get rental-history-completed screening)
    )
      (begin
        (unwrap! (calculate-composite-risk screening-id) (err u999))
        (map-set screening-requests
          { screening-id: screening-id }
          (merge screening 
            { 
              status: status-completed,
              completed-block: block-height
            }
          )
        )
        (ok true)
      )
      (ok false)
    )
  )
)

;; Calculate composite risk score
(define-private (calculate-composite-risk (screening-id uint))
  (let
    (
      (background-risk (calculate-background-risk screening-id))
      (credit-risk (calculate-credit-risk screening-id))
      (rental-risk (calculate-rental-risk screening-id))
      (composite (/ (+ (+ background-risk credit-risk) rental-risk) u3))
    )
    (map-set risk-assessments
      { screening-id: screening-id }
      {
        background-risk: background-risk,
        credit-risk: credit-risk,
        rental-risk: rental-risk,
        composite-score: composite,
        recommendation: (if (<= composite risk-low) risk-low (if (<= composite risk-medium) risk-medium risk-high)),
        assessed-block: block-height
      }
    )
    (ok composite)
  )
)

;; Calculate background risk
(define-private (calculate-background-risk (screening-id uint))
  (let
    (
      (check (default-to 
        { screening-id: u0, criminal-record-clear: false, identity-verified: false, employment-verified: false, public-records-clear: false, submitted-by: contract-owner, submitted-block: u0, notes-hash: "" }
        (map-get? background-checks { check-id: (var-get background-check-counter) })
      ))
      (score (+ 
        (if (get criminal-record-clear check) u0 u3)
        (if (get identity-verified check) u0 u1)
        (if (get employment-verified check) u0 u1)
        (if (get public-records-clear check) u0 u2)
      ))
    )
    (if (<= score u2) risk-low (if (<= score u4) risk-medium risk-high))
  )
)

;; Calculate credit risk
(define-private (calculate-credit-risk (screening-id uint))
  (let
    (
      (report (default-to 
        { screening-id: u0, credit-score: u0, payment-history-score: u0, debt-to-income-ratio: u100, financial-risk-level: risk-high, submitted-by: contract-owner, submitted-block: u0, report-hash: "" }
        (map-get? credit-reports { report-id: (var-get credit-report-counter) })
      ))
    )
    (get financial-risk-level report)
  )
)

;; Calculate rental risk
(define-private (calculate-rental-risk (screening-id uint))
  (let
    (
      (history (default-to 
        { screening-id: u0, previous-landlord-verified: false, payment-history-clear: false, eviction-record-found: true, lease-violations: u10, rental-years: u0, submitted-by: contract-owner, submitted-block: u0, reference-hash: "" }
        (map-get? rental-histories { history-id: (var-get rental-history-counter) })
      ))
      (score (+ 
        (if (get previous-landlord-verified history) u0 u1)
        (if (get payment-history-clear history) u0 u2)
        (if (get eviction-record-found history) u3 u0)
        (if (> (get lease-violations history) u2) u2 u0)
      ))
    )
    (if (<= score u2) risk-low (if (<= score u4) risk-medium risk-high))
  )
)

