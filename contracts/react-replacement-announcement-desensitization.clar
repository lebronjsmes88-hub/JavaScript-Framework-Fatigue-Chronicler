;; title: react-replacement-announcement-desensitization
;; version: 1.0.0
;; summary: Tracks developer desensitization to React replacement announcements
;; description: Measures declining enthusiasm for each 'revolutionary new way to build UIs'

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ANNOUNCEMENT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-HYPE-LEVEL (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INVALID-ENTHUSIASM (err u104))
(define-constant ERR-USER-NOT-FOUND (err u105))
(define-constant MAX-HYPE-LEVEL u100)
(define-constant MIN-ENTHUSIASM-LEVEL u0)
(define-constant MAX-ENTHUSIASM-LEVEL u100)
(define-constant INITIAL-ENTHUSIASM u100)
(define-constant FATIGUE-THRESHOLD u50)

;; Data Variables
(define-data-var announcement-counter uint u0)
(define-data-var total-announcements uint u0)
(define-data-var global-fatigue-average uint u100)

;; Data Maps
;; Stores framework announcement details
(define-map announcements
  { announcement-id: uint }
  {
    framework-name: (string-ascii 100),
    hype-level: uint,
    timestamp: uint,
    total-votes: uint,
    credibility-score: uint,
    creator: principal,
    is-active: bool
  }
)

;; Tracks user engagement with announcements
(define-map user-announcement-interactions
  { user: principal, announcement-id: uint }
  {
    has-voted: bool,
    vote-value: uint,
    interaction-timestamp: uint
  }
)

;; Tracks individual user fatigue metrics
(define-map user-fatigue-data
  { user: principal }
  {
    current-enthusiasm: uint,
    announcements-seen: uint,
    total-votes-cast: uint,
    fatigue-score: uint,
    last-updated: uint,
    is-desensitized: bool
  }
)

;; Tracks framework voting results
(define-map framework-votes
  { announcement-id: uint, voter: principal }
  {
    vote-weight: uint,
    voted-at: uint
  }
)

;; Public Functions

;; Record a new framework announcement
(define-public (record-announcement (framework-name (string-ascii 100)) (hype-level uint))
  (let
    (
      (new-id (+ (var-get announcement-counter) u1))
      (current-time burn-block-height)
    )
    (asserts! (<= hype-level MAX-HYPE-LEVEL) ERR-INVALID-HYPE-LEVEL)
    (map-set announcements
      { announcement-id: new-id }
      {
        framework-name: framework-name,
        hype-level: hype-level,
        timestamp: current-time,
        total-votes: u0,
        credibility-score: u50,
        creator: tx-sender,
        is-active: true
      }
    )
    (var-set announcement-counter new-id)
    (var-set total-announcements (+ (var-get total-announcements) u1))
    (unwrap! (increment-user-exposure tx-sender) ERR-NOT-AUTHORIZED)
    (ok new-id)
  )
)

;; Vote on framework credibility
(define-public (vote-on-framework (announcement-id uint) (vote-value uint))
  (let
    (
      (announcement (unwrap! (map-get? announcements { announcement-id: announcement-id }) ERR-ANNOUNCEMENT-NOT-FOUND))
      (existing-vote (map-get? user-announcement-interactions { user: tx-sender, announcement-id: announcement-id }))
    )
    (asserts! (<= vote-value MAX-HYPE-LEVEL) ERR-INVALID-HYPE-LEVEL)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (get is-active announcement) ERR-ANNOUNCEMENT-NOT-FOUND)
    
    ;; Record the vote
    (map-set user-announcement-interactions
      { user: tx-sender, announcement-id: announcement-id }
      {
        has-voted: true,
        vote-value: vote-value,
        interaction-timestamp: burn-block-height
      }
    )
    
    (map-set framework-votes
      { announcement-id: announcement-id, voter: tx-sender }
      {
        vote-weight: vote-value,
        voted-at: burn-block-height
      }
    )
    
    ;; Update announcement stats
    (map-set announcements
      { announcement-id: announcement-id }
      (merge announcement {
        total-votes: (+ (get total-votes announcement) u1),
        credibility-score: (calculate-new-credibility (get credibility-score announcement) vote-value (get total-votes announcement))
      })
    )
    
    (unwrap! (update-user-voting-stats tx-sender) ERR-NOT-AUTHORIZED)
    (ok true)
  )
)

