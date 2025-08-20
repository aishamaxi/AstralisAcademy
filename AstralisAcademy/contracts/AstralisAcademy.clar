;; Astralis Academy Smart Contract
;; Elite space academies where cadets compete in stellar challenges for cosmic honors and STX scholarships
;; Astralis = Of the Stars, Shaping the Future of Space Exploration

;; ===========================================
;; ASTRALIS CONSTANTS
;; ===========================================

(define-constant academy-commander tx-sender)
(define-constant err-commander-only (err u100))
(define-constant err-challenge-not-found (err u101))
(define-constant err-already-enlisted (err u102))
(define-constant err-challenge-ended (err u103))
(define-constant err-insufficient-enrollment-fee (err u104))
(define-constant err-challenge-not-completed (err u105))
(define-constant err-invalid-challenge (err u106))
(define-constant err-no-scholarships-to-claim (err u107))
;; Constants for additional academy errors
(define-constant err-invalid-stellar-map (err u400))
(define-constant err-invalid-navigation-sequence (err u401))
(define-constant err-invalid-challenge-duration (err u402))
(define-constant err-empty-navigation-sequence (err u403))
(define-constant err-already-graded (err u404))
(define-constant err-performance-already-reviewed (err u405))
(define-constant err-invalid-enrollment-amount (err u406))
(define-constant err-insufficient-scholarship-fund (err u407))

;; ===========================================
;; ASTRALIS VARIABLES
;; ===========================================

(define-data-var next-challenge-id uint u1)
(define-data-var enrollment-fee uint u1000000) ;; 1 STX enrollment fee in microSTX
(define-data-var scholarship-fund uint u0)

;; ===========================================
;; ASTRALIS MAPS
;; ===========================================

(define-map astralis-challenges 
  { challenge-id: uint }
  {
    stellar-map: (string-ascii 200),
    optimal-navigation-sequence: (string-ascii 100),
    academy-instructor: principal,
    mission-launch-block: uint,
    mission-complete-block: uint,
    scholarship-pool: uint,
    enlisted-cadets: uint,
    graduating-cadets: uint,
    is-completed: bool,
    is-graded: bool
  }
)

(define-map cadet-submissions
  { challenge-id: uint, cadet: principal }
  { 
    navigation-sequence: (string-ascii 100),
    enlisted-at: uint,
    is-graduate: (optional bool),
    scholarships-claimed: bool
  }
)

(define-map challenge-graduates
  { challenge-id: uint }
  { 
    graduates: (list 100 principal),
    scholarships-per-graduate: uint
  }
)

(define-map cadet-records
  { cadet: principal }
  {
    challenges-attempted: uint,
    challenges-graduated: uint,
    total-scholarships: uint,
    graduation-streak: uint,
    elite-streak: uint
  }
)

;; ===========================================
;; ASTRALIS READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-astralis-challenge (challenge-id uint))
  (map-get? astralis-challenges { challenge-id: challenge-id })
)

(define-read-only (get-challenge-info (challenge-id uint))
  (match (get-astralis-challenge challenge-id)
    challenge-data (some {
      stellar-map: (get stellar-map challenge-data),
      academy-instructor: (get academy-instructor challenge-data),
      mission-complete-block: (get mission-complete-block challenge-data),
      scholarship-pool: (get scholarship-pool challenge-data),
      enlisted-cadets: (get enlisted-cadets challenge-data),
      is-completed: (get is-completed challenge-data)
    })
    none
  )
)

(define-read-only (get-cadet-submission (challenge-id uint) (cadet principal))
  (map-get? cadet-submissions { challenge-id: challenge-id, cadet: cadet })
)

(define-read-only (get-challenge-graduates (challenge-id uint))
  (map-get? challenge-graduates { challenge-id: challenge-id })
)

(define-read-only (get-cadet-record (cadet principal))
  (default-to 
    { challenges-attempted: u0, challenges-graduated: u0, total-scholarships: u0, graduation-streak: u0, elite-streak: u0 }
    (map-get? cadet-records { cadet: cadet })
  )
)

(define-read-only (get-current-challenge-id)
  (- (var-get next-challenge-id) u1)
)

(define-read-only (get-next-challenge-id)
  (var-get next-challenge-id)
)

(define-read-only (get-enrollment-fee)
  (var-get enrollment-fee)
)

(define-read-only (get-scholarship-fund)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-challenge-active (challenge-id uint))
  (match (get-astralis-challenge challenge-id)
    challenge-data (and 
      (>= stacks-block-height (get mission-launch-block challenge-data))
      (< stacks-block-height (get mission-complete-block challenge-data))
      (not (get is-completed challenge-data))
    )
    false
  )
)

