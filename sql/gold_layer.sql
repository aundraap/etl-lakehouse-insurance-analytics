CREATE TABLE FactPayments (
    payment_sk            INTEGER PRIMARY KEY AUTOINCREMENT,
    payment_id            TEXT NOT NULL,
    claim_sk              INTEGER NOT NULL,
    policy_sk             INTEGER NOT NULL,
    adjuster_sk           INTEGER,
    payment_date_sk       INTEGER NOT NULL,
    payment_amount        REAL NOT NULL,
    payment_method        TEXT,
    payment_status        TEXT,
    is_partial_payment    INTEGER,
    is_final_payment      INTEGER,
    is_reversal           INTEGER,
    load_timestamp        TEXT DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (claim_sk)        REFERENCES FactClaims(claim_sk),
    FOREIGN KEY (policy_sk)       REFERENCES DimPolicy(policy_sk),
    FOREIGN KEY (adjuster_sk)     REFERENCES DimAdjuster(adjuster_sk),
    FOREIGN KEY (payment_date_sk) REFERENCES DimDate(date_sk)
);

CREATE TABLE stg_payments (
    payment_id          TEXT,
    claim_id            TEXT,
    policy_number       TEXT,
    adjuster_id         TEXT,
    payment_date        TEXT,
    payment_amount      REAL,
    payment_method      TEXT,
    payment_status      TEXT,
    is_partial_payment  INTEGER,
    is_final_payment    INTEGER,
    is_reversal         INTEGER
);

CREATE TABLE stg_FactPayments AS
SELECT
    payment_id,
    claim_id,
    policy_number,
    adjuster_id,
    payment_date,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
FROM stg_payments;

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,

    fc.claim_sk,

    dp.policy_sk,

    da.adjuster_sk,

    dd.date_sk AS payment_date_sk,

    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal

FROM stg_FactPayments s

LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id

LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_number

LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id

LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;

PRAGMA table_info(FactClaims);

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,

    fc.claim_key,  -- corrected surrogate key

    dp.policy_sk,
    da.adjuster_sk,
    dd.date_sk,

    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal

FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_number
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;

PRAGMA table_info(DimPolicy);

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,

    fc.claim_key,          -- from FactClaims

    dp.policy_key,         -- from DimPolicy (was dp.policy_sk)

    da.adjuster_sk,
    dd.date_sk,

    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal

FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_number
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;

PRAGMA table_info(DimAdjuster);

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,

    fc.claim_key,          -- FactClaims surrogate key

    dp.policy_key,         -- DimPolicy surrogate key

    da.adjuster_key,       -- DimAdjuster surrogate key (corrected)

    dd.date_sk,

    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal

FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_number
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;

SELECT
    s.payment_id,
    fc.claim_key,
    dp.policy_key,
    da.adjuster_key,
    dd.date_sk
FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_number
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date
LIMIT 10;

PRAGMA table_info(DimDate);

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,

    fc.claim_key,          -- FactClaims surrogate key

    dp.policy_key,         -- DimPolicy surrogate key

    da.adjuster_key,       -- DimAdjuster surrogate key

    dd.date_key,           -- DimDate surrogate key (corrected)

    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal

FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_number
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;

PRAGMA table_info(DimPolicy);

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,

    fc.claim_key,          -- FactClaims surrogate key

    dp.policy_key,         -- DimPolicy surrogate key

    da.adjuster_key,       -- DimAdjuster surrogate key

    dd.date_key,           -- DimDate surrogate key

    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal

FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_id       -- corrected join
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;


PRAGMA foreign_key_list(FactPayments);


ALTER TABLE FactPayments RENAME TO FactPayments_old;


