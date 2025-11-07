;; Floor Action Engine Contract
;; Defines and manages one-minute versions of each habit

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-duration (err u104))
(define-constant err-invalid-input (err u105))

;; Data Variables
(define-data-var habit-id-nonce uint u0)
(define-data-var total-habits uint u0)
(define-data-var total-completions uint u0)

;; Data Maps
(define-map habits
  { habit-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    floor-action: (string-ascii 200),
    duration-minutes: uint,
    created-at: uint,
    total-completions: uint,
    last-completed: uint,
    is-active: bool
  }
)

(define-map user-habits
  { user: principal, habit-id: uint }
  { exists: bool }
)

(define-map habit-completions
  { habit-id: uint, completion-id: uint }
  {
    completed-at: uint,
    block-height: uint,
    is-floor-action: bool
  }
)

(define-map completion-counts
  { habit-id: uint }
  { count: uint }
)

(define-map user-habit-list
  { user: principal, index: uint }
  { habit-id: uint }
)

(define-map user-habit-count
  { user: principal }
  { count: uint }
)

;; Private Functions
(define-private (is-habit-owner (habit-id uint) (user principal))
  (match (map-get? habits { habit-id: habit-id })
    habit (is-eq (get owner habit) user)
    false
  )
)

(define-private (increment-habit-id)
  (let ((current-id (var-get habit-id-nonce)))
    (var-set habit-id-nonce (+ current-id u1))
    current-id
  )
)

(define-private (get-user-habit-count-value (user principal))
  (default-to u0
    (get count (map-get? user-habit-count { user: user }))
  )
)

(define-private (get-completion-count-value (habit-id uint))
  (default-to u0
    (get count (map-get? completion-counts { habit-id: habit-id }))
  )
)

;; Public Functions

;; Register a new habit with floor action
(define-public (register-habit (name (string-ascii 100)) (floor-action (string-ascii 200)) (duration uint))
  (let
    (
      (new-habit-id (increment-habit-id))
      (user-count (get-user-habit-count-value tx-sender))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len floor-action) u0) err-invalid-input)
    (asserts! (and (>= duration u1) (<= duration u3)) err-invalid-duration)
    
    (map-set habits
      { habit-id: new-habit-id }
      {
        owner: tx-sender,
        name: name,
        floor-action: floor-action,
        duration-minutes: duration,
        created-at: stacks-block-height,
        total-completions: u0,
        last-completed: u0,
        is-active: true
      }
    )
    
    (map-set user-habits
      { user: tx-sender, habit-id: new-habit-id }
      { exists: true }
    )
    
    (map-set user-habit-list
      { user: tx-sender, index: user-count }
      { habit-id: new-habit-id }
    )
    
    (map-set user-habit-count
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    
    (var-set total-habits (+ (var-get total-habits) u1))
    (ok new-habit-id)
  )
)

;; Complete a floor action
(define-public (complete-floor-action (habit-id uint))
  (let
    (
      (habit (unwrap! (map-get? habits { habit-id: habit-id }) err-not-found))
      (completion-count (get-completion-count-value habit-id))
    )
    (asserts! (is-habit-owner habit-id tx-sender) err-unauthorized)
    (asserts! (get is-active habit) err-invalid-input)
    
    (map-set habit-completions
      { habit-id: habit-id, completion-id: completion-count }
      {
        completed-at: stacks-block-height,
        block-height: stacks-block-height,
        is-floor-action: true
      }
    )
    
    (map-set habits
      { habit-id: habit-id }
      (merge habit {
        total-completions: (+ (get total-completions habit) u1),
        last-completed: stacks-block-height
      })
    )
    
    (map-set completion-counts
      { habit-id: habit-id }
      { count: (+ completion-count u1) }
    )
    
    (var-set total-completions (+ (var-get total-completions) u1))
    (ok true)
  )
)

;; Update floor action description
(define-public (update-floor-action (habit-id uint) (new-floor-action (string-ascii 200)))
  (let
    (
      (habit (unwrap! (map-get? habits { habit-id: habit-id }) err-not-found))
    )
    (asserts! (is-habit-owner habit-id tx-sender) err-unauthorized)
    (asserts! (> (len new-floor-action) u0) err-invalid-input)
    
    (map-set habits
      { habit-id: habit-id }
      (merge habit { floor-action: new-floor-action })
    )
    (ok true)
  )
)

;; Deactivate a habit
(define-public (deactivate-habit (habit-id uint))
  (let
    (
      (habit (unwrap! (map-get? habits { habit-id: habit-id }) err-not-found))
    )
    (asserts! (is-habit-owner habit-id tx-sender) err-unauthorized)
    
    (map-set habits
      { habit-id: habit-id }
      (merge habit { is-active: false })
    )
    (ok true)
  )
)

;; Reactivate a habit
(define-public (reactivate-habit (habit-id uint))
  (let
    (
      (habit (unwrap! (map-get? habits { habit-id: habit-id }) err-not-found))
    )
    (asserts! (is-habit-owner habit-id tx-sender) err-unauthorized)
    
    (map-set habits
      { habit-id: habit-id }
      (merge habit { is-active: true })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get habit details
(define-read-only (get-habit (habit-id uint))
  (ok (map-get? habits { habit-id: habit-id }))
)

;; Get habit completion details
(define-read-only (get-completion (habit-id uint) (completion-id uint))
  (ok (map-get? habit-completions { habit-id: habit-id, completion-id: completion-id }))
)

;; Get total habits created
(define-read-only (get-total-habits)
  (ok (var-get total-habits))
)

;; Get total completions across all habits
(define-read-only (get-total-completions)
  (ok (var-get total-completions))
)

;; Check if user owns habit
(define-read-only (is-owner (habit-id uint) (user principal))
  (ok (is-habit-owner habit-id user))
)

;; Get user's habit count
(define-read-only (get-user-habit-count (user principal))
  (ok (get-user-habit-count-value user))
)

;; Get user's habit by index
(define-read-only (get-user-habit-by-index (user principal) (index uint))
  (ok (map-get? user-habit-list { user: user, index: index }))
)

;; Get habit completion count
(define-read-only (get-habit-completion-count (habit-id uint))
  (ok (get-completion-count-value habit-id))
)

;; title: floor-action-engine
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

