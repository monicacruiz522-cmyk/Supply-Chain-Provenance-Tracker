;; Custody Verifier Contract
;; Records custody transfers, validates authorized handlers, and flags counterfeit attempts

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-authorized (err u201))
(define-constant err-handler-not-found (err u202))
(define-constant err-already-registered (err u203))
(define-constant err-transfer-not-found (err u204))
(define-constant err-invalid-product (err u205))
(define-constant err-not-current-custodian (err u206))
(define-constant err-flagged-handler (err u207))
(define-constant err-suspicious-activity (err u208))

;; Handler type constants
(define-constant handler-manufacturer u1)
(define-constant handler-distributor u2)
(define-constant handler-retailer u3)
(define-constant handler-consumer u4)

;; Transfer status constants
(define-constant transfer-pending u1)
(define-constant transfer-confirmed u2)
(define-constant transfer-disputed u3)
(define-constant transfer-flagged u4)

;; Data Variables
(define-data-var handler-counter uint u0)
(define-data-var transfer-counter uint u0)
(define-data-var flag-counter uint u0)

;; Data Maps

;; Authorized handlers
(define-map handlers
  principal
  {
    handler-id: uint,
    handler-type: uint,
    authorized: bool,
    reputation-score: uint,
    total-transfers: uint,
    flagged: bool,
    registered-at: uint
  }
)

;; Product custody
(define-map product-custody
  uint
  {
    product-id: uint,
    current-custodian: principal,
    last-transfer-id: uint,
    total-transfers: uint,
    is-flagged: bool
  }
)

;; Custody transfers
(define-map custody-transfers
  uint
  {
    transfer-id: uint,
    product-id: uint,
    from-handler: principal,
    to-handler: principal,
    location-hash: (optional (buff 32)),
    timestamp: uint,
    status: uint,
    verified: bool
  }
)

;; Product transfer chain
(define-map product-transfers
  uint
  (list 100 uint)
)

;; Handler transfers
(define-map handler-transfers
  principal
  (list 200 uint)
)

;; Counterfeit flags
(define-map counterfeit-flags
  uint
  {
    flag-id: uint,
    product-id: uint,
    flagged-by: principal,
    reason-hash: (buff 32),
    flagged-at: uint,
    resolved: bool
  }
)

;; Product flags
(define-map product-flags
  uint
  (list 20 uint)
)

;; Read-only functions

;; Get handler details
(define-read-only (get-handler (handler principal))
  (map-get? handlers handler)
)

;; Get product custody
(define-read-only (get-product-custody (product-id uint))
  (map-get? product-custody product-id)
)

;; Get transfer details
(define-read-only (get-transfer (transfer-id uint))
  (map-get? custody-transfers transfer-id)
)

;; Get product transfers
(define-read-only (get-product-transfers (product-id uint))
  (default-to (list) (map-get? product-transfers product-id))
)

;; Get handler transfers
(define-read-only (get-handler-transfers (handler principal))
  (default-to (list) (map-get? handler-transfers handler))
)

;; Get counterfeit flag
(define-read-only (get-flag (flag-id uint))
  (map-get? counterfeit-flags flag-id)
)

;; Get product flags
(define-read-only (get-product-flags (product-id uint))
  (default-to (list) (map-get? product-flags product-id))
)

;; Check if handler is authorized
(define-read-only (is-handler-authorized (handler principal))
  (match (map-get? handlers handler)
    handler-data 
      (and (get authorized handler-data) (not (get flagged handler-data)))
    false
  )
)

;; Get total transfers
(define-read-only (get-total-transfers)
  (var-get transfer-counter)
)

;; Check if product is flagged
(define-read-only (is-product-flagged (product-id uint))
  (match (map-get? product-custody product-id)
    custody-data (get is-flagged custody-data)
    false
  )
)

;; Public functions

;; Register handler (owner only)
(define-public (register-handler (handler principal) (handler-type uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? handlers handler)) err-already-registered)
    (asserts! (and (>= handler-type u1) (<= handler-type u4)) err-not-authorized)
    (let
      (
        (handler-id (+ (var-get handler-counter) u1))
      )
      (map-set handlers handler {
        handler-id: handler-id,
        handler-type: handler-type,
        authorized: true,
        reputation-score: u100,
        total-transfers: u0,
        flagged: false,
        registered-at: stacks-block-height
      })
      (var-set handler-counter handler-id)
      (ok handler-id)
    )
  )
)

;; Initialize product custody
(define-public (initialize-custody (product-id uint) (initial-custodian principal))
  (begin
    (asserts! (is-handler-authorized initial-custodian) err-not-authorized)
    (asserts! (is-none (map-get? product-custody product-id)) err-already-registered)
    
    (map-set product-custody product-id {
      product-id: product-id,
      current-custodian: initial-custodian,
      last-transfer-id: u0,
      total-transfers: u0,
      is-flagged: false
    })
    
    (ok true)
  )
)

