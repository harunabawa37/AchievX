;; Student Achievement NFTs - AchievX
;; A comprehensive smart contract for managing student achievement NFTs
;; Features: NFT minting, achievement metadata, institution authorization, transfers

;; ===== CONSTANTS =====

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-INVALID-PARAMS (err u400))
(define-constant ERR-TOKEN-NOT-FOUND (err u1001))
(define-constant ERR-NOT-OWNER (err u1002))
(define-constant ERR-ALREADY-MINTED (err u1003))
(define-constant ERR-INSTITUTION-NOT-AUTHORIZED (err u1004))
(define-constant ERR-INVALID-ACHIEVEMENT-TYPE (err u1005))
(define-constant ERR-INVALID-LEVEL (err u1006))
(define-constant ERR-TRANSFER-FAILED (err u1007))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant COLLECTION-NAME "AchievX Student Achievement NFTs")
(define-constant COLLECTION-SYMBOL "ACHIEVX")

;; Achievement categories
(define-constant CATEGORY-ACADEMIC "academic")
(define-constant CATEGORY-SPORTS "sports")
(define-constant CATEGORY-ARTS "arts")
(define-constant CATEGORY-LEADERSHIP "leadership")
(define-constant CATEGORY-STEM "stem")
(define-constant CATEGORY-COMMUNITY "community")

;; Achievement levels
(define-constant LEVEL-BRONZE "bronze")
(define-constant LEVEL-SILVER "silver")
(define-constant LEVEL-GOLD "gold")
(define-constant LEVEL-PLATINUM "platinum")

;; ===== DATA VARIABLES =====

;; Track the last minted token ID
(define-data-var last-token-id uint u0)

;; Contract owner for administrative functions
(define-data-var contract-owner principal CONTRACT-OWNER)

;; Base URI for token metadata
(define-data-var base-token-uri (string-ascii 200) "https://api.achievx.education/metadata/")

;; ===== DATA MAPS =====

;; Main NFT ownership mapping
(define-map token-owners uint principal)

;; Achievement metadata mapping
(define-map achievement-metadata uint
  {
    achievement-type: (string-ascii 50),
    category: (string-ascii 30),
    level: (string-ascii 20),
    description: (string-ascii 500),
    date-earned: uint,
    institution: principal,
    student: principal,
    metadata-uri: (string-ascii 200)
  }
)

;; Authorized institutions that can mint achievements
(define-map authorized-institutions principal bool)

;; Track achievements by category for filtering
(define-map achievements-by-category (string-ascii 30) (list 1000 uint))

;; Track achievements by student
(define-map student-achievements principal (list 100 uint))

;; Track achievements by institution
(define-map institution-achievements principal (list 1000 uint))

;; Achievement type registry
(define-map achievement-types (string-ascii 50) bool)

;; Token URI override mapping
(define-map token-uris uint (string-ascii 200))

;; ===== PRIVATE FUNCTIONS =====

;; Validate achievement category
(define-private (is-valid-category (category (string-ascii 30)))
  (or (is-eq category CATEGORY-ACADEMIC)
      (is-eq category CATEGORY-SPORTS)
      (is-eq category CATEGORY-ARTS)
      (is-eq category CATEGORY-LEADERSHIP)
      (is-eq category CATEGORY-STEM)
      (is-eq category CATEGORY-COMMUNITY))
)

;; Validate achievement level
(define-private (is-valid-level (level (string-ascii 20)))
  (or (is-eq level LEVEL-BRONZE)
      (is-eq level LEVEL-SILVER)
      (is-eq level LEVEL-GOLD)
      (is-eq level LEVEL-PLATINUM))
)

;; Generate token URI
(define-private (generate-token-uri (token-id uint))
  (concat (var-get base-token-uri) (int-to-ascii token-id))
)

;; Add token to category list
(define-private (add-to-category-list (category (string-ascii 30)) (token-id uint))
  (let ((current-list (default-to (list) (map-get? achievements-by-category category))))
    (map-set achievements-by-category category (unwrap! (as-max-len? (append current-list token-id) u1000) false))
  )
)

;; Add token to student list
(define-private (add-to-student-list (student principal) (token-id uint))
  (let ((current-list (default-to (list) (map-get? student-achievements student))))
    (map-set student-achievements student (unwrap! (as-max-len? (append current-list token-id) u100) false))
  )
)

;; Add token to institution list
(define-private (add-to-institution-list (institution principal) (token-id uint))
  (let ((current-list (default-to (list) (map-get? institution-achievements institution))))
    (map-set institution-achievements institution (unwrap! (as-max-len? (append current-list token-id) u1000) false))
  )
)

;; ===== SIP-009 IMPLEMENTATION =====

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
  (ok (some 
    (match (map-get? token-uris token-id)
      custom-uri custom-uri
      (generate-token-uri token-id)
    )
  ))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (ok (map-get? token-owners token-id))
)

;; Transfer function
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    ;; Verify sender is the owner
    (asserts! (is-eq sender (unwrap! (unwrap! (get-owner token-id) ERR-TOKEN-NOT-FOUND) ERR-TOKEN-NOT-FOUND)) ERR-NOT-OWNER)
    ;; Verify tx-sender is the owner or approved
    (asserts! (is-eq tx-sender sender) ERR-UNAUTHORIZED)
    ;; Transfer the token
    (map-set token-owners token-id recipient)
    ;; Print transfer event
    (print {
      type: "transfer",
      token-id: token-id,
      from: sender,
      to: recipient
    })
    (ok true)
  )
)

