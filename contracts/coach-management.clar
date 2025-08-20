;; Coach Management Contract
;; Manages coach registration, certification, specializations, and reputation

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-COACH-NOT-FOUND (err u101))
(define-constant ERR-COACH-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-RATING (err u103))
(define-constant ERR-INVALID-SPECIALIZATION (err u104))
(define-constant ERR-INSUFFICIENT-EXPERIENCE (err u105))
(define-constant ERR-CERTIFICATION-EXPIRED (err u106))

;; Data Variables
(define-data-var next-coach-id uint u1)

;; Data Maps
(define-map coaches
  { coach-id: uint }
  {
    principal: principal,
    name: (string-ascii 50),
    bio: (string-ascii 500),
    specializations: (list 5 (string-ascii 20)),
    certifications: (list 10 (string-ascii 50)),
    certification-expiry: uint,
    experience-years: uint,
    hourly-rate: uint,
    total-clients: uint,
    active-clients: uint,
    total-ratings: uint,
    rating-sum: uint,
    average-rating: uint,
    is-active: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map coach-by-principal
  { principal: principal }
  { coach-id: uint }
)

(define-map coach-ratings
  { coach-id: uint, client: principal }
  {
    rating: uint,
    review: (string-ascii 500),
    created-at: uint
  }
)

(define-map coach-availability
  { coach-id: uint }
  {
    available-slots: uint,
    max-clients: uint,
    accepting-new-clients: bool
  }
)

;; Private Functions
(define-private (is-valid-rating (rating uint))
  (and (>= rating u1) (<= rating u5))
)

(define-private (is-valid-specialization (spec (string-ascii 20)))
  (or
    (is-eq spec "nutrition")
    (is-eq spec "fitness")
    (is-eq spec "wellness")
    (is-eq spec "weight-loss")
    (is-eq spec "muscle-gain")
    (is-eq spec "sports-performance")
    (is-eq spec "rehabilitation")
    (is-eq spec "mental-health")
  )
)

(define-private (validate-specializations (specs (list 5 (string-ascii 20))))
  (fold check-specialization specs true)
)

(define-private (check-specialization (spec (string-ascii 20)) (acc bool))
  (and acc (is-valid-specialization spec))
)

(define-private (calculate-average-rating (total-ratings uint) (rating-sum uint))
  (if (> total-ratings u0)
    (/ rating-sum total-ratings)
    u0
  )
)

;; Public Functions

;; Register a new coach
(define-public (register-coach
  (name (string-ascii 50))
  (bio (string-ascii 500))
  (specializations (list 5 (string-ascii 20)))
  (certifications (list 10 (string-ascii 50)))
  (certification-expiry uint)
  (experience-years uint)
  (hourly-rate uint)
  (max-clients uint)
)
  (let
    (
      (coach-id (var-get next-coach-id))
      (current-block block-height)
    )
    ;; Check if coach already exists
    (asserts! (is-none (map-get? coach-by-principal { principal: tx-sender })) ERR-COACH-ALREADY-EXISTS)

    ;; Validate specializations
    (asserts! (validate-specializations specializations) ERR-INVALID-SPECIALIZATION)

    ;; Check certification is not expired
    (asserts! (> certification-expiry current-block) ERR-CERTIFICATION-EXPIRED)

    ;; Check minimum experience
    (asserts! (>= experience-years u1) ERR-INSUFFICIENT-EXPERIENCE)

    ;; Create coach record
    (map-set coaches
      { coach-id: coach-id }
      {
        principal: tx-sender,
        name: name,
        bio: bio,
        specializations: specializations,
        certifications: certifications,
        certification-expiry: certification-expiry,
        experience-years: experience-years,
        hourly-rate: hourly-rate,
        total-clients: u0,
        active-clients: u0,
        total-ratings: u0,
        rating-sum: u0,
        average-rating: u0,
        is-active: true,
        created-at: current-block,
        updated-at: current-block
      }
    )

    ;; Create principal mapping
    (map-set coach-by-principal
      { principal: tx-sender }
      { coach-id: coach-id }
    )

    ;; Set availability
    (map-set coach-availability
      { coach-id: coach-id }
      {
        available-slots: max-clients,
        max-clients: max-clients,
        accepting-new-clients: true
      }
    )

    ;; Increment coach ID counter
    (var-set next-coach-id (+ coach-id u1))

    (ok coach-id)
  )
)

;; Update coach profile
(define-public (update-coach-profile
  (name (string-ascii 50))
  (bio (string-ascii 500))
  (hourly-rate uint)
)
  (let
    (
      (coach-lookup (map-get? coach-by-principal { principal: tx-sender }))
    )
    (asserts! (is-some coach-lookup) ERR-COACH-NOT-FOUND)

    (let
      (
        (coach-id (get coach-id (unwrap! coach-lookup ERR-COACH-NOT-FOUND)))
        (coach-data (unwrap! (map-get? coaches { coach-id: coach-id }) ERR-COACH-NOT-FOUND))
      )
      (map-set coaches
        { coach-id: coach-id }
        (merge coach-data {
          name: name,
          bio: bio,
          hourly-rate: hourly-rate,
          updated-at: block-height
        })
      )
      (ok true)
    )
  )
)

;; Rate a coach
(define-public (rate-coach
  (coach-id uint)
  (rating uint)
  (review (string-ascii 500))
)
  (let
    (
      (coach-data (unwrap! (map-get? coaches { coach-id: coach-id }) ERR-COACH-NOT-FOUND))
      (existing-rating (map-get? coach-ratings { coach-id: coach-id, client: tx-sender }))
    )
    ;; Validate rating
    (asserts! (is-valid-rating rating) ERR-INVALID-RATING)

    ;; Check if coach is active
    (asserts! (get is-active coach-data) ERR-COACH-NOT-FOUND)

    (let
      (
        (new-total-ratings (if (is-some existing-rating)
                            (get total-ratings coach-data)
                            (+ (get total-ratings coach-data) u1)))
        (old-rating (if (is-some existing-rating)
                      (get rating (unwrap! existing-rating ERR-COACH-NOT-FOUND))
                      u0))
        (new-rating-sum (+ (- (get rating-sum coach-data) old-rating) rating))
        (new-average (calculate-average-rating new-total-ratings new-rating-sum))
      )
      ;; Update coach ratings
      (map-set coaches
        { coach-id: coach-id }
        (merge coach-data {
          total-ratings: new-total-ratings,
          rating-sum: new-rating-sum,
          average-rating: new-average,
          updated-at: block-height
        })
      )

      ;; Store individual rating
      (map-set coach-ratings
        { coach-id: coach-id, client: tx-sender }
        {
          rating: rating,
          review: review,
          created-at: block-height
        }
      )

      (ok true)
    )
  )
)

;; Update coach availability
(define-public (update-availability
  (accepting-new-clients bool)
  (max-clients uint)
)
  (let
    (
      (coach-lookup (map-get? coach-by-principal { principal: tx-sender }))
    )
    (asserts! (is-some coach-lookup) ERR-COACH-NOT-FOUND)

    (let
      (
        (coach-id (get coach-id (unwrap! coach-lookup ERR-COACH-NOT-FOUND)))
        (availability (unwrap! (map-get? coach-availability { coach-id: coach-id }) ERR-COACH-NOT-FOUND))
        (coach-data (unwrap! (map-get? coaches { coach-id: coach-id }) ERR-COACH-NOT-FOUND))
      )
      (map-set coach-availability
        { coach-id: coach-id }
        (merge availability {
          max-clients: max-clients,
          accepting-new-clients: accepting-new-clients,
          available-slots: (- max-clients (get active-clients coach-data))
        })
      )
      (ok true)
    )
  )
)

;; Deactivate coach account
(define-public (deactivate-coach)
  (let
    (
      (coach-lookup (map-get? coach-by-principal { principal: tx-sender }))
    )
    (asserts! (is-some coach-lookup) ERR-COACH-NOT-FOUND)

    (let
      (
        (coach-id (get coach-id (unwrap! coach-lookup ERR-COACH-NOT-FOUND)))
        (coach-data (unwrap! (map-get? coaches { coach-id: coach-id }) ERR-COACH-NOT-FOUND))
      )
      (map-set coaches
        { coach-id: coach-id }
        (merge coach-data {
          is-active: false,
          updated-at: block-height
        })
      )

      ;; Update availability
      (map-set coach-availability
        { coach-id: coach-id }
        {
          available-slots: u0,
          max-clients: u0,
          accepting-new-clients: false
        }
      )

      (ok true)
    )
  )
)

;; Read-only Functions

;; Get coach by ID
(define-read-only (get-coach (coach-id uint))
  (map-get? coaches { coach-id: coach-id })
)

;; Get coach by principal
(define-read-only (get-coach-by-principal (principal principal))
  (match (map-get? coach-by-principal { principal: principal })
    coach-lookup (map-get? coaches { coach-id: (get coach-id coach-lookup) })
    none
  )
)

;; Get coach availability
(define-read-only (get-coach-availability (coach-id uint))
  (map-get? coach-availability { coach-id: coach-id })
)

;; Get coach rating from specific client
(define-read-only (get-coach-rating (coach-id uint) (client principal))
  (map-get? coach-ratings { coach-id: coach-id, client: client })
)

;; Check if coach exists
(define-read-only (coach-exists (principal principal))
  (is-some (map-get? coach-by-principal { principal: principal }))
)

;; Get total number of coaches
(define-read-only (get-total-coaches)
  (- (var-get next-coach-id) u1)
)

;; Check if coach is accepting new clients
(define-read-only (is-accepting-clients (coach-id uint))
  (match (map-get? coach-availability { coach-id: coach-id })
    availability (and
                   (get accepting-new-clients availability)
                   (> (get available-slots availability) u0))
    false
  )
)