(define-read-only (can-claim-scholarships (challenge-id uint) (cadet principal))
  (match (get-cadet-submission challenge-id cadet)
    submission-data (and
      (is-some (get is-graduate submission-data))
      (is-eq (unwrap-panic (get is-graduate submission-data)) true)
      (not (get scholarships-claimed submission-data))
    )
    false
  )
)

;; ===========================================
;; ASTRALIS PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-cadet-record (cadet principal) (graduated bool) (scholarships uint))
  (let ((current-record (get-cadet-record cadet)))
    (let ((new-streak (if graduated (+ (get graduation-streak current-record) u1) u0)))
      (map-set cadet-records
        { cadet: cadet }
        {
          challenges-attempted: (+ (get challenges-attempted current-record) u1),
          challenges-graduated: (if graduated (+ (get challenges-graduated current-record) u1) (get challenges-graduated current-record)),
          total-scholarships: (+ (get total-scholarships current-record) scholarships),
          graduation-streak: new-streak,
          elite-streak: (if (> new-streak (get elite-streak current-record)) 
                       new-streak 
                       (get elite-streak current-record))
        }
      )
    )
  )
)

(define-private (determine-challenge-graduates (challenge-id uint))
  (match (get-astralis-challenge challenge-id)
    challenge-data (begin
      (map-set astralis-challenges
        { challenge-id: challenge-id }
        (merge challenge-data { is-graded: true })
      )
      true
    )
    false
  )
)

(define-private (navigation-sequence-matches (seq1 (string-ascii 100)) (seq2 (string-ascii 100)))
  (is-eq seq1 seq2)
)

;; ===========================================
;; ASTRALIS PUBLIC FUNCTIONS
;; ===========================================

(define-public (launch-astralis-challenge (stellar-map (string-ascii 200)) (optimal-navigation-sequence (string-ascii 100)) (challenge-duration-blocks uint))
  (let ((challenge-id (var-get next-challenge-id)))
    (asserts! (> challenge-duration-blocks u0) err-invalid-challenge-duration)
    (asserts! (> (len stellar-map) u0) err-invalid-stellar-map)
    (asserts! (> (len optimal-navigation-sequence) u0) err-invalid-navigation-sequence)
    
    ;; Academy instructor contributes initial scholarship funds
    (try! (stx-transfer? (var-get enrollment-fee) tx-sender (as-contract tx-sender)))
    
    ;; Launch the challenge
    (map-set astralis-challenges
      { challenge-id: challenge-id }
      {
        stellar-map: stellar-map,
        optimal-navigation-sequence: optimal-navigation-sequence,
        academy-instructor: tx-sender,
        mission-launch-block: stacks-block-height,
        mission-complete-block: (+ stacks-block-height challenge-duration-blocks),
        scholarship-pool: (var-get enrollment-fee),
        enlisted-cadets: u0,
        graduating-cadets: u0,
        is-completed: false,
        is-graded: false
      }
    )
    
    ;; Increment challenge counter
    (var-set next-challenge-id (+ challenge-id u1))
    
    (ok challenge-id)
  )
)

(define-public (enlist-in-challenge (challenge-id uint) (navigation-sequence (string-ascii 100)))
  (let ((challenge-data (unwrap! (get-astralis-challenge challenge-id) err-challenge-not-found)))
    ;; Validate challenge is active
    (asserts! (is-challenge-active challenge-id) err-challenge-ended)
    (asserts! (is-none (get-cadet-submission challenge-id tx-sender)) err-already-enlisted)
    (asserts! (> (len navigation-sequence) u0) err-empty-navigation-sequence)
    
    ;; Cadet pays enrollment fee
    (try! (stx-transfer? (var-get enrollment-fee) tx-sender (as-contract tx-sender)))
    
    ;; Update challenge scholarship pool and cadet count
    (map-set astralis-challenges
      { challenge-id: challenge-id }
      (merge challenge-data { 
        scholarship-pool: (+ (get scholarship-pool challenge-data) (var-get enrollment-fee)),
        enlisted-cadets: (+ (get enlisted-cadets challenge-data) u1)
      })
    )
    
    ;; Record cadet's submission
    (map-set cadet-submissions
      { challenge-id: challenge-id, cadet: tx-sender }
      { 
        navigation-sequence: navigation-sequence, 
        enlisted-at: stacks-block-height,
        is-graduate: none,
        scholarships-claimed: false
      }
    )
    
    (ok true)
  )
)

