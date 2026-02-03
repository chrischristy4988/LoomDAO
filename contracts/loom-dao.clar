;; LoomDAO - Cooperative Textile Network
;; A decentralized platform for small weavers to tokenize their textile products,
;; verify quality, trade goods, and participate in cooperative governance.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INVALID_PRODUCT (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_PRODUCT_NOT_FOUND (err u103))
(define-constant ERR_INVALID_QUALITY (err u104))
(define-constant ERR_ORDER_NOT_FOUND (err u105))
(define-constant ERR_INVALID_PRICE (err u106))
(define-constant ERR_ALREADY_VERIFIED (err u107))
(define-constant ERR_NOT_WEAVER (err u108))
(define-constant ERR_INVALID_QUANTITY (err u109))
(define-constant ERR_ORDER_ALREADY_FILLED (err u110))

;; Product categories
(define-constant CATEGORY_COTTON u1)
(define-constant CATEGORY_SILK u2)
(define-constant CATEGORY_WOOL u3)
(define-constant CATEGORY_LINEN u4)
(define-constant CATEGORY_MIXED u5)

;; Quality grades
(define-constant QUALITY_PREMIUM u3)
(define-constant QUALITY_STANDARD u2)
(define-constant QUALITY_BASIC u1)

;; Data Variables
(define-data-var product-counter uint u0)
(define-data-var order-counter uint u0)
(define-data-var verification-fee uint u100) ;; Fee in microSTX for quality verification
(define-data-var platform-fee-rate uint u250) ;; 2.5% platform fee (250/10000)
(define-data-var dao-treasury uint u0)

;; Data Maps

;; Weaver registry and profiles
(define-map weavers
    principal
    {
        name: (string-ascii 50),
        location: (string-ascii 100),
        speciality: uint,
        reputation-score: uint,
        total-sales: uint,
        joined-at: uint,
        verified: bool
    }
)

;; Product registry
(define-map products
    uint
    {
        weaver: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        category: uint,
        quality-grade: uint,
        price-per-unit: uint,
        available-quantity: uint,
        total-quantity: uint,
        thread-count: uint,
        dimensions: (string-ascii 50),
        pattern: (string-ascii 100),
        created-at: uint,
        verified: bool,
        verifier: (optional principal)
    }
)

;; Order tracking
(define-map orders
    uint
    {
        buyer: principal,
        product-id: uint,
        quantity: uint,
        total-price: uint,
        status: uint, ;; 0: pending, 1: confirmed, 2: shipped, 3: delivered, 4: cancelled
        created-at: uint,
        updated-at: uint
    }
)

;; Quality verifier registry
(define-map quality-verifiers
    principal
    {
        name: (string-ascii 50),
        expertise: (string-ascii 200),
        reputation: uint,
        verifications-count: uint,
        authorized: bool
    }
)

;; Reputation system
(define-map weaver-reviews
    { weaver: principal, reviewer: principal, order-id: uint }
    {
        rating: uint, ;; 1-5 stars
        comment: (string-ascii 200),
        timestamp: uint
    }
)

;; User balances for internal token system
(define-map user-balances principal uint)

;; Product ownership tracking for marketplace
(define-map product-ownership
    { product-id: uint, owner: principal }
    uint ;; quantity owned
)

;; Cooperative governance - voting power based on sales volume
(define-map voting-power principal uint)

;; Private Functions

;; Calculate platform fee
(define-private (calculate-platform-fee (amount uint))
    (/ (* amount (var-get platform-fee-rate)) u10000)
)

;; Update weaver reputation based on new review
(define-private (update-weaver-reputation (weaver principal) (new-rating uint))
    (let (
        (current-weaver (unwrap! (map-get? weavers weaver) false))
        (current-score (get reputation-score current-weaver))
        (sales-count (get total-sales current-weaver))
        (new-score (if (is-eq sales-count u0)
                      new-rating
                      (/ (+ (* current-score sales-count) new-rating) (+ sales-count u1))))
    )
        (map-set weavers weaver
            (merge current-weaver { reputation-score: new-score })
        )
        true
    )
)

;; Validate product category
(define-private (is-valid-category (category uint))
    (and (>= category CATEGORY_COTTON) (<= category CATEGORY_MIXED))
)

