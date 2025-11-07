;; Streak Protector Contract
;; Auto-suggests floor actions near midnight and protects streaks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-protected (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-streak-broken (err u205))

;; Blocks per day approximation (144 blocks = ~24 hours on Stacks)
(define-constant blocks-per-day u144)
(define-constant grace-period-blocks u24)

;; Data Variables
(define-data-var streak-id-nonce uint u0)
(define-data-var total-streaks uint u0)
(define-data-var total-protected-days uint u0)

;; Data Maps
(define-map streaks
  { streak-id: uint }
  {
    owner: principal,
    habit-name: (string-ascii 100),
    start-block: uint,
    current-streak: uint,
    longest-streak: uint,
    last-action-block: uint,
    total-floor-actions: uint,
    total-full-actions: uint,
    is-active: bool,
    notifications-enabled: bool
  }
)

(define-map user-streaks
  { user: principal, streak-id: uint }
  { exists: bool }
)

(define-map daily-actions
  { streak-id: uint, day-number: uint }
  {
    action-taken: bool,
    is-floor-action: bool,
    block-height: uint
  }
)

(define-map streak-suggestions
  { streak-id: uint, suggestion-id: uint }
  {
    suggested-at: uint,
    suggestion-text: (string-ascii 200),
    was-acted-upon: bool
  }
)

(define-map suggestion-counts
  { streak-id: uint }
  { count: uint }
)

(define-map user-streak-list
  { user: principal, index: uint }
  { streak-id: uint }
)

(define-map user-streak-count
  { user: principal }
  { count: uint }
)

;; Private Functions
(define-private (is-streak-owner (streak-id uint) (user principal))
  (match (map-get? streaks { streak-id: streak-id })
    streak (is-eq (get owner streak) user)
    false
  )
)

(define-private (increment-streak-id)
  (let ((current-id (var-get streak-id-nonce)))
    (var-set streak-id-nonce (+ current-id u1))
    current-id
  )
)

(define-private (get-user-streak-count-value (user principal))
  (default-to u0
    (get count (map-get? user-streak-count { user: user }))
  )
)

(define-private (get-suggestion-count-value (streak-id uint))
  (default-to u0
    (get count (map-get? suggestion-counts { streak-id: streak-id }))
  )
)

(define-private (calculate-day-number (start-block uint) (current-block uint))
  (/ (- current-block start-block) blocks-per-day)
)

(define-private (is-within-grace-period (last-action-block uint) (current-block uint))
  (<= (- current-block last-action-block) (+ blocks-per-day grace-period-blocks))
)

;; Public Functions

