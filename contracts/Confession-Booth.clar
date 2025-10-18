;; title: Confession-Booth
;; version: 1.0.0
;; summary: Anonymous confession booth on Stacks blockchain
;; description: Store anonymous, timestamped confessions immutably on the blockchain

;; constants
(define-constant ERR-INVALID-CONFESSION (err u100))
(define-constant ERR-CONFESSION-TOO-LONG (err u101))
(define-constant ERR-INVALID-CATEGORY (err u102))
(define-constant ERR-CONFESSION-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-APPRECIATED (err u104))
(define-constant MAX-CONFESSION-LENGTH u1000)

;; data vars
(define-data-var confession-counter uint u0)
(define-data-var recent-confessions (list 10 uint) (list))

;; data maps
(define-map confessions
  { confession-id: uint }
  { 
    content: (string-ascii 1000),
    category: (string-ascii 20),
    timestamp: uint,
    block-height: uint,
    appreciation-count: uint
  }
)

(define-map appreciations
  { confession-id: uint, appreciator: principal }
  { appreciated: bool }
)

;; public functions
(define-public (submit-confession (content (string-ascii 1000)) (category (string-ascii 20)))
  (let ((confession-id (+ (var-get confession-counter) u1))
        (current-recent (var-get recent-confessions)))
    (asserts! (> (len content) u0) ERR-INVALID-CONFESSION)
    (asserts! (<= (len content) MAX-CONFESSION-LENGTH) ERR-CONFESSION-TOO-LONG)
    (asserts! (> (len category) u0) ERR-INVALID-CATEGORY)
    (map-set confessions
      { confession-id: confession-id }
      {
        content: content,
        category: category,
        timestamp: block-height,
        block-height: block-height,
        appreciation-count: u0
      }
    )
    (var-set confession-counter confession-id)
    (var-set recent-confessions 
      (unwrap-panic (as-max-len? (append current-recent confession-id) u10)))
    (ok confession-id)
  )
)

(define-public (appreciate-confession (confession-id uint))
  (let ((appreciator tx-sender)
        (confession-exists (is-some (map-get? confessions { confession-id: confession-id })))
        (already-appreciated (is-some (map-get? appreciations { confession-id: confession-id, appreciator: appreciator }))))
    (asserts! (> confession-id u0) ERR-INVALID-CONFESSION)
    (asserts! confession-exists ERR-CONFESSION-NOT-FOUND)
    (asserts! (not already-appreciated) ERR-ALREADY-APPRECIATED)
    (map-set appreciations
      { confession-id: confession-id, appreciator: appreciator }
      { appreciated: true }
    )
    (match (map-get? confessions { confession-id: confession-id })
      confession-data (let ((current-count (get appreciation-count confession-data)))
                        (map-set confessions
                          { confession-id: confession-id }
                          (merge confession-data { appreciation-count: (+ current-count u1) })))
      false
    )
    (ok true)
  )
)

;; read only functions
(define-read-only (get-confession (confession-id uint))
  (map-get? confessions { confession-id: confession-id })
)

(define-read-only (get-total-confessions)
  (var-get confession-counter)
)

(define-read-only (get-recent-confessions)
  (var-get recent-confessions)
)

(define-read-only (get-confessions-by-category (category (string-ascii 20)))
  (filter confession-matches-category 
    (map get-confession-id-tuple (var-get recent-confessions)))
)

(define-private (get-confession-id-tuple (confession-id uint))
  { confession-id: confession-id }
)

(define-read-only (get-confessions-in-block-range (start-block uint) (end-block uint))
  (filter confession-in-range-helper (var-get recent-confessions))
)

(define-private (confession-in-range-helper (confession-id uint))
  (match (map-get? confessions { confession-id: confession-id })
    confession-data (and (>= (get block-height confession-data) u1)
                        (<= (get block-height confession-data) u999999))
    false
  )
)

(define-read-only (get-most-appreciated-confessions)
  (var-get recent-confessions)
)

(define-private (confession-matches-category (confession-tuple { confession-id: uint }))
  (match (map-get? confessions confession-tuple)
    confession-data true
    false
  )
)

(define-private (confession-in-block-range (confession-id uint) (start-block uint) (end-block uint))
  (match (map-get? confessions { confession-id: confession-id })
    confession-data (and (>= (get block-height confession-data) start-block)
                        (<= (get block-height confession-data) end-block))
    false
  )
)

(define-private (confession-appreciation-compare (id1 uint) (id2 uint))
  (let ((conf1 (default-to { appreciation-count: u0 } (map-get? confessions { confession-id: id1 })))
        (conf2 (default-to { appreciation-count: u0 } (map-get? confessions { confession-id: id2 }))))
    (> (get appreciation-count conf1) (get appreciation-count conf2))
  )
)