;; Validate quality grade
(define-private (is-valid-quality (quality uint))
    (and (>= quality QUALITY_BASIC) (<= quality QUALITY_PREMIUM))
)

;; Public Functions

;; Weaver Registration
(define-public (register-weaver (name (string-ascii 50)) (location (string-ascii 100)) (speciality uint))
    (begin
        (asserts! (is-valid-category speciality) ERR_INVALID_PRODUCT)
        (asserts! (is-none (map-get? weavers tx-sender)) ERR_NOT_AUTHORIZED)
        (map-set weavers tx-sender
            {
                name: name,
                location: location,
                speciality: speciality,
                reputation-score: u50, ;; Starting reputation
                total-sales: u0,
                joined-at: stacks-block-height,
                verified: false
            }
        )
        (ok true)
    )
)

;; Product Registration
(define-public (register-product 
    (name (string-ascii 100))
    (description (string-ascii 500))
    (category uint)
    (price-per-unit uint)
    (quantity uint)
    (thread-count uint)
    (dimensions (string-ascii 50))
    (pattern (string-ascii 100))
    )
    (let (
        (product-id (+ (var-get product-counter) u1))
        (weaver-data (unwrap! (map-get? weavers tx-sender) ERR_NOT_WEAVER))
    )
        (asserts! (is-valid-category category) ERR_INVALID_PRODUCT)
        (asserts! (> price-per-unit u0) ERR_INVALID_PRICE)
        (asserts! (> quantity u0) ERR_INVALID_QUANTITY)
        (asserts! (> thread-count u0) ERR_INVALID_PRODUCT)
        
        (map-set products product-id
            {
                weaver: tx-sender,
                name: name,
                description: description,
                category: category,
                quality-grade: QUALITY_BASIC, ;; Default to basic until verified
                price-per-unit: price-per-unit,
                available-quantity: quantity,
                total-quantity: quantity,
                thread-count: thread-count,
                dimensions: dimensions,
                pattern: pattern,
                created-at: stacks-block-height,
                verified: false,
                verifier: none
            }
        )
        
        (var-set product-counter product-id)
        (ok product-id)
    )
)

;; Quality Verification System
(define-public (register-quality-verifier (verifier principal) (name (string-ascii 50)) (expertise (string-ascii 200)))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (map-set quality-verifiers verifier
            {
                name: name,
                expertise: expertise,
                reputation: u100,
                verifications-count: u0,
                authorized: true
            }
        )
        (ok true)
    )
)

;; Verify product quality
(define-public (verify-product-quality (product-id uint) (quality-grade uint))
    (let (
        (product (unwrap! (map-get? products product-id) ERR_PRODUCT_NOT_FOUND))
        (verifier-data (unwrap! (map-get? quality-verifiers tx-sender) ERR_NOT_AUTHORIZED))
    )
        (asserts! (get authorized verifier-data) ERR_NOT_AUTHORIZED)
        (asserts! (not (get verified product)) ERR_ALREADY_VERIFIED)
        (asserts! (is-valid-quality quality-grade) ERR_INVALID_QUALITY)
        
        ;; Charge verification fee
        (try! (stx-transfer? (var-get verification-fee) tx-sender CONTRACT_OWNER))
        
        ;; Update product with verification
        (map-set products product-id
            (merge product {
                quality-grade: quality-grade,
                verified: true,
                verifier: (some tx-sender)
            })
        )
        
        ;; Update verifier stats
        (map-set quality-verifiers tx-sender
            (merge verifier-data {
                verifications-count: (+ (get verifications-count verifier-data) u1)
            })
        )
        
        (ok true)
    )
)

