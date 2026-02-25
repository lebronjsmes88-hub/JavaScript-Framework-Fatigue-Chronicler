;; title: tutorial-obsolescence-speed-calculator
;; version: 1.0.0
;; summary: Calculates how fast tutorials become obsolete
;; description: Times how fast that Medium article becomes outdated (average: 4 months)

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-TUTORIAL-NOT-FOUND (err u201))
(define-constant ERR-INVALID-DATE (err u202))
(define-constant ERR-ALREADY-OBSOLETE (err u203))
(define-constant ERR-TUTORIAL-STILL-VALID (err u204))
(define-constant ERR-INVALID-VERSION (err u205))
(define-constant ERR-NO-BREAKING-CHANGES (err u206))
(define-constant AVERAGE-OBSOLESCENCE-DAYS u120) ;; 4 months average
(define-constant FAST-OBSOLESCENCE-DAYS u60)     ;; 2 months
(define-constant SLOW-OBSOLESCENCE-DAYS u180)    ;; 6 months
(define-constant MAX-ACCURACY-SCORE u100)
(define-constant BREAKING-CHANGE-IMPACT u20)

;; Data Variables
(define-data-var tutorial-counter uint u0)
(define-data-var total-tutorials uint u0)
(define-data-var total-obsolete-tutorials uint u0)
(define-data-var global-average-lifespan uint AVERAGE-OBSOLESCENCE-DAYS)

;; Data Maps
;; Stores tutorial information
(define-map tutorials
  { tutorial-id: uint }
  {
    title: (string-ascii 200),
    author: principal,
    publication-date: uint,
    framework-version: (string-ascii 20),
    obsolete-date: (optional uint),
    is-obsolete: bool,
    accuracy-score: uint,
    view-count: uint,
    breaking-changes-count: uint
  }
)

;; Tracks framework version changes
(define-map framework-versions
  { version-id: uint }
  {
    version-name: (string-ascii 20),
    release-date: uint,
    has-breaking-changes: bool,
    severity-level: uint
  }
)

;; Tracks breaking changes impact on tutorials
(define-map tutorial-breaking-changes
  { tutorial-id: uint, change-id: uint }
  {
    change-description: (string-ascii 150),
    impact-level: uint,
    recorded-at: uint,
    affected-sections: uint
  }
)

;; Tracks tutorial accuracy reports
(define-map tutorial-accuracy-reports
  { tutorial-id: uint, reporter: principal }
  {
    is-accurate: bool,
    report-date: uint,
    accuracy-rating: uint
  }
)

;; Tracks user tutorial engagement
(define-map user-tutorial-stats
  { user: principal }
  {
    tutorials-registered: uint,
    obsolete-reports-filed: uint,
    accuracy-reports-submitted: uint,
    average-tutorial-lifespan: uint
  }
)

;; Public Functions

;; Register a new tutorial
(define-public (register-tutorial (title (string-ascii 200)) (framework-version (string-ascii 20)) (publication-date uint))
  (let
    (
      (new-id (+ (var-get tutorial-counter) u1))
    )
    (asserts! (> publication-date u0) ERR-INVALID-DATE)
    
    (map-set tutorials
      { tutorial-id: new-id }
      {
        title: title,
        author: tx-sender,
        publication-date: publication-date,
        framework-version: framework-version,
        obsolete-date: none,
        is-obsolete: false,
        accuracy-score: MAX-ACCURACY-SCORE,
        view-count: u0,
        breaking-changes-count: u0
      }
    )
    
    (var-set tutorial-counter new-id)
    (var-set total-tutorials (+ (var-get total-tutorials) u1))
    (unwrap! (update-user-registration-stats tx-sender) ERR-NOT-AUTHORIZED)
    (ok new-id)
  )
)