CREATE TABLE FactPayments (
    payment_sk            INTEGER PRIMARY KEY AUTOINCREMENT,
    payment_id            TEXT NOT NULL,
    claim_sk              INTEGER NOT NULL,
    policy_sk             INTEGER NOT NULL,
    adjuster_sk           INTEGER,
    payment_date_sk       INTEGER NOT NULL,
    payment_amount        REAL NOT NULL,
    payment_method        TEXT,
    payment_status        TEXT,
    is_partial_payment    INTEGER,
    is_final_payment      INTEGER,
    is_reversal           INTEGER,
    load_timestamp        TEXT DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (claim_sk)        REFERENCES FactClaims(claim_key),
    FOREIGN KEY (policy_sk)       REFERENCES DimPolicy(policy_key),
    FOREIGN KEY (adjuster_sk)     REFERENCES DimAdjuster(adjuster_key),
    FOREIGN KEY (payment_date_sk) REFERENCES DimDate(date_key)   -- FIXED
);

DROP TABLE FactPayments_old;

INSERT INTO FactPayments (
    payment_id,
    claim_sk,
    policy_sk,
    adjuster_sk,
    payment_date_sk,
    payment_amount,
    payment_method,
    payment_status,
    is_partial_payment,
    is_final_payment,
    is_reversal
)
SELECT
    s.payment_id,
    fc.claim_key,
    dp.policy_key,
    da.adjuster_key,
    dd.date_key,
    s.payment_amount,
    s.payment_method,
    s.payment_status,
    s.is_partial_payment,
    s.is_final_payment,
    s.is_reversal
FROM stg_FactPayments s
LEFT JOIN FactClaims fc
    ON s.claim_id = fc.claim_id
LEFT JOIN DimPolicy dp
    ON s.policy_number = dp.policy_id
LEFT JOIN DimAdjuster da
    ON s.adjuster_id = da.adjuster_id
LEFT JOIN DimDate dd
    ON dd.full_date = s.payment_date;


SELECT * FROM FactPayments WHERE claim_sk IS NULL;

SELECT * FROM FactPayments WHERE policy_sk IS NULL;

SELECT * FROM FactPayments WHERE payment_date_sk IS NULL;

SELECT claim_sk, SUM(payment_amount)
FROM FactPayments
GROUP BY claim_sk;


PRAGMA table_info(FactPayments);
PRAGMA table_info(DimPolicy);

SELECT policy_id, COUNT(*)
FROM DimPolicy
GROUP BY policy_id
HAVING COUNT(*) > 1;

SELECT claim_id, COUNT(*)
FROM FactClaims
GROUP BY claim_id
HAVING COUNT(*) > 1;


SELECT payment_amount
FROM FactPayments
WHERE typeof(payment_amount) != 'real';

SELECT payment_date
FROM stg_payments
WHERE payment_date NOT LIKE '____-__-__';

SELECT COUNT(*) - COUNT(claim_id) AS null_claim_ids
FROM FactClaims;

SELECT fp.*
FROM FactPayments fp
LEFT JOIN FactClaims fc
    ON fp.claim_sk = fc.claim_key
WHERE fc.claim_key IS NULL;

SELECT
    COUNT(*) AS total_payments,
    SUM(CASE WHEN fc.claim_key IS NULL THEN 1 ELSE 0 END) AS missing_claim_fk
FROM FactPayments fp
LEFT JOIN FactClaims fc
    ON fp.claim_sk = fc.claim_key;


SELECT fp.*
FROM FactPayments fp
LEFT JOIN DimPolicy dp
    ON fp.policy_sk = dp.policy_key
WHERE dp.policy_key IS NULL;

SELECT
    COUNT(*) AS total_payments,
    SUM(CASE WHEN dp.policy_key IS NULL THEN 1 ELSE 0 END) AS missing_policy_fk
FROM FactPayments fp
LEFT JOIN DimPolicy dp
    ON fp.policy_sk = dp.policy_key;


SELECT fp.*
FROM FactPayments fp
LEFT JOIN DimAdjuster da
    ON fp.adjuster_sk = da.adjuster_key
WHERE fp.adjuster_sk IS NOT NULL
  AND da.adjuster_key IS NULL;