;; Marketplace - Create Order
(define-public (create-order (product-id uint) (quantity uint))
    (let (
        (product (unwrap! (map-get? products product-id) ERR_PRODUCT_NOT_FOUND))
        (order-id (+ (var-get order-counter) u1))
        (total-price (* (get price-per-unit product) quantity))
        (platform-fee (calculate-platform-fee total-price))
        (weaver-payment (- total-price platform-fee))
    )
        (asserts! (> quantity u0) ERR_INVALID_QUANTITY)
        (asserts! (>= (get available-quantity product) quantity) ERR_INSUFFICIENT_BALANCE)
        
        ;; Transfer payment to contract (escrow)
        (try! (stx-transfer? total-price tx-sender (as-contract tx-sender)))
        
        ;; Create order
        (map-set orders order-id
            {
                buyer: tx-sender,
                product-id: product-id,
                quantity: quantity,
                total-price: total-price,
                status: u0, ;; pending
                created-at: stacks-block-height,
                updated-at: stacks-block-height
            }
        )
        
        ;; Update product availability
        (map-set products product-id
            (merge product {
                available-quantity: (- (get available-quantity product) quantity)
            })
        )
        
        (var-set order-counter order-id)
        (ok order-id)
    )
)

;; Confirm order (by weaver)
(define-public (confirm-order (order-id uint))
    (let (
        (order (unwrap! (map-get? orders order-id) ERR_ORDER_NOT_FOUND))
        (product (unwrap! (map-get? products (get product-id order)) ERR_PRODUCT_NOT_FOUND))
    )
        (asserts! (is-eq tx-sender (get weaver product)) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get status order) u0) ERR_ORDER_ALREADY_FILLED)
        
        (map-set orders order-id
            (merge order {
                status: u1, ;; confirmed
                updated-at: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Complete order and release payment
(define-public (complete-order (order-id uint))
    (let (
        (order (unwrap! (map-get? orders order-id) ERR_ORDER_NOT_FOUND))
        (product (unwrap! (map-get? products (get product-id order)) ERR_PRODUCT_NOT_FOUND))
        (platform-fee (calculate-platform-fee (get total-price order)))
        (weaver-payment (- (get total-price order) platform-fee))
    )
        (asserts! (is-eq tx-sender (get buyer order)) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get status order) u2) ERR_NOT_AUTHORIZED) ;; shipped status
        
        ;; Release payment to weaver
        (try! (as-contract (stx-transfer? weaver-payment tx-sender (get weaver product))))
        
        ;; Platform fee to treasury
        (var-set dao-treasury (+ (var-get dao-treasury) platform-fee))
        
        ;; Update order status
        (map-set orders order-id
            (merge order {
                status: u3, ;; delivered
                updated-at: stacks-block-height
            })
        )
        
        ;; Update weaver sales count
        (let (
            (weaver-data (unwrap! (map-get? weavers (get weaver product)) ERR_NOT_WEAVER))
        )
            (map-set weavers (get weaver product)
                (merge weaver-data {
                    total-sales: (+ (get total-sales weaver-data) u1)
                })
            )
        )
        
        (ok true)
    )
)

;; Review system
(define-public (submit-review (order-id uint) (rating uint) (comment (string-ascii 200)))
    (let (
        (order (unwrap! (map-get? orders order-id) ERR_ORDER_NOT_FOUND))
        (product (unwrap! (map-get? products (get product-id order)) ERR_PRODUCT_NOT_FOUND))
    )
        (asserts! (is-eq tx-sender (get buyer order)) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get status order) u3) ERR_NOT_AUTHORIZED) ;; delivered status
        (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_QUALITY)
        
        ;; Store review
        (map-set weaver-reviews
            { weaver: (get weaver product), reviewer: tx-sender, order-id: order-id }
            {
                rating: rating,
                comment: comment,
                timestamp: stacks-block-height
            }
        )
        
        ;; Update weaver reputation
        (update-weaver-reputation (get weaver product) rating)
        (ok true)
    )
)

;; Read-only functions

;; Get product details
(define-read-only (get-product (product-id uint))
    (map-get? products product-id)
)

;; Get weaver profile
(define-read-only (get-weaver (weaver principal))
    (map-get? weavers weaver)
)

;; Get order details
(define-read-only (get-order (order-id uint))
    (map-get? orders order-id)
)

;; Get current counters
(define-read-only (get-product-counter)
    (var-get product-counter)
)

(define-read-only (get-order-counter)
    (var-get order-counter)
)

;; Get platform stats
(define-read-only (get-platform-stats)
    {
        total-products: (var-get product-counter),
        total-orders: (var-get order-counter),
        dao-treasury: (var-get dao-treasury),
        verification-fee: (var-get verification-fee),
        platform-fee-rate: (var-get platform-fee-rate)
    }
)
