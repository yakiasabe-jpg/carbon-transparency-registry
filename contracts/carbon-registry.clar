;; Carbon Transparency Registry
;; A blockchain-based system for tracking corporate carbon emissions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-not-registered (err u105))
(define-constant err-not-verifier (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-invalid-period (err u108))

;; Data Variables
(define-data-var total-companies uint u0)
(define-data-var total-reports uint u0)
(define-data-var registry-active bool true)

;; Data Maps

;; Company registration data
(define-map companies
  { company-id: uint }
  {
    name: (string-ascii 100),
    wallet: principal,
    registration-block: uint,
    active: bool,
    verified: bool,
    industry: (string-ascii 50),
    country: (string-ascii 50)
  }
)

;; Map principal to company ID
(define-map company-wallets
  { wallet: principal }
  { company-id: uint }
)

;; Emissions reports by company and period
(define-map emissions-reports
  { company-id: uint, period: uint }
  {
    scope-1-emissions: uint,
    scope-2-emissions: uint,
    scope-3-emissions: uint,
    reporting-year: uint,
    reporting-quarter: uint,
    submission-block: uint,
    verified: bool,
    verifier: (optional principal),
    verification-block: (optional uint),
    notes: (string-ascii 200)
  }
)

;; Track reporting periods per company
(define-map company-periods
  { company-id: uint }
  { current-period: uint }
)

;; Authorized verifiers
(define-map verifiers
  { verifier: principal }
  {
    authorized: bool,
    authorization-block: uint,
    verified-count: uint
  }
)

;; Aggregate emissions tracking
(define-map company-totals
  { company-id: uint }
  {
    total-scope-1: uint,
    total-scope-2: uint,
    total-scope-3: uint,
    report-count: uint,
    last-report-block: uint
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-verifier (verifier principal))
  (match (map-get? verifiers { verifier: verifier })
    verifier-data (get authorized verifier-data)
    false
  )
)

(define-private (get-company-id-by-wallet (wallet principal))
  (match (map-get? company-wallets { wallet: wallet })
    company-data (some (get company-id company-data))
    none
  )
)

(define-private (company-exists (company-id uint))
  (is-some (map-get? companies { company-id: company-id }))
)

(define-private (update-company-totals 
  (company-id uint) 
  (scope-1 uint) 
  (scope-2 uint) 
  (scope-3 uint)
  (report-block uint))
  (let
    (
      (current-totals (default-to 
        { total-scope-1: u0, total-scope-2: u0, total-scope-3: u0, report-count: u0, last-report-block: u0 }
        (map-get? company-totals { company-id: company-id })
      ))
    )
    (map-set company-totals
      { company-id: company-id }
      {
        total-scope-1: (+ (get total-scope-1 current-totals) scope-1),
        total-scope-2: (+ (get total-scope-2 current-totals) scope-2),
        total-scope-3: (+ (get total-scope-3 current-totals) scope-3),
        report-count: (+ (get report-count current-totals) u1),
        last-report-block: report-block
      }
    )
  )
)

(define-private (increment-company-period (company-id uint))
  (let
    (
      (current-data (default-to 
        { current-period: u0 }
        (map-get? company-periods { company-id: company-id })
      ))
      (next-period (+ (get current-period current-data) u1))
    )
    (map-set company-periods
      { company-id: company-id }
      { current-period: next-period }
    )
    next-period
  )
)

;; Public Functions

;; Register a new company
(define-public (register-company 
  (name (string-ascii 100))
  (industry (string-ascii 50))
  (country (string-ascii 50)))
  (let
    (
      (company-id (+ (var-get total-companies) u1))
      (wallet tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (var-get registry-active) err-unauthorized)
    (asserts! (is-none (get-company-id-by-wallet wallet)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-data)
    (asserts! (> (len industry) u0) err-invalid-data)
    (asserts! (> (len country) u0) err-invalid-data)
    
    (map-set companies
      { company-id: company-id }
      {
        name: name,
        wallet: wallet,
        registration-block: current-block,
        active: true,
        verified: false,
        industry: industry,
        country: country
      }
    )
    
    (map-set company-wallets
      { wallet: wallet }
      { company-id: company-id }
    )
    
    (map-set company-periods
      { company-id: company-id }
      { current-period: u0 }
    )
    
    (var-set total-companies company-id)
    (ok company-id)
  )
)

;; Submit emissions report
(define-public (submit-emissions-report
  (scope-1-emissions uint)
  (scope-2-emissions uint)
  (scope-3-emissions uint)
  (reporting-year uint)
  (reporting-quarter uint)
  (notes (string-ascii 200)))
  (let
    (
      (company-id-opt (get-company-id-by-wallet tx-sender))
      (company-id (unwrap! company-id-opt err-not-registered))
      (company-data (unwrap! (map-get? companies { company-id: company-id }) err-not-found))
      (period (increment-company-period company-id))
      (current-block stacks-block-height)
    )
    (asserts! (get active company-data) err-unauthorized)
    (asserts! (and (>= reporting-quarter u1) (<= reporting-quarter u4)) err-invalid-data)
    (asserts! (> reporting-year u2020) err-invalid-data)
    
    (map-set emissions-reports
      { company-id: company-id, period: period }
      {
        scope-1-emissions: scope-1-emissions,
        scope-2-emissions: scope-2-emissions,
        scope-3-emissions: scope-3-emissions,
        reporting-year: reporting-year,
        reporting-quarter: reporting-quarter,
        submission-block: current-block,
        verified: false,
        verifier: none,
        verification-block: none,
        notes: notes
      }
    )
    
    (update-company-totals company-id scope-1-emissions scope-2-emissions scope-3-emissions current-block)
    (var-set total-reports (+ (var-get total-reports) u1))
    (ok period)
  )
)

;; Verify an emissions report
(define-public (verify-report (company-id uint) (period uint))
  (let
    (
      (report (unwrap! 
        (map-get? emissions-reports { company-id: company-id, period: period })
        err-not-found
      ))
      (verifier-data (unwrap! 
        (map-get? verifiers { verifier: tx-sender })
        err-not-verifier
      ))
      (current-block stacks-block-height)
    )
    (asserts! (get authorized verifier-data) err-not-verifier)
    (asserts! (not (get verified report)) err-already-verified)
    
    (map-set emissions-reports
      { company-id: company-id, period: period }
      (merge report {
        verified: true,
        verifier: (some tx-sender),
        verification-block: (some current-block)
      })
    )
    
    (map-set verifiers
      { verifier: tx-sender }
      (merge verifier-data {
        verified-count: (+ (get verified-count verifier-data) u1)
      })
    )
    
    (ok true)
  )
)

;; Authorize a verifier (owner only)
(define-public (authorize-verifier (verifier principal))
  (let
    (
      (current-block stacks-block-height)
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (is-eq verifier contract-owner)) err-invalid-data)
    
    (map-set verifiers
      { verifier: verifier }
      {
        authorized: true,
        authorization-block: current-block,
        verified-count: u0
      }
    )
    (ok true)
  )
)

;; Revoke verifier authorization (owner only)
(define-public (revoke-verifier (verifier principal))
  (let
    (
      (verifier-data (unwrap! 
        (map-get? verifiers { verifier: verifier })
        err-not-found
      ))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set verifiers
      { verifier: verifier }
      (merge verifier-data { authorized: false })
    )
    (ok true)
  )
)

;; Update company verification status (owner only)
(define-public (verify-company (company-id uint))
  (let
    (
      (company-data (unwrap! 
        (map-get? companies { company-id: company-id })
        err-not-found
      ))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set companies
      { company-id: company-id }
      (merge company-data { verified: true })
    )
    (ok true)
  )
)

;; Deactivate a company (owner only)
(define-public (deactivate-company (company-id uint))
  (let
    (
      (company-data (unwrap! 
        (map-get? companies { company-id: company-id })
        err-not-found
      ))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set companies
      { company-id: company-id }
      (merge company-data { active: false })
    )
    (ok true)
  )
)

;; Toggle registry active status (owner only)
(define-public (toggle-registry-status)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set registry-active (not (var-get registry-active)))
    (ok (var-get registry-active))
  )
)

