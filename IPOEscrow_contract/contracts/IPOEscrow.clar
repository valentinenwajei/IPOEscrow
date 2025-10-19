;; title: IPOEscrow
;; version: 1.0.0
;; summary: Multi-signature wallet for managing IPO proceeds
;; description: A smart contract managing IPO proceeds requiring underwriter, company, and regulatory approval

;; Error constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_ALREADY_INITIALIZED (err u101))
(define-constant ERR_NOT_INITIALIZED (err u102))
(define-constant ERR_ALREADY_APPROVED (err u103))
(define-constant ERR_INSUFFICIENT_APPROVALS (err u104))
(define-constant ERR_INSUFFICIENT_BALANCE (err u105))
(define-constant ERR_INVALID_AMOUNT (err u106))
(define-constant ERR_ALREADY_EXECUTED (err u107))
(define-constant ERR_TRANSACTION_NOT_FOUND (err u108))

;; Data variables
(define-data-var underwriter principal tx-sender)
(define-data-var company principal tx-sender)
(define-data-var regulator principal tx-sender)
(define-data-var is-initialized bool false)
(define-data-var transaction-nonce uint u0)

;; Data maps
(define-map transactions
  uint
  {
    recipient: principal,
    amount: uint,
    underwriter-approved: bool,
    company-approved: bool,
    regulator-approved: bool,
    executed: bool,
    memo: (string-ascii 256)
  }
)

;; Private functions

(define-private (is-underwriter (caller principal))
  (is-eq caller (var-get underwriter))
)

(define-private (is-company (caller principal))
  (is-eq caller (var-get company))
)

(define-private (is-regulator (caller principal))
  (is-eq caller (var-get regulator))
)

(define-private (is-authorized (caller principal))
  (or
    (is-underwriter caller)
    (or
      (is-company caller)
      (is-regulator caller)
    )
  )
)

(define-private (has-sufficient-approvals (tx-id uint))
  (match (map-get? transactions tx-id)
    transaction (and
      (get underwriter-approved transaction)
      (and
        (get company-approved transaction)
        (get regulator-approved transaction)
      )
    )
    false
  )
)

;; Read-only functions

(define-read-only (get-underwriter)
  (ok (var-get underwriter))
)

(define-read-only (get-company)
  (ok (var-get company))
)

(define-read-only (get-regulator)
  (ok (var-get regulator))
)

(define-read-only (get-contract-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

(define-read-only (get-transaction (tx-id uint))
  (ok (map-get? transactions tx-id))
)

(define-read-only (get-transaction-nonce)
  (ok (var-get transaction-nonce))
)

(define-read-only (is-contract-initialized)
  (ok (var-get is-initialized))
)

;; Public functions

(define-public (initialize (underwriter-address principal) (company-address principal) (regulator-address principal))
  (begin
    (asserts! (not (var-get is-initialized)) ERR_ALREADY_INITIALIZED)
    (var-set underwriter underwriter-address)
    (var-set company company-address)
    (var-set regulator regulator-address)
    (var-set is-initialized true)
    (ok true)
  )
)

(define-public (deposit (amount uint))
  (begin
    (asserts! (var-get is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

(define-public (propose-withdrawal (recipient principal) (amount uint) (memo (string-ascii 256)))
  (let
    (
      (tx-id (var-get transaction-nonce))
    )
    (asserts! (var-get is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-authorized tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)

    (map-set transactions tx-id
      {
        recipient: recipient,
        amount: amount,
        underwriter-approved: false,
        company-approved: false,
        regulator-approved: false,
        executed: false,
        memo: memo
      }
    )
    (var-set transaction-nonce (+ tx-id u1))
    (ok tx-id)
  )
)

(define-public (approve-as-underwriter (tx-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions tx-id) ERR_TRANSACTION_NOT_FOUND))
    )
    (asserts! (var-get is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-underwriter tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get underwriter-approved transaction)) ERR_ALREADY_APPROVED)
    (asserts! (not (get executed transaction)) ERR_ALREADY_EXECUTED)

    (map-set transactions tx-id
      (merge transaction { underwriter-approved: true })
    )
    (ok true)
  )
)

(define-public (approve-as-company (tx-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions tx-id) ERR_TRANSACTION_NOT_FOUND))
    )
    (asserts! (var-get is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-company tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get company-approved transaction)) ERR_ALREADY_APPROVED)
    (asserts! (not (get executed transaction)) ERR_ALREADY_EXECUTED)

    (map-set transactions tx-id
      (merge transaction { company-approved: true })
    )
    (ok true)
  )
)

(define-public (approve-as-regulator (tx-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions tx-id) ERR_TRANSACTION_NOT_FOUND))
    )
    (asserts! (var-get is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-regulator tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get regulator-approved transaction)) ERR_ALREADY_APPROVED)
    (asserts! (not (get executed transaction)) ERR_ALREADY_EXECUTED)

    (map-set transactions tx-id
      (merge transaction { regulator-approved: true })
    )
    (ok true)
  )
)

(define-public (execute-withdrawal (tx-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions tx-id) ERR_TRANSACTION_NOT_FOUND))
      (amount (get amount transaction))
      (recipient (get recipient transaction))
    )
    (asserts! (var-get is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-authorized tx-sender) ERR_UNAUTHORIZED)
    (asserts! (has-sufficient-approvals tx-id) ERR_INSUFFICIENT_APPROVALS)
    (asserts! (not (get executed transaction)) ERR_ALREADY_EXECUTED)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) amount) ERR_INSUFFICIENT_BALANCE)

    (try! (as-contract (stx-transfer? amount tx-sender recipient)))

    (map-set transactions tx-id
      (merge transaction { executed: true })
    )
    (ok true)
  )
)