;; Record custody transfer
(define-public (record-transfer
  (product-id uint)
  (to-handler principal)
  (location-hash (optional (buff 32)))
  )
  (let
    (
      (transfer-id (+ (var-get transfer-counter) u1))
      (caller tx-sender)
      (custody-data (unwrap! (map-get? product-custody product-id) err-invalid-product))
      (from-handler-data (unwrap! (map-get? handlers caller) err-handler-not-found))
      (to-handler-data (unwrap! (map-get? handlers to-handler) err-handler-not-found))
    )
    ;; Validations
    (asserts! (is-eq (get current-custodian custody-data) caller) err-not-current-custodian)
    (asserts! (is-handler-authorized caller) err-not-authorized)
    (asserts! (is-handler-authorized to-handler) err-not-authorized)
    (asserts! (not (get is-flagged custody-data)) err-suspicious-activity)
    
    ;; Create transfer record
    (map-set custody-transfers transfer-id {
      transfer-id: transfer-id,
      product-id: product-id,
      from-handler: caller,
      to-handler: to-handler,
      location-hash: location-hash,
      timestamp: stacks-block-height,
      status: transfer-pending,
      verified: false
    })
    
    ;; Update custody
    (map-set product-custody product-id
      (merge custody-data {
        current-custodian: to-handler,
        last-transfer-id: transfer-id,
        total-transfers: (+ (get total-transfers custody-data) u1)
      })
    )
    
    ;; Add to product transfers
    (map-set product-transfers product-id
      (unwrap-panic (as-max-len?
        (append (get-product-transfers product-id) transfer-id)
        u100
      ))
    )
    
    ;; Update from-handler stats
    (map-set handlers caller
      (merge from-handler-data {
        total-transfers: (+ (get total-transfers from-handler-data) u1)
      })
    )
    
    ;; Add to handler transfers
    (map-set handler-transfers caller
      (unwrap-panic (as-max-len?
        (append (get-handler-transfers caller) transfer-id)
        u200
      ))
    )
    
    (map-set handler-transfers to-handler
      (unwrap-panic (as-max-len?
        (append (get-handler-transfers to-handler) transfer-id)
        u200
      ))
    )
    
    (var-set transfer-counter transfer-id)
    (ok transfer-id)
  )
)

;; Confirm transfer
(define-public (confirm-transfer (transfer-id uint))
  (let
    (
      (caller tx-sender)
      (transfer-data (unwrap! (map-get? custody-transfers transfer-id) err-transfer-not-found))
    )
    (asserts! (is-eq (get to-handler transfer-data) caller) err-not-authorized)
    
    (map-set custody-transfers transfer-id
      (merge transfer-data {
        status: transfer-confirmed,
        verified: true
      })
    )
    
    (ok true)
  )
)

;; Flag counterfeit
(define-public (flag-counterfeit
  (product-id uint)
  (reason-hash (buff 32))
  )
  (let
    (
      (flag-id (+ (var-get flag-counter) u1))
      (caller tx-sender)
      (custody-data (unwrap! (map-get? product-custody product-id) err-invalid-product))
    )
    (asserts! (is-handler-authorized caller) err-not-authorized)
    
    ;; Create flag
    (map-set counterfeit-flags flag-id {
      flag-id: flag-id,
      product-id: product-id,
      flagged-by: caller,
      reason-hash: reason-hash,
      flagged-at: stacks-block-height,
      resolved: false
    })
    
    ;; Update custody
    (map-set product-custody product-id
      (merge custody-data { is-flagged: true })
    )
    
    ;; Add to product flags
    (map-set product-flags product-id
      (unwrap-panic (as-max-len?
        (append (get-product-flags product-id) flag-id)
        u20
      ))
    )
    
    (var-set flag-counter flag-id)
    (ok flag-id)
  )
)

;; Update handler reputation (owner only)
(define-public (update-handler-reputation (handler principal) (new-score uint))
  (let
    (
      (handler-data (unwrap! (map-get? handlers handler) err-handler-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set handlers handler
      (merge handler-data { reputation-score: new-score })
    )
    
    (ok true)
  )
)

;; Flag handler (owner only)
(define-public (flag-handler (handler principal))
  (let
    (
      (handler-data (unwrap! (map-get? handlers handler) err-handler-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set handlers handler
      (merge handler-data { flagged: true })
    )
    
    (ok true)
  )
)

;; Resolve flag (owner only)
(define-public (resolve-flag (flag-id uint))
  (let
    (
      (flag-data (unwrap! (map-get? counterfeit-flags flag-id) err-transfer-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set counterfeit-flags flag-id
      (merge flag-data { resolved: true })
    )
    
    (ok true)
  )
)

;; Revoke handler authorization (owner only)
(define-public (revoke-handler (handler principal))
  (let
    (
      (handler-data (unwrap! (map-get? handlers handler) err-handler-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set handlers handler
      (merge handler-data { authorized: false })
    )
    
    (ok true)
  )
)

;; title: custody-verifier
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