;; Update user's enthusiasm level based on exposure
(define-public (update-enthusiasm-level (new-enthusiasm uint))
  (let
    (
      (user-data (default-to 
        {
          current-enthusiasm: INITIAL-ENTHUSIASM,
          announcements-seen: u0,
          total-votes-cast: u0,
          fatigue-score: u0,
          last-updated: u0,
          is-desensitized: false
        }
        (map-get? user-fatigue-data { user: tx-sender })
      ))
    )
    (asserts! (<= new-enthusiasm MAX-ENTHUSIASM-LEVEL) ERR-INVALID-ENTHUSIASM)
    (asserts! (>= new-enthusiasm MIN-ENTHUSIASM-LEVEL) ERR-INVALID-ENTHUSIASM)
    
    (map-set user-fatigue-data
      { user: tx-sender }
      (merge user-data {
        current-enthusiasm: new-enthusiasm,
        last-updated: burn-block-height,
        is-desensitized: (< new-enthusiasm FATIGUE-THRESHOLD)
      })
    )
    (ok true)
  )
)

;; Deactivate an announcement (owner only)
(define-public (deactivate-announcement (announcement-id uint))
  (let
    (
      (announcement (unwrap! (map-get? announcements { announcement-id: announcement-id }) ERR-ANNOUNCEMENT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get creator announcement)) ERR-NOT-AUTHORIZED)
    (map-set announcements
      { announcement-id: announcement-id }
      (merge announcement { is-active: false })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get announcement details
(define-read-only (get-announcement-details (announcement-id uint))
  (ok (map-get? announcements { announcement-id: announcement-id }))
)

;; Calculate user's current fatigue score
(define-read-only (calculate-fatigue-score (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-fatigue-data { user: user }) ERR-USER-NOT-FOUND))
      (enthusiasm (get current-enthusiasm user-data))
      (announcements-seen (get announcements-seen user-data))
    )
    (ok {
      fatigue-score: (- MAX-ENTHUSIASM-LEVEL enthusiasm),
      is-fatigued: (< enthusiasm FATIGUE-THRESHOLD),
      exposure-count: announcements-seen,
      current-enthusiasm: enthusiasm
    })
  )
)

;; Get user's interaction with specific announcement
(define-read-only (get-user-interaction (user principal) (announcement-id uint))
  (ok (map-get? user-announcement-interactions { user: user, announcement-id: announcement-id }))
)

;; Get user fatigue data
(define-read-only (get-user-fatigue-data (user principal))
  (ok (map-get? user-fatigue-data { user: user }))
)

;; Get total announcements count
(define-read-only (get-total-announcements)
  (ok (var-get total-announcements))
)

;; Get global fatigue average
(define-read-only (get-global-fatigue-average)
  (ok (var-get global-fatigue-average))
)

;; Get framework vote details
(define-read-only (get-framework-vote (announcement-id uint) (voter principal))
  (ok (map-get? framework-votes { announcement-id: announcement-id, voter: voter }))
)

;; Private Functions

;; Increment user's announcement exposure
(define-private (increment-user-exposure (user principal))
  (let
    (
      (user-data (default-to 
        {
          current-enthusiasm: INITIAL-ENTHUSIASM,
          announcements-seen: u0,
          total-votes-cast: u0,
          fatigue-score: u0,
          last-updated: u0,
          is-desensitized: false
        }
        (map-get? user-fatigue-data { user: user })
      ))
      (new-seen (+ (get announcements-seen user-data) u1))
      (enthusiasm-decay (calculate-enthusiasm-decay new-seen))
      (new-enthusiasm (if (>= (get current-enthusiasm user-data) enthusiasm-decay)
                         (- (get current-enthusiasm user-data) enthusiasm-decay)
                         u0))
      (current-height burn-block-height)
    )
    (map-set user-fatigue-data
      { user: user }
      {
        current-enthusiasm: new-enthusiasm,
        announcements-seen: new-seen,
        total-votes-cast: (get total-votes-cast user-data),
        fatigue-score: (- MAX-ENTHUSIASM-LEVEL new-enthusiasm),
        last-updated: current-height,
        is-desensitized: (< new-enthusiasm FATIGUE-THRESHOLD)
      }
    )
    (ok true)
  )
)

;; Update user's voting statistics
(define-private (update-user-voting-stats (user principal))
  (let
    (
      (user-data (unwrap! (map-get? user-fatigue-data { user: user }) ERR-USER-NOT-FOUND))
      (current-height burn-block-height)
    )
    (map-set user-fatigue-data
      { user: user }
      (merge user-data {
        total-votes-cast: (+ (get total-votes-cast user-data) u1),
        last-updated: current-height
      })
    )
    (ok true)
  )
)

;; Calculate enthusiasm decay based on exposure
(define-private (calculate-enthusiasm-decay (exposure-count uint))
  (if (> exposure-count u10)
      u5
      (if (> exposure-count u5)
          u3
          u1
      )
  )
)

;; Calculate new credibility score
(define-private (calculate-new-credibility (current-score uint) (new-vote uint) (vote-count uint))
  (let
    (
      (total-score (+ (* current-score vote-count) new-vote))
      (new-count (+ vote-count u1))
    )
    (/ total-score new-count)
  )
)

