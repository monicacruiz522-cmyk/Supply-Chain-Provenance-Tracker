;; Product Registry Contract
;; Mints unique product NFTs with metadata hashes, batch IDs, and transfer history

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-product-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-batch (err u104))
(define-constant err-not-product-owner (err u105))
(define-constant err-product-inactive (err u106))
(define-constant err-manufacturer-not-found (err u107))

;; Product status constants
(define-constant status-active u1)
(define-constant status-recalled u2)
(define-constant status-destroyed u3)
(define-constant status-transferred u4)

;; Data Variables
(define-data-var product-counter uint u0)
(define-data-var manufacturer-counter uint u0)
(define-data-var batch-counter uint u0)

;; Data Maps

;; Authorized manufacturers
(define-map manufacturers
  principal
  {
    manufacturer-id: uint,
    authorized: bool,
    total-products: uint,
    registered-at: uint
  }
)

;; Product NFTs
(define-map products
  uint
  {
    product-id: uint,
    manufacturer: principal,
    metadata-hash: (buff 32),
    batch-id: uint,
    current-owner: principal,
    status: uint,
    minted-at: uint,
    last-transfer: uint
  }
)

;; Batch information
(define-map batches
  uint
  {
    batch-id: uint,
    manufacturer: principal,
    product-count: uint,
    metadata-hash: (buff 32),
    created-at: uint
  }
)

;; Product ownership
(define-map product-owners
  uint
  principal
)

;; Transfer history
(define-map transfer-history
  uint
  (list 50 {
    from: principal,
    to: principal,
    timestamp: uint
  })
)

;; Manufacturer products
(define-map manufacturer-products
  principal
  (list 500 uint)
)

;; Batch products
(define-map batch-products
  uint
  (list 200 uint)
)

;; Read-only functions

;; Get manufacturer details
(define-read-only (get-manufacturer (manufacturer principal))
  (map-get? manufacturers manufacturer)
)

;; Get product details
(define-read-only (get-product (product-id uint))
  (map-get? products product-id)
)

;; Get batch details
(define-read-only (get-batch (batch-id uint))
  (map-get? batches batch-id)
)

;; Get product owner
(define-read-only (get-product-owner (product-id uint))
  (map-get? product-owners product-id)
)

;; Get transfer history
(define-read-only (get-transfer-history (product-id uint))
  (default-to (list) (map-get? transfer-history product-id))
)

;; Get manufacturer products
(define-read-only (get-manufacturer-products (manufacturer principal))
  (default-to (list) (map-get? manufacturer-products manufacturer))
)

;; Get batch products
(define-read-only (get-batch-products (batch-id uint))
  (default-to (list) (map-get? batch-products batch-id))
)

;; Check if manufacturer is authorized
(define-read-only (is-manufacturer-authorized (manufacturer principal))
  (match (map-get? manufacturers manufacturer)
    manufacturer-data (get authorized manufacturer-data)
    false
  )
)

;; Get total products
(define-read-only (get-total-products)
  (var-get product-counter)
)

;; Verify product authenticity
(define-read-only (verify-product (product-id uint) (expected-metadata (buff 32)))
  (match (map-get? products product-id)
    product-data
      (and 
        (is-eq (get metadata-hash product-data) expected-metadata)
        (is-eq (get status product-data) status-active)
      )
    false
  )
)

;; Public functions

;; Register manufacturer (owner only)
(define-public (register-manufacturer (manufacturer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? manufacturers manufacturer)) err-already-exists)
    (let
      (
        (manufacturer-id (+ (var-get manufacturer-counter) u1))
      )
      (map-set manufacturers manufacturer {
        manufacturer-id: manufacturer-id,
        authorized: true,
        total-products: u0,
        registered-at: stacks-block-height
      })
      (var-set manufacturer-counter manufacturer-id)
      (ok manufacturer-id)
    )
  )
)

;; Create batch
(define-public (create-batch (metadata-hash (buff 32)))
  (let
    (
      (batch-id (+ (var-get batch-counter) u1))
      (caller tx-sender)
    )
    (asserts! (is-manufacturer-authorized caller) err-not-authorized)
    
    (map-set batches batch-id {
      batch-id: batch-id,
      manufacturer: caller,
      product-count: u0,
      metadata-hash: metadata-hash,
      created-at: stacks-block-height
    })
    
    (var-set batch-counter batch-id)
    (ok batch-id)
  )
)