;; Report a tutorial as obsolete
(define-public (report-obsolete (tutorial-id uint) (obsolete-date uint))
  (let
    (
      (tutorial (unwrap! (map-get? tutorials { tutorial-id: tutorial-id }) ERR-TUTORIAL-NOT-FOUND))
      (publication-date (get publication-date tutorial))
    )
    (asserts! (not (get is-obsolete tutorial)) ERR-ALREADY-OBSOLETE)
    (asserts! (> obsolete-date publication-date) ERR-INVALID-DATE)
    
    (map-set tutorials
      { tutorial-id: tutorial-id }
      (merge tutorial {
        obsolete-date: (some obsolete-date),
        is-obsolete: true,
        accuracy-score: (calculate-final-accuracy-score 
          publication-date 
          obsolete-date 
          (get breaking-changes-count tutorial)
        )
      })
    )
    
    (var-set total-obsolete-tutorials (+ (var-get total-obsolete-tutorials) u1))
    (unwrap! (update-user-obsolete-stats tx-sender tutorial-id) ERR-NOT-AUTHORIZED)
    (ok true)
  )
)

;; Record a breaking change that affects tutorials
(define-public (record-breaking-change 
  (tutorial-id uint) 
  (change-id uint)
  (description (string-ascii 150)) 
  (impact-level uint)
  (affected-sections uint)
)
  (let
    (
      (tutorial (unwrap! (map-get? tutorials { tutorial-id: tutorial-id }) ERR-TUTORIAL-NOT-FOUND))
    )
    (asserts! (<= impact-level u10) ERR-INVALID-VERSION)
    
    (map-set tutorial-breaking-changes
      { tutorial-id: tutorial-id, change-id: change-id }
      {
        change-description: description,
        impact-level: impact-level,
        recorded-at: burn-block-height,
        affected-sections: affected-sections
      }
    )
    
    ;; Update tutorial with breaking change count and reduce accuracy
    (map-set tutorials
      { tutorial-id: tutorial-id }
      (merge tutorial {
        breaking-changes-count: (+ (get breaking-changes-count tutorial) u1),
        accuracy-score: (if (>= (get accuracy-score tutorial) BREAKING-CHANGE-IMPACT)
                           (- (get accuracy-score tutorial) BREAKING-CHANGE-IMPACT)
                           u0)
      })
    )
    (ok true)
  )
)

;; Submit accuracy report for a tutorial
(define-public (submit-accuracy-report (tutorial-id uint) (is-accurate bool) (accuracy-rating uint))
  (let
    (
      (tutorial (unwrap! (map-get? tutorials { tutorial-id: tutorial-id }) ERR-TUTORIAL-NOT-FOUND))
    )
    (asserts! (<= accuracy-rating MAX-ACCURACY-SCORE) ERR-INVALID-VERSION)
    
    (map-set tutorial-accuracy-reports
      { tutorial-id: tutorial-id, reporter: tx-sender }
      {
        is-accurate: is-accurate,
        report-date: burn-block-height,
        accuracy-rating: accuracy-rating
      }
    )
    
    (unwrap! (update-user-accuracy-stats tx-sender) ERR-NOT-AUTHORIZED)
    (ok true)
  )
)

;; Increment tutorial view count
(define-public (increment-view-count (tutorial-id uint))
  (let
    (
      (tutorial (unwrap! (map-get? tutorials { tutorial-id: tutorial-id }) ERR-TUTORIAL-NOT-FOUND))
    )
    (map-set tutorials
      { tutorial-id: tutorial-id }
      (merge tutorial {
        view-count: (+ (get view-count tutorial) u1)
      })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get tutorial details
(define-read-only (get-tutorial-details (tutorial-id uint))
  (ok (map-get? tutorials { tutorial-id: tutorial-id }))
)

;; Calculate obsolescence speed for a tutorial
(define-read-only (calculate-obsolescence-speed (tutorial-id uint))
  (let
    (
      (tutorial (unwrap! (map-get? tutorials { tutorial-id: tutorial-id }) ERR-TUTORIAL-NOT-FOUND))
      (pub-date (get publication-date tutorial))
      (obs-date (unwrap! (get obsolete-date tutorial) ERR-TUTORIAL-STILL-VALID))
      (lifespan (- obs-date pub-date))
    )
    (ok {
      tutorial-id: tutorial-id,
      lifespan-days: lifespan,
      speed-category: (categorize-obsolescence-speed lifespan),
      vs-average: (if (< lifespan AVERAGE-OBSOLESCENCE-DAYS) "faster" "slower"),
      accuracy-score: (get accuracy-score tutorial)
    })
  )
)

;; Get tutorial lifespan
(define-read-only (get-tutorial-lifespan (tutorial-id uint))
  (let
    (
      (tutorial (unwrap! (map-get? tutorials { tutorial-id: tutorial-id }) ERR-TUTORIAL-NOT-FOUND))
    )
    (ok {
      publication-date: (get publication-date tutorial),
      obsolete-date: (get obsolete-date tutorial),
      is-obsolete: (get is-obsolete tutorial),
      days-alive: (match (get obsolete-date tutorial)
        obs-date (- obs-date (get publication-date tutorial))
        (- burn-block-height (get publication-date tutorial))
      )
    })
  )
)

;; Get breaking change details
(define-read-only (get-breaking-change (tutorial-id uint) (change-id uint))
  (ok (map-get? tutorial-breaking-changes { tutorial-id: tutorial-id, change-id: change-id }))
)

;; Get accuracy report
(define-read-only (get-accuracy-report (tutorial-id uint) (reporter principal))
  (ok (map-get? tutorial-accuracy-reports { tutorial-id: tutorial-id, reporter: reporter }))
)

;; Get user tutorial statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-tutorial-stats { user: user }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-tutorials: (var-get total-tutorials),
    total-obsolete: (var-get total-obsolete-tutorials),
    obsolescence-rate: (if (> (var-get total-tutorials) u0)
                          (/ (* (var-get total-obsolete-tutorials) u100) (var-get total-tutorials))
                          u0),
    average-lifespan: (var-get global-average-lifespan)
  })
)