SELECT
    COUNT(*) AS total_non_null_adjuster_sk,
    SUM(CASE WHEN da.adjuster_key IS NULL THEN 1 ELSE 0 END) AS missing_adjuster_fk
FROM FactPayments fp
LEFT JOIN DimAdjuster da
    ON fp.adjuster_sk = da.adjuster_key
WHERE fp.adjuster_sk IS NOT NULL;


SELECT fp.*
FROM FactPayments fp
LEFT JOIN DimDate dd
    ON fp.payment_date_sk = dd.date_key
WHERE dd.date_key IS NULL;

SELECT
    COUNT(*) AS total_payments,
    SUM(CASE WHEN dd.date_key IS NULL THEN 1 ELSE 0 END) AS missing_date_fk
FROM FactPayments fp
LEFT JOIN DimDate dd
    ON fp.payment_date_sk = dd.date_key;


SELECT payment_id, payment_amount
FROM FactPayments
WHERE typeof(payment_amount) NOT IN ('real', 'integer');

SELECT claim_id, claim_amount
FROM FactClaims
WHERE typeof(claim_amount) NOT IN ('real', 'integer');

SELECT payment_id, payment_amount
FROM FactPayments
WHERE payment_amount GLOB '*[^0-9.-]*';

SELECT payment_id, payment_date
FROM stg_payments
WHERE payment_date NOT LIKE '____-__-__';

SELECT payment_date_sk
FROM FactPayments
WHERE payment_date_sk NOT IN (SELECT date_key FROM DimDate);

SELECT fp.*
FROM FactPayments fp
JOIN DimDate dd ON fp.payment_date_sk = dd.date_key
WHERE dd.full_date > DATE('now');

SELECT DISTINCT payment_method
FROM FactPayments
WHERE payment_method NOT IN ('Check', 'Credit Card', 'Debit', 'ACH', 'Cash', 'Unknown');

SELECT DISTINCT payment_status
FROM FactPayments
WHERE payment_status NOT IN ('Completed', 'Pending', 'Failed', 'Reversed', 'Unknown');

SELECT DISTINCT claim_status
FROM FactClaims
WHERE claim_status NOT IN ('Open', 'Closed', 'Pending', 'Denied', 'Unknown');

SELECT *
FROM FactPayments
WHERE typeof(claim_sk) != 'integer'
   OR typeof(policy_sk) != 'integer'
   OR (adjuster_sk IS NOT NULL AND typeof(adjuster_sk) != 'integer')
   OR typeof(payment_date_sk) != 'integer';

SELECT *
FROM FactPayments
WHERE payment_amount < 0 AND is_reversal = 0;

SELECT *
FROM FactPayments
WHERE payment_amount = 0 AND is_reversal = 0;

CREATE TABLE DimClaimStatus (
    status_key INTEGER PRIMARY KEY AUTOINCREMENT,
    raw_status TEXT NOT NULL,
    status_group TEXT NOT NULL
);

INSERT INTO DimClaimStatus (raw_status, status_group)
VALUES
    ('Open', 'Open'),
    ('Reopened', 'Open'),

    ('Pending', 'Pending'),
    ('Pending Investigation', 'Pending'),

    ('Closed', 'Closed'),
    ('Denied', 'Denied'),

    ('Unknown', 'Unknown');

ALTER TABLE FactClaims ADD COLUMN status_key INTEGER;

UPDATE FactClaims
SET status_key = (
    SELECT status_key
    FROM DimClaimStatus dcs
    WHERE dcs.raw_status = FactClaims.claim_status
);

SELECT claim_id, claim_status, status_key
FROM FactClaims
WHERE status_key IS NULL;


CREATE VIEW vw_FactClaims_Enriched AS
SELECT
    fc.*,
    dcs.status_group
FROM FactClaims fc
LEFT JOIN DimClaimStatus dcs
    ON fc.claim_status = dcs.raw_status;

   