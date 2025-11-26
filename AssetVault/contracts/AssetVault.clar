;; AssetVault - Decentralized Digital Asset Storage Platform
;; A decentralized vault system for storing and managing tokenized digital assets on Stacks blockchain

;; Constants
(define-constant vault-administrator tx-sender)
(define-constant err-administrator-only (err u800))
(define-constant err-invalid-storage-amount (err u801))
(define-constant err-invalid-security-rating (err u802))
(define-constant err-permission-denied (err u803))
(define-constant err-already-registered (err u804))
(define-constant err-not-registered (err u805))

;; Data Variables
(define-data-var base-storage-fee uint u1000) ;; Base storage fee in micro-units
(define-data-var security-premium uint u150) ;; 1.5x security factor (150%)
(define-data-var custodian-count uint u0)

;; Data Maps
(define-map fee-schedules
  { schedule-block: uint }
  {
    bronze-tier: uint,
    silver-tier: uint,
    gold-tier: uint,
    security-rating: uint,
    timestamp: uint
  }
)

(define-map vault-custodians
  { custodian: principal }
  { is-active: bool, assets-managed: uint }
)

(define-map depositor-preferences
  { depositor: principal }
  {
    allocation-limit: uint,
    auto-deposit: bool,
    storage-tier: (string-ascii 10)
  }
)

(define-map asset-records
  { asset-id: (buff 32) }
  {
    owner: principal,
    storage-units: uint,
    tier-classification: (string-ascii 10),
    deposit-block: uint,
    secured: bool
  }
)

;; Read-only functions

(define-read-only (get-current-fee-schedule)
  (let ((current-block stacks-block-height))
    (default-to
      {
        bronze-tier: (var-get base-storage-fee),
        silver-tier: (* (var-get base-storage-fee) u2),
        gold-tier: (* (var-get base-storage-fee) u3),
        security-rating: u50,
        timestamp: u0
      }
      (map-get? fee-schedules { schedule-block: current-block })
    )
  )
)

(define-read-only (get-fee-by-tier (tier-classification (string-ascii 10)))
  (let ((fees (get-current-fee-schedule)))
    (if (is-eq tier-classification "basic")
      (ok (get bronze-tier fees))
      (if (is-eq tier-classification "standard")
        (ok (get silver-tier fees))
        (if (is-eq tier-classification "premium")
          (ok (get gold-tier fees))
          (ok (get silver-tier fees))
        )
      )
    )
  )
)

(define-read-only (get-depositor-preferences (depositor principal))
  (default-to
    {
      allocation-limit: u10000000,
      auto-deposit: false,
      storage-tier: "standard"
    }
    (map-get? depositor-preferences { depositor: depositor })
  )
)

(define-read-only (calculate-total-storage-cost (tier-classification (string-ascii 10)) (quantity uint))
  (let ((storage-fee (unwrap! (get-fee-by-tier tier-classification) (err u0))))
    (ok (* storage-fee quantity))
  )
)

(define-read-only (get-security-rating)
  (ok (get security-rating (get-current-fee-schedule)))
)

(define-read-only (check-custodian-status (custodian-address principal))
  (match (map-get? vault-custodians { custodian: custodian-address })
    custodian-info (ok (get is-active custodian-info))
    (ok false)
  )
)

;; Public functions

(define-public (register-as-custodian)
  (let ((existing-custodian (map-get? vault-custodians { custodian: tx-sender })))
    (asserts! (is-none existing-custodian) err-already-registered)
    (map-set vault-custodians
      { custodian: tx-sender }
      { is-active: true, assets-managed: u0 }
    )
    (var-set custodian-count (+ (var-get custodian-count) u1))
    (ok true)
  )
)

(define-public (submit-fee-schedule 
    (bronze uint) 
    (silver uint) 
    (gold uint) 
    (security uint))
  (let ((custodian-info (unwrap! (map-get? vault-custodians { custodian: tx-sender }) err-permission-denied)))
    (asserts! (get is-active custodian-info) err-permission-denied)
    (asserts! (and (> bronze u0) (> silver bronze) (> gold silver)) err-invalid-storage-amount)
    (asserts! (<= security u100) err-invalid-security-rating)
    
    (map-set fee-schedules
      { schedule-block: stacks-block-height }
      {
        bronze-tier: bronze,
        silver-tier: silver,
        gold-tier: gold,
        security-rating: security,
        timestamp: stacks-block-height
      }
    )
    
    (map-set vault-custodians
      { custodian: tx-sender }
      { 
        is-active: true, 
        assets-managed: (+ (get assets-managed custodian-info) u1)
      }
    )
    (ok true)
  )
)

(define-public (configure-depositor-options 
    (limit uint) 
    (auto-buy bool) 
    (tier-classification (string-ascii 10)))
  (begin
    (map-set depositor-preferences
      { depositor: tx-sender }
      {
        allocation-limit: limit,
        auto-deposit: auto-buy,
        storage-tier: tier-classification
      }
    )
    (ok true)
  )
)

(define-public (deposit-asset 
    (asset-id (buff 32)) 
    (tier-classification (string-ascii 10)))
  (let ((storage-fee (unwrap! (get-fee-by-tier tier-classification) err-invalid-storage-amount)))
    (map-set asset-records
      { asset-id: asset-id }
      {
        owner: tx-sender,
        storage-units: storage-fee,
        tier-classification: tier-classification,
        deposit-block: stacks-block-height,
        secured: false
      }
    )
    (ok storage-fee)
  )
)

(define-public (secure-asset (asset-id (buff 32)))
  (let ((asset-info (unwrap! (map-get? asset-records { asset-id: asset-id }) err-not-registered)))
    (asserts! (is-eq (get owner asset-info) tx-sender) err-permission-denied)
    (map-set asset-records
      { asset-id: asset-id }
      (merge asset-info { secured: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (update-base-storage-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender vault-administrator) err-administrator-only)
    (asserts! (> new-fee u0) err-invalid-storage-amount)
    (var-set base-storage-fee new-fee)
    (ok true)
  )
)

(define-public (update-security-premium (new-premium uint))
  (begin
    (asserts! (is-eq tx-sender vault-administrator) err-administrator-only)
    (asserts! (> new-premium u100) err-invalid-storage-amount)
    (var-set security-premium new-premium)
    (ok true)
  )
)

(define-public (deactivate-custodian (custodian principal))
  (begin
    (asserts! (is-eq tx-sender vault-administrator) err-administrator-only)
    (let ((custodian-info (unwrap! (map-get? vault-custodians { custodian: custodian }) err-not-registered)))
      (map-set vault-custodians
        { custodian: custodian }
        (merge custodian-info { is-active: false })
      )
      (ok true)
    )
  )
)