;; Read-Only Functions

;; Get company information
(define-read-only (get-company-info (company-id uint))
  (map-get? companies { company-id: company-id })
)

;; Get company by wallet
(define-read-only (get-company-by-wallet (wallet principal))
  (match (get-company-id-by-wallet wallet)
    company-id (map-get? companies { company-id: company-id })
    none
  )
)

;; Get emissions report
(define-read-only (get-emissions-report (company-id uint) (period uint))
  (map-get? emissions-reports { company-id: company-id, period: period })
)

;; Get company total emissions
(define-read-only (get-company-total-emissions (company-id uint))
  (map-get? company-totals { company-id: company-id })
)

;; Get latest report period for company
(define-read-only (get-latest-period (company-id uint))
  (match (map-get? company-periods { company-id: company-id })
    period-data (some (get current-period period-data))
    none
  )
)

;; Get latest report for a company
(define-read-only (get-latest-report (company-id uint))
  (match (get-latest-period company-id)
    period (map-get? emissions-reports { company-id: company-id, period: period })
    none
  )
)

;; Check if address is authorized verifier
(define-read-only (is-verifier (verifier principal))
  (is-authorized-verifier verifier)
)

;; Get verifier information
(define-read-only (get-verifier-info (verifier principal))
  (map-get? verifiers { verifier: verifier })
)

;; Get total number of companies
(define-read-only (get-total-companies)
  (ok (var-get total-companies))
)

;; Get total number of reports
(define-read-only (get-total-reports)
  (ok (var-get total-reports))
)

;; Get registry active status
(define-read-only (get-registry-status)
  (ok (var-get registry-active))
)

;; Check if company is registered
(define-read-only (is-company-registered (wallet principal))
  (is-some (get-company-id-by-wallet wallet))
)

;; Get company report count
(define-read-only (get-company-report-count (company-id uint))
  (match (map-get? company-totals { company-id: company-id })
    totals (ok (get report-count totals))
    (ok u0)
  )
)

;; Calculate total emissions across all scopes for a specific report
(define-read-only (get-report-total-emissions (company-id uint) (period uint))
  (match (map-get? emissions-reports { company-id: company-id, period: period })
    report (ok (+ 
      (+ (get scope-1-emissions report) (get scope-2-emissions report))
      (get scope-3-emissions report)
    ))
    err-not-found
  )
)

;; Calculate company's total emissions across all reports and scopes
(define-read-only (get-company-all-time-total (company-id uint))
  (match (map-get? company-totals { company-id: company-id })
    totals (ok (+ 
      (+ (get total-scope-1 totals) (get total-scope-2 totals))
      (get total-scope-3 totals)
    ))
    (ok u0)
  )
)

;; Check if specific report is verified
(define-read-only (is-report-verified (company-id uint) (period uint))
  (match (map-get? emissions-reports { company-id: company-id, period: period })
    report (ok (get verified report))
    err-not-found
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: carbon-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