;; Start tracking a new streak
(define-public (start-streak (habit-name (string-ascii 100)))
  (let
    (
      (new-streak-id (increment-streak-id))
      (user-count (get-user-streak-count-value tx-sender))
    )
    (asserts! (> (len habit-name) u0) err-invalid-input)
    
    (map-set streaks
      { streak-id: new-streak-id }
      {
        owner: tx-sender,
        habit-name: habit-name,
        start-block: stacks-block-height,
        current-streak: u0,
        longest-streak: u0,
        last-action-block: stacks-block-height,
        total-floor-actions: u0,
        total-full-actions: u0,
        is-active: true,
        notifications-enabled: true
      }
    )
    
    (map-set user-streaks
      { user: tx-sender, streak-id: new-streak-id }
      { exists: true }
    )
    
    (map-set user-streak-list
      { user: tx-sender, index: user-count }
      { streak-id: new-streak-id }
    )
    
    (map-set user-streak-count
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    
    (var-set total-streaks (+ (var-get total-streaks) u1))
    (ok new-streak-id)
  )
)

;; Record a floor action completion
(define-public (record-floor-action (streak-id uint))
  (let
    (
      (streak (unwrap! (map-get? streaks { streak-id: streak-id }) err-not-found))
      (day-num (calculate-day-number (get start-block streak) stacks-block-height))
      (within-grace (is-within-grace-period (get last-action-block streak) stacks-block-height))
    )
    (asserts! (is-streak-owner streak-id tx-sender) err-unauthorized)
    (asserts! (get is-active streak) err-invalid-input)
    
    (map-set daily-actions
      { streak-id: streak-id, day-number: day-num }
      {
        action-taken: true,
        is-floor-action: true,
        block-height: stacks-block-height
      }
    )
    
    (let
      (
        (new-current-streak (if within-grace
          (+ (get current-streak streak) u1)
          u1
        ))
        (new-longest (if (> new-current-streak (get longest-streak streak))
          new-current-streak
          (get longest-streak streak)
        ))
      )
      (map-set streaks
        { streak-id: streak-id }
        (merge streak {
          current-streak: new-current-streak,
          longest-streak: new-longest,
          last-action-block: stacks-block-height,
          total-floor-actions: (+ (get total-floor-actions streak) u1)
        })
      )
    )
    
    (var-set total-protected-days (+ (var-get total-protected-days) u1))
    (ok true)
  )
)

;; Record a full action completion
(define-public (record-full-action (streak-id uint))
  (let
    (
      (streak (unwrap! (map-get? streaks { streak-id: streak-id }) err-not-found))
      (day-num (calculate-day-number (get start-block streak) stacks-block-height))
      (within-grace (is-within-grace-period (get last-action-block streak) stacks-block-height))
    )
    (asserts! (is-streak-owner streak-id tx-sender) err-unauthorized)
    (asserts! (get is-active streak) err-invalid-input)
    
    (map-set daily-actions
      { streak-id: streak-id, day-number: day-num }
      {
        action-taken: true,
        is-floor-action: false,
        block-height: stacks-block-height
      }
    )
    
    (let
      (
        (new-current-streak (if within-grace
          (+ (get current-streak streak) u1)
          u1
        ))
        (new-longest (if (> new-current-streak (get longest-streak streak))
          new-current-streak
          (get longest-streak streak)
        ))
      )
      (map-set streaks
        { streak-id: streak-id }
        (merge streak {
          current-streak: new-current-streak,
          longest-streak: new-longest,
          last-action-block: stacks-block-height,
          total-full-actions: (+ (get total-full-actions streak) u1)
        })
      )
    )
    
    (ok true)
  )
)

;; Create a suggestion for floor action
(define-public (create-suggestion (streak-id uint) (suggestion (string-ascii 200)))
  (let
    (
      (streak (unwrap! (map-get? streaks { streak-id: streak-id }) err-not-found))
      (suggestion-count (get-suggestion-count-value streak-id))
    )
    (asserts! (is-streak-owner streak-id tx-sender) err-unauthorized)
    (asserts! (> (len suggestion) u0) err-invalid-input)
    
    (map-set streak-suggestions
      { streak-id: streak-id, suggestion-id: suggestion-count }
      {
        suggested-at: stacks-block-height,
        suggestion-text: suggestion,
        was-acted-upon: false
      }
    )
    
    (map-set suggestion-counts
      { streak-id: streak-id }
      { count: (+ suggestion-count u1) }
    )
    
    (ok suggestion-count)
  )
)

;; Toggle notifications
(define-public (toggle-notifications (streak-id uint))
  (let
    (
      (streak (unwrap! (map-get? streaks { streak-id: streak-id }) err-not-found))
    )
    (asserts! (is-streak-owner streak-id tx-sender) err-unauthorized)
    
    (map-set streaks
      { streak-id: streak-id }
      (merge streak { notifications-enabled: (not (get notifications-enabled streak)) })
    )
    (ok true)
  )
)

;; End streak tracking
(define-public (end-streak (streak-id uint))
  (let
    (
      (streak (unwrap! (map-get? streaks { streak-id: streak-id }) err-not-found))
    )
    (asserts! (is-streak-owner streak-id tx-sender) err-unauthorized)
    
    (map-set streaks
      { streak-id: streak-id }
      (merge streak { is-active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get streak details
(define-read-only (get-streak (streak-id uint))
  (ok (map-get? streaks { streak-id: streak-id }))
)

;; Get daily action
(define-read-only (get-daily-action (streak-id uint) (day-number uint))
  (ok (map-get? daily-actions { streak-id: streak-id, day-number: day-number }))
)

;; Get suggestion
(define-read-only (get-suggestion (streak-id uint) (suggestion-id uint))
  (ok (map-get? streak-suggestions { streak-id: streak-id, suggestion-id: suggestion-id }))
)

;; Check if streak is at risk
(define-read-only (is-streak-at-risk (streak-id uint))
  (match (map-get? streaks { streak-id: streak-id })
    streak
      (let
        (
          (blocks-since-action (- stacks-block-height (get last-action-block streak)))
          (risk-threshold (- blocks-per-day grace-period-blocks))
        )
        (ok (>= blocks-since-action risk-threshold))
      )
    (ok false)
  )
)

;; Get total streaks
(define-read-only (get-total-streaks)
  (ok (var-get total-streaks))
)

;; Get total protected days
(define-read-only (get-total-protected-days)
  (ok (var-get total-protected-days))
)

;; Check if user owns streak
(define-read-only (is-owner (streak-id uint) (user principal))
  (ok (is-streak-owner streak-id user))
)

;; Get user's streak count
(define-read-only (get-user-streak-count (user principal))
  (ok (get-user-streak-count-value user))
)

;; Get user's streak by index
(define-read-only (get-user-streak-by-index (user principal) (index uint))
  (ok (map-get? user-streak-list { user: user, index: index }))
)

;; Get suggestion count for streak
(define-read-only (get-suggestion-count (streak-id uint))
  (ok (get-suggestion-count-value streak-id))
)

;; title: streak-protector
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

