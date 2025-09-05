;; Cipher-Flow-Navigator

;; Protocol response constants for transaction state management
(define-constant RESPONSE-MISSING-RECORD (err u404))
(define-constant RESPONSE-INVALID-IDENTIFIER (err u410))
(define-constant RESPONSE-INVALID-LOCATION (err u411))
(define-constant RESPONSE-INVALID-DESCRIPTION (err u412))
(define-constant RESPONSE-INVALID-SPECIFICATION (err u413))
(define-constant RESPONSE-NO-DATA-FOUND (err u414))
(define-constant RESPONSE-RECORD-EXISTS (err u409))

;; Protocol storage for individual contributor registration and management
(define-map contributor-registry
    principal
    {
        contributor-name: (string-ascii 100),
        skill-categories: (list 10 (string-ascii 50)),
        location-identifier: (string-ascii 100),
        profile-summary: (string-ascii 500)
    }
)

;; Protocol storage for organization registration and management
(define-map organization-registry
    principal
    {
        organization-name: (string-ascii 100),
        industry-type: (string-ascii 50),
        location-identifier: (string-ascii 100)
    }
)

;; Protocol storage for project posting and discovery management
(define-map project-registry
    principal
    {
        project-title: (string-ascii 100),
        project-description: (string-ascii 500),
        project-owner: principal,
        location-identifier: (string-ascii 100),
        required-skills: (list 10 (string-ascii 50))
    }
)

;; Protocol read function for project data retrieval
(define-read-only (get-project-information (project-key principal))
    (match (map-get? project-registry project-key)
        project-data (ok project-data)
        RESPONSE-MISSING-RECORD
    )
)

;; Protocol function for contributor profile creation
(define-public (create-contributor-profile
    (contributor-name (string-ascii 100))
    (skill-categories (list 10 (string-ascii 50)))
    (location-identifier (string-ascii 100))
    (profile-summary (string-ascii 500)))
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? contributor-registry caller-principal))
        )
        (if (is-none current-profile)
            (begin
                (if (or (is-eq contributor-name "")
                        (is-eq location-identifier "")
                        (is-eq (len skill-categories) u0)
                        (is-eq profile-summary ""))
                    (err RESPONSE-INVALID-DESCRIPTION)
                    (begin
                        (map-set contributor-registry caller-principal
                            {
                                contributor-name: contributor-name,
                                skill-categories: skill-categories,
                                location-identifier: location-identifier,
                                profile-summary: profile-summary
                            }
                        )
                        (ok "Contributor profile created successfully in protocol.")
                    )
                )
            )
            (err RESPONSE-RECORD-EXISTS)
        )
    )
)

;; Protocol function for existing contributor profile modification
(define-public (modify-contributor-profile
    (contributor-name (string-ascii 100))
    (skill-categories (list 10 (string-ascii 50)))
    (location-identifier (string-ascii 100))
    (profile-summary (string-ascii 500)))
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? contributor-registry caller-principal))
        )
        (if (is-some current-profile)
            (begin
                (if (or (is-eq contributor-name "")
                        (is-eq location-identifier "")
                        (is-eq (len skill-categories) u0)
                        (is-eq profile-summary ""))
                    (err RESPONSE-INVALID-DESCRIPTION)
                    (begin
                        (map-set contributor-registry caller-principal
                            {
                                contributor-name: contributor-name,
                                skill-categories: skill-categories,
                                location-identifier: location-identifier,
                                profile-summary: profile-summary
                            }
                        )
                        (ok "Contributor profile modified successfully in protocol.")
                    )
                )
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Protocol function for contributor profile removal
(define-public (remove-contributor-profile)
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? contributor-registry caller-principal))
        )
        (if (is-some current-profile)
            (begin
                (map-delete contributor-registry caller-principal)
                (ok "Contributor profile removed successfully from protocol.")
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Protocol function for organization profile creation
(define-public (create-organization-profile
    (organization-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-identifier (string-ascii 100)))
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? organization-registry caller-principal))
        )
        (if (is-none current-profile)
            (begin
                (if (or (is-eq organization-name "")
                        (is-eq industry-type "")
                        (is-eq location-identifier ""))
                    (err RESPONSE-INVALID-LOCATION)
                    (begin
                        (map-set organization-registry caller-principal
                            {
                                organization-name: organization-name,
                                industry-type: industry-type,
                                location-identifier: location-identifier
                            }
                        )
                        (ok "Organization profile created successfully in protocol.")
                    )
                )
            )
            (err RESPONSE-RECORD-EXISTS)
        )
    )
)

;; Protocol function for existing organization profile modification
(define-public (modify-organization-profile
    (organization-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-identifier (string-ascii 100)))
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? organization-registry caller-principal))
        )
        (if (is-some current-profile)
            (begin
                (if (or (is-eq organization-name "")
                        (is-eq industry-type "")
                        (is-eq location-identifier ""))
                    (err RESPONSE-INVALID-LOCATION)
                    (begin
                        (map-set organization-registry caller-principal
                            {
                                organization-name: organization-name,
                                industry-type: industry-type,
                                location-identifier: location-identifier
                            }
                        )
                        (ok "Organization profile modified successfully in protocol.")
                    )
                )
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Protocol function for organization profile removal
(define-public (remove-organization-profile)
    (let
        (
            (caller-principal tx-sender)
            (current-profile (map-get? organization-registry caller-principal))
        )
        (if (is-some current-profile)
            (begin
                (map-delete organization-registry caller-principal)
                (ok "Organization profile removed successfully from protocol.")
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Protocol function for project posting creation
(define-public (create-project-posting
    (project-title (string-ascii 100))
    (project-description (string-ascii 500))
    (location-identifier (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-principal tx-sender)
            (current-posting (map-get? project-registry caller-principal))
        )
        (if (is-none current-posting)
            (begin
                (if (or (is-eq project-title "")
                        (is-eq project-description "")
                        (is-eq location-identifier "")
                        (is-eq (len required-skills) u0))
                    (err RESPONSE-INVALID-SPECIFICATION)
                    (begin
                        (map-set project-registry caller-principal
                            {
                                project-title: project-title,
                                project-description: project-description,
                                project-owner: caller-principal,
                                location-identifier: location-identifier,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project posting created successfully in protocol.")
                    )
                )
            )
            (err RESPONSE-RECORD-EXISTS)
        )
    )
)

;; Protocol function for existing project posting modification
(define-public (modify-project-posting
    (project-title (string-ascii 100))
    (project-description (string-ascii 500))
    (location-identifier (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-principal tx-sender)
            (current-posting (map-get? project-registry caller-principal))
        )
        (if (is-some current-posting)
            (begin
                (if (or (is-eq project-title "")
                        (is-eq project-description "")
                        (is-eq location-identifier "")
                        (is-eq (len required-skills) u0))
                    (err RESPONSE-INVALID-SPECIFICATION)
                    (begin
                        (map-set project-registry caller-principal
                            {
                                project-title: project-title,
                                project-description: project-description,
                                project-owner: caller-principal,
                                location-identifier: location-identifier,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project posting modified successfully in protocol.")
                    )
                )
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Protocol function for project posting removal
(define-public (remove-project-posting)
    (let
        (
            (caller-principal tx-sender)
            (current-posting (map-get? project-registry caller-principal))
        )
        (if (is-some current-posting)
            (begin
                (map-delete project-registry caller-principal)
                (ok "Project posting removed successfully from protocol.")
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