;; ===== PUBLIC FUNCTIONS =====

;; Mint new achievement NFT
(define-public (mint-achievement 
  (student principal)
  (achievement-type (string-ascii 50))
  (category (string-ascii 30))
  (level (string-ascii 20))
  (description (string-ascii 500))
  (metadata-uri (string-ascii 200))
)
  (let (
    (token-id (+ (var-get last-token-id) u1))
    (institution tx-sender)
  )
    ;; Validate institution is authorized
    (asserts! (default-to false (map-get? authorized-institutions institution)) ERR-INSTITUTION-NOT-AUTHORIZED)
    ;; Validate achievement category
    (asserts! (is-valid-category category) ERR-INVALID-PARAMS)
    ;; Validate achievement level
    (asserts! (is-valid-level level) ERR-INVALID-LEVEL)
    ;; Check achievement type exists or register it
    (map-set achievement-types achievement-type true)
    ;; Mint the NFT
    (map-set token-owners token-id student)
    ;; Store achievement metadata
    (map-set achievement-metadata token-id {
      achievement-type: achievement-type,
      category: category,
      level: level,
      description: description,
      date-earned: stacks-block-height,
      institution: institution,
      student: student,
      metadata-uri: metadata-uri
    })
    ;; Update tracking lists
    (add-to-category-list category token-id)
    (add-to-student-list student token-id)
    (add-to-institution-list institution token-id)
    ;; Update last token ID
    (var-set last-token-id token-id)
    ;; Print mint event
    (print {
      type: "mint",
      token-id: token-id,
      student: student,
      institution: institution,
      achievement-type: achievement-type,
      category: category,
      level: level
    })
    (ok token-id)
  )
)

;; Add authorized institution (only contract owner)
(define-public (add-authorized-institution (institution principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (map-set authorized-institutions institution true)
    (print { type: "institution-authorized", institution: institution })
    (ok true)
  )
)

;; Remove authorized institution (only contract owner)
(define-public (remove-authorized-institution (institution principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (map-delete authorized-institutions institution)
    (print { type: "institution-deauthorized", institution: institution })
    (ok true)
  )
)

;; Update base token URI (only contract owner)
(define-public (set-base-token-uri (new-uri (string-ascii 200)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (var-set base-token-uri new-uri)
    (print { type: "base-uri-updated", new-uri: new-uri })
    (ok true)
  )
)

;; Set custom token URI for specific token
(define-public (set-token-uri (token-id uint) (uri (string-ascii 200)))
  (begin
    (asserts! (is-some (map-get? token-owners token-id)) ERR-TOKEN-NOT-FOUND)
    (asserts! (or (is-eq tx-sender (var-get contract-owner))
                  (default-to false (map-get? authorized-institutions tx-sender))) ERR-UNAUTHORIZED)
    (map-set token-uris token-id uri)
    (print { type: "token-uri-updated", token-id: token-id, uri: uri })
    (ok true)
  )
)

;; Transfer ownership of contract (only current owner)
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (var-set contract-owner new-owner)
    (print { type: "ownership-transferred", new-owner: new-owner })
    (ok true)
  )
)

;; ===== READ-ONLY FUNCTIONS =====

;; Get achievement details
(define-read-only (get-achievement-details (token-id uint))
  (map-get? achievement-metadata token-id)
)

;; Check if institution is authorized
(define-read-only (is-authorized-institution (institution principal))
  (default-to false (map-get? authorized-institutions institution))
)

;; Get achievements by category
(define-read-only (get-achievements-by-category (category (string-ascii 30)))
  (default-to (list) (map-get? achievements-by-category category))
)

;; Get student's achievements
(define-read-only (get-student-achievements (student principal))
  (default-to (list) (map-get? student-achievements student))
)

;; Get institution's achievements
(define-read-only (get-institution-achievements (institution principal))
  (default-to (list) (map-get? institution-achievements institution))
)

;; Check if achievement type exists
(define-read-only (is-valid-achievement-type (achievement-type (string-ascii 50)))
  (default-to false (map-get? achievement-types achievement-type))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Get collection info
(define-read-only (get-collection-info)
  {
    name: COLLECTION-NAME,
    symbol: COLLECTION-SYMBOL,
    total-supply: (var-get last-token-id),
    base-uri: (var-get base-token-uri)
  }
)

;; Count achievements by level for a student
(define-read-only (count-student-achievements-by-level (student principal) (level (string-ascii 20)))
  (let ((student-tokens (get-student-achievements student)))
    (fold count-achievements-at-level student-tokens u0)
  )
)

;; Helper function for counting achievements by level
(define-private (count-achievements-at-level (token-id uint) (count uint))
  (match (get-achievement-details token-id)
    achievement (if (is-eq (get level achievement) LEVEL-GOLD) (+ count u1) count)
    count
  )
)

;; ===== INITIALIZATION =====

;; Initialize contract by adding deployer as authorized institution
(map-set authorized-institutions CONTRACT-OWNER true)

;; Register initial achievement types
(map-set achievement-types "Perfect Attendance" true)
(map-set achievement-types "Honor Roll" true)
(map-set achievement-types "Science Fair Winner" true)
(map-set achievement-types "Student Council President" true)
(map-set achievement-types "Varsity Sports" true)
(map-set achievement-types "Community Service Hours" true)

;; Print initialization event
(print { 
  type: "contract-initialized", 
  collection: COLLECTION-NAME,
  symbol: COLLECTION-SYMBOL,
  owner: CONTRACT-OWNER
})

;; title: student-achievement-nfts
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