;; Mint single product NFT
(define-public (mint-product
  (metadata-hash (buff 32))
  (batch-id uint)
  )
  (let
    (
      (product-id (+ (var-get product-counter) u1))
      (caller tx-sender)
      (manufacturer-data (unwrap! (map-get? manufacturers caller) err-manufacturer-not-found))
      (batch-data (unwrap! (map-get? batches batch-id) err-invalid-batch))
    )
    ;; Validations
    (asserts! (is-manufacturer-authorized caller) err-not-authorized)
    (asserts! (is-eq (get manufacturer batch-data) caller) err-not-authorized)
    
    ;; Create product
    (map-set products product-id {
      product-id: product-id,
      manufacturer: caller,
      metadata-hash: metadata-hash,
      batch-id: batch-id,
      current-owner: caller,
      status: status-active,
      minted-at: stacks-block-height,
      last-transfer: stacks-block-height
    })
    
    ;; Set owner
    (map-set product-owners product-id caller)
    
    ;; Initialize transfer history
    (map-set transfer-history product-id (list {
      from: caller,
      to: caller,
      timestamp: stacks-block-height
    }))
    
    ;; Update manufacturer stats
    (map-set manufacturers caller
      (merge manufacturer-data {
        total-products: (+ (get total-products manufacturer-data) u1)
      })
    )
    
    ;; Add to manufacturer products
    (map-set manufacturer-products caller
      (unwrap-panic (as-max-len?
        (append (get-manufacturer-products caller) product-id)
        u500
      ))
    )
    
    ;; Update batch
    (map-set batches batch-id
      (merge batch-data {
        product-count: (+ (get product-count batch-data) u1)
      })
    )
    
    ;; Add to batch products
    (map-set batch-products batch-id
      (unwrap-panic (as-max-len?
        (append (get-batch-products batch-id) product-id)
        u200
      ))
    )
    
    (var-set product-counter product-id)
    (ok product-id)
  )
)

;; Transfer product ownership
(define-public (transfer-product (product-id uint) (recipient principal))
  (let
    (
      (caller tx-sender)
      (product-data (unwrap! (map-get? products product-id) err-product-not-found))
      (current-history (get-transfer-history product-id))
    )
    ;; Validations
    (asserts! (is-eq (get current-owner product-data) caller) err-not-product-owner)
    (asserts! (is-eq (get status product-data) status-active) err-product-inactive)
    
    ;; Update product
    (map-set products product-id
      (merge product-data {
        current-owner: recipient,
        last-transfer: stacks-block-height,
        status: status-transferred
      })
    )
    
    ;; Update owner
    (map-set product-owners product-id recipient)
    
    ;; Add to transfer history
    (map-set transfer-history product-id
      (unwrap-panic (as-max-len?
        (append current-history {
          from: caller,
          to: recipient,
          timestamp: stacks-block-height
        })
        u50
      ))
    )
    
    (ok true)
  )
)

;; Update product status (manufacturer only)
(define-public (update-product-status (product-id uint) (new-status uint))
  (let
    (
      (caller tx-sender)
      (product-data (unwrap! (map-get? products product-id) err-product-not-found))
    )
    (asserts! (is-eq (get manufacturer product-data) caller) err-not-authorized)
    
    (map-set products product-id
      (merge product-data { status: new-status })
    )
    
    (ok true)
  )
)

;; Recall product (manufacturer only)
(define-public (recall-product (product-id uint))
  (let
    (
      (caller tx-sender)
      (product-data (unwrap! (map-get? products product-id) err-product-not-found))
    )
    (asserts! (is-eq (get manufacturer product-data) caller) err-not-authorized)
    
    (map-set products product-id
      (merge product-data { status: status-recalled })
    )
    
    (ok true)
  )
)

;; Revoke manufacturer authorization (owner only)
(define-public (revoke-manufacturer (manufacturer principal))
  (let
    (
      (manufacturer-data (unwrap! (map-get? manufacturers manufacturer) err-manufacturer-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set manufacturers manufacturer
      (merge manufacturer-data { authorized: false })
    )
    
    (ok true)
  )
)

;; title: product-registry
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