;; Get total tutorials count
(define-read-only (get-total-tutorials)
  (ok (var-get total-tutorials))
)

;; Private Functions

;; Update user registration statistics
(define-private (update-user-registration-stats (user principal))
  (let
    (
      (user-stats (default-to
        {
          tutorials-registered: u0,
          obsolete-reports-filed: u0,
          accuracy-reports-submitted: u0,
          average-tutorial-lifespan: u0
        }
        (map-get? user-tutorial-stats { user: user })
      ))
    )
    (map-set user-tutorial-stats
      { user: user }
      (merge user-stats {
        tutorials-registered: (+ (get tutorials-registered user-stats) u1)
      })
    )
    (ok true)
  )
)

;; Update user obsolete report statistics
(define-private (update-user-obsolete-stats (user principal) (tutorial-id uint))
  (let
    (
      (user-stats (default-to
        {
          tutorials-registered: u0,
          obsolete-reports-filed: u0,
          accuracy-reports-submitted: u0,
          average-tutorial-lifespan: u0
        }
        (map-get? user-tutorial-stats { user: user })
      ))
    )
    (map-set user-tutorial-stats
      { user: user }
      (merge user-stats {
        obsolete-reports-filed: (+ (get obsolete-reports-filed user-stats) u1)
      })
    )
    (ok true)
  )
)

;; Update user accuracy report statistics
(define-private (update-user-accuracy-stats (user principal))
  (let
    (
      (user-stats (default-to
        {
          tutorials-registered: u0,
          obsolete-reports-filed: u0,
          accuracy-reports-submitted: u0,
          average-tutorial-lifespan: u0
        }
        (map-get? user-tutorial-stats { user: user })
      ))
    )
    (map-set user-tutorial-stats
      { user: user }
      (merge user-stats {
        accuracy-reports-submitted: (+ (get accuracy-reports-submitted user-stats) u1)
      })
    )
    (ok true)
  )
)

;; Calculate final accuracy score based on lifespan and breaking changes
(define-private (calculate-final-accuracy-score (pub-date uint) (obs-date uint) (breaking-changes uint))
  (let
    (
      (lifespan (- obs-date pub-date))
      (base-score (if (>= lifespan SLOW-OBSOLESCENCE-DAYS)
                     u90
                     (if (>= lifespan AVERAGE-OBSOLESCENCE-DAYS)
                        u70
                        u40)))
      (penalty (* breaking-changes BREAKING-CHANGE-IMPACT))
    )
    (if (>= base-score penalty)
       (- base-score penalty)
       u0)
  )
)

;; Categorize obsolescence speed
(define-private (categorize-obsolescence-speed (lifespan uint))
  (if (< lifespan FAST-OBSOLESCENCE-DAYS)
      "very-fast"
      (if (< lifespan AVERAGE-OBSOLESCENCE-DAYS)
         "fast"
         (if (< lifespan SLOW-OBSOLESCENCE-DAYS)
            "average"
            "slow"
         )
      )
  )
)