(define-public (complete-astralis-challenge (challenge-id uint))
  (let ((challenge-data (unwrap! (get-astralis-challenge challenge-id) err-challenge-not-found)))
    (asserts! (>= stacks-block-height (get mission-complete-block challenge-data)) err-challenge-not-completed)
    (asserts! (not (get is-completed challenge-data)) err-challenge-ended)
    
    ;; Mark challenge as completed
    (map-set astralis-challenges
      { challenge-id: challenge-id }
      (merge challenge-data { is-completed: true })
    )
    
    ;; Determine challenge graduates
    (determine-challenge-graduates challenge-id)
    
    (ok true)
  )
)

(define-public (grade-astralis-challenge (challenge-id uint))
  (let ((challenge-data (unwrap! (get-astralis-challenge challenge-id) err-challenge-not-found)))
    (asserts! (get is-completed challenge-data) err-challenge-not-completed)
    (asserts! (not (get is-graded challenge-data)) err-already-graded)
    
    (map-set astralis-challenges
      { challenge-id: challenge-id }
      (merge challenge-data { is-graded: true })
    )
    
    (ok true)
  )
)

(define-public (review-cadet-submission (challenge-id uint) (cadet principal))
  (let (
    (challenge-data (unwrap! (get-astralis-challenge challenge-id) err-challenge-not-found))
    (submission-data (unwrap! (get-cadet-submission challenge-id cadet) err-challenge-not-found))
  )
    (asserts! (get is-completed challenge-data) err-challenge-not-completed)
    (asserts! (is-none (get is-graduate submission-data)) err-performance-already-reviewed)
    
    ;; Review if submission is graduating
    (let ((is-graduate (navigation-sequence-matches (get navigation-sequence submission-data) (get optimal-navigation-sequence challenge-data))))
      ;; Update submission record with graduate status
      (map-set cadet-submissions
        { challenge-id: challenge-id, cadet: cadet }
        (merge submission-data { is-graduate: (some is-graduate) })
      )
      
      ;; Update cadet record
      (update-cadet-record cadet is-graduate u0)
      
      (ok is-graduate)
    )
  )
)

(define-public (claim-scholarships (challenge-id uint))
  (let (
    (challenge-data (unwrap! (get-astralis-challenge challenge-id) err-challenge-not-found))
    (submission-data (unwrap! (get-cadet-submission challenge-id tx-sender) err-challenge-not-found))
  )
    (asserts! (get is-graded challenge-data) err-challenge-not-completed)
    (asserts! (can-claim-scholarships challenge-id tx-sender) err-no-scholarships-to-claim)
    
    ;; Calculate scholarship amount
    (let (
      (total-scholarship (get scholarship-pool challenge-data))
      (cadets (get enlisted-cadets challenge-data))
      (scholarship-amount (if (> cadets u0) (/ total-scholarship u2) u0))
    )
      
      ;; Transfer scholarships to graduate
      (try! (as-contract (stx-transfer? scholarship-amount tx-sender tx-sender)))
      
      ;; Mark scholarships as claimed
      (map-set cadet-submissions
        { challenge-id: challenge-id, cadet: tx-sender }
        (merge submission-data { scholarships-claimed: true })
      )
      
      ;; Update cadet record with scholarships
      (let ((current-record (get-cadet-record tx-sender)))
        (map-set cadet-records
          { cadet: tx-sender }
          (merge current-record { 
            total-scholarships: (+ (get total-scholarships current-record) scholarship-amount) 
          })
        )
      )
      
      (ok scholarship-amount)
    )
  )
)

;; ===========================================
;; ACADEMY COMMANDER FUNCTIONS
;; ===========================================

(define-public (set-enrollment-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender academy-commander) err-commander-only)
    (asserts! (> new-fee u0) err-invalid-enrollment-amount)
    (var-set enrollment-fee new-fee)
    (ok true)
  )
)

(define-public (emergency-complete-challenge (challenge-id uint))
  (begin
    (asserts! (is-eq tx-sender academy-commander) err-commander-only)
    (let ((challenge-data (unwrap! (get-astralis-challenge challenge-id) err-challenge-not-found)))
      (map-set astralis-challenges
        { challenge-id: challenge-id }
        (merge challenge-data { is-completed: true, is-graded: true })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-scholarship-fund (amount uint))
  (begin
    (asserts! (is-eq tx-sender academy-commander) err-commander-only)
    (let ((current-fund (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-fund) err-insufficient-scholarship-fund)
      (try! (as-contract (stx-transfer? amount tx-sender academy-commander)))
      (ok amount)
    )
  )
)