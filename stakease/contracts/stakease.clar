;; Automated Royalty Distribution Smart Contract

;; Error Constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-WORK (err u101))
(define-constant ERR-INVALID-STAKEHOLDER (err u102))
(define-constant ERR-INVALID-SHARE (err u103))
(define-constant ERR-SHARES-EXCEED-100 (err u104))
(define-constant ERR-INSUFFICIENT-FUNDS (err u105))
(define-constant ERR-TRANSFER-FAILED (err u106))

;; Data Maps
(define-map creative-works uint 
  { 
    creator: principal,
    title: (string-ascii 100),
    rate: uint,
    total-revenue: uint,
    holder-count: uint
  }
)

(define-map rights-holders 
  { work-id: uint, holder: principal } 
  { share-percent: uint }
)

(define-map pending-payments principal uint)

;; Contract Variables
(define-data-var counter uint u0)
(define-data-var admin principal tx-sender)

;; Read-only functions
(define-read-only (get-creative-work-details (work-id uint))
  (map-get? creative-works work-id)
)

(define-read-only (get-rights-holder-share (work-id uint) (holder principal))
  (map-get? rights-holders { work-id: work-id, holder: holder })
)

(define-read-only (get-pending-payments (wallet principal))
  (default-to u0 (map-get? pending-payments wallet))
)

;; Public functions
(define-public (register-creative-work (title (string-ascii 100)) (rate uint))
  (let 
    (
      (work-id (var-get counter))
    )
    (asserts! (< rate u101) (err ERR-INVALID-SHARE))
    (map-set creative-works work-id
      {
        creator: tx-sender,
        title: title,
        rate: rate,
        total-revenue: u0,
        holder-count: u1
      }
    )
    ;; Set creator as initial rights holder
    (map-set rights-holders 
      { work-id: work-id, holder: tx-sender }
      { share-percent: u100 }
    )
    (var-set counter (+ work-id u1))
    (ok work-id)
  )
)

(define-public (add-rights-holder (work-id uint) (holder principal) (share-percent uint))
  (let
    (
      (work (unwrap! (map-get? creative-works work-id) (err ERR-INVALID-WORK)))
      (creator-stake (unwrap! (get-rights-holder-share work-id (get creator work)) (err ERR-INVALID-WORK)))
    )
    (asserts! (is-eq (get creator work) tx-sender) (err ERR-NOT-AUTHORIZED))
    (asserts! (< share-percent u101) (err ERR-INVALID-SHARE))
    (asserts! (>= (get share-percent creator-stake) share-percent) (err ERR-SHARES-EXCEED-100))
    
    ;; Update creator's ownership percentage
    (map-set rights-holders 
      { work-id: work-id, holder: (get creator work) }
      { share-percent: (- (get share-percent creator-stake) share-percent) }
    )
    
    ;; Add new rights holder
    (map-set rights-holders 
      { work-id: work-id, holder: holder }
      { share-percent: share-percent }
    )
    
    ;; Update creative work rights holder count
    (map-set creative-works work-id
      (merge work { holder-count: (+ (get holder-count work) u1) })
    )
    
    (ok true)
  )
)

(define-public (distribute-commission (work-id uint) (amount uint))
  (let
    (
      (work (unwrap! (map-get? creative-works work-id) (err ERR-INVALID-WORK)))
      (commission (/ (* amount (get rate work)) u100))
    )
    (asserts! (>= (stx-get-balance tx-sender) commission) (err ERR-INSUFFICIENT-FUNDS))
    
    ;; Transfer commission to contract
    (match (stx-transfer? commission tx-sender (as-contract tx-sender))
      success
        (begin
          ;; Update creative work cumulative revenue
          (map-set creative-works work-id
            (merge work { total-revenue: (+ (get total-revenue work) commission) })
          )
          
          ;; Distribute to rights holders
          (match (allocate-payment work-id (get creator work) commission)
            share-success (ok commission)
            share-error (err ERR-TRANSFER-FAILED)
          )
        )
      error (err ERR-TRANSFER-FAILED)
    )
  )
)

(define-public (withdraw-payments)
  (let
    (
      (balance (get-pending-payments tx-sender))
    )
    (asserts! (> balance u0) (err ERR-INSUFFICIENT-FUNDS))
    (map-set pending-payments tx-sender u0)
    (match (as-contract (stx-transfer? balance (as-contract tx-sender) tx-sender))
      success (ok balance)
      error (err ERR-TRANSFER-FAILED)
    )
  )
)

;; Private functions
(define-private (allocate-payment (work-id uint) (holder principal) (amount uint))
  (let
    (
      (stake (unwrap! (get-rights-holder-share work-id holder) (err ERR-INVALID-STAKEHOLDER)))
      (share (/ (* amount (get share-percent stake)) u100))
    )
    (map-set pending-payments 
      holder
      (+ (get-pending-payments holder) share)
    )
    (ok true)
  )
)

;; Initialize contract
(begin
  (var-set counter u0)
  (var-set admin tx-sender)
)