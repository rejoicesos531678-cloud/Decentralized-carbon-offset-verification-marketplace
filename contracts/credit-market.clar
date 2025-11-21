;; title: credit-market
;; summary: Lightweight marketplace for tokenized carbon credit batches.

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_LISTING_UNKNOWN u101)
(define-constant ERR_LISTING_CLOSED u102)
(define-constant ERR_INVALID_AMOUNT u103)

(define-constant SIDE_SELL u0)
(define-constant SIDE_BUY  u1)

(define-data-var next-listing-id uint u1)
(define-data-var next-deal-id uint u1)

;; Listings represent credits offered for sale or wanted for purchase.
(define-map listings
  { id: uint }
  { owner: principal,
    batch-id: uint,
    side: uint,           ;; 0 = sell, 1 = buy
    unit-price: uint,     ;; price per unit (e.g. per ton), scaled
    quantity: uint,       ;; total quantity offered or requested
    remaining: uint,      ;; remaining quantity
    open: bool,
    metadata: (optional (string-ascii 140)) })

;; Deals capture agreed OTC-style trades that reference a listing.
(define-map deals
  { id: uint }
  { listing-id: uint,
    buyer: principal,
    seller: principal,
    batch-id: uint,
    unit-price: uint,
    quantity: uint })

(define-private (is-sender (who principal))
  (is-eq tx-sender who))

(define-private (valid-side (side uint))
  (or (is-eq side SIDE_SELL) (is-eq side SIDE_BUY)))

(define-public (create-listing
    (batch-id uint)
    (side uint)
    (unit-price uint)
    (quantity uint)
    (metadata (optional (string-ascii 140))))
  (if (or (not (valid-side side)) (is-eq quantity u0))
      (err ERR_INVALID_AMOUNT)
      (let ((lid (var-get next-listing-id)))
        (begin
          (map-set listings
            { id: lid }
            { owner: tx-sender,
              batch-id: batch-id,
              side: side,
              unit-price: unit-price,
              quantity: quantity,
              remaining: quantity,
              open: true,
              metadata: metadata })
          (var-set next-listing-id (+ lid u1))
          (ok lid)))))

(define-public (close-listing (listing-id uint))
  (match (map-get? listings { id: listing-id })
    listing
    (if (not (is-sender (get owner listing)))
        (err ERR_UNAUTHORIZED)
        (if (not (get open listing))
            (err ERR_LISTING_CLOSED)
            (begin
              (map-set listings
                { id: listing-id }
                { owner: (get owner listing),
                  batch-id: (get batch-id listing),
                  side: (get side listing),
                  unit-price: (get unit-price listing),
                  quantity: (get quantity listing),
                  remaining: (get remaining listing),
                  open: false,
                  metadata: (get metadata listing) })
              (ok true))))
    (err ERR_LISTING_UNKNOWN)))

(define-public (record-deal
    (listing-id uint)
    (counterparty principal)
    (quantity uint))
  (match (map-get? listings { id: listing-id })
    listing
    (if (or (not (get open listing))
            (is-eq quantity u0)
            (> quantity (get remaining listing)))
        (err ERR_INVALID_AMOUNT)
        (let
          ((did (var-get next-deal-id))
           (remaining-after (- (get remaining listing) quantity))
           (buyer (if (is-eq (get side listing) SIDE_SELL)
                      counterparty
                      tx-sender))
           (seller (if (is-eq (get side listing) SIDE_SELL)
                       tx-sender
                       counterparty))
           (still-open (> remaining-after u0)))
          (begin
            (map-set deals
              { id: did }
              { listing-id: listing-id,
                buyer: buyer,
                seller: seller,
                batch-id: (get batch-id listing),
                unit-price: (get unit-price listing),
                quantity: quantity })
            (map-set listings
              { id: listing-id }
              { owner: (get owner listing),
                batch-id: (get batch-id listing),
                side: (get side listing),
                unit-price: (get unit-price listing),
                quantity: (get quantity listing),
                remaining: remaining-after,
                open: still-open,
                metadata: (get metadata listing) })
            (var-set next-deal-id (+ did u1))
            (ok did))))
    (err ERR_LISTING_UNKNOWN)))

(define-read-only (get-listing (listing-id uint))
  (map-get? listings { id: listing-id }))

(define-read-only (get-deal (deal-id uint))
  (map-get? deals { id: deal-id }))

