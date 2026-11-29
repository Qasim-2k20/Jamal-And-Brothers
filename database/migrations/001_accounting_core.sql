CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE accounts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    code varchar(30) NOT NULL,
    name varchar(200) NOT NULL,
    account_type varchar(30) NOT NULL,
    parent_id uuid REFERENCES accounts(id),
    is_posting boolean NOT NULL DEFAULT TRUE,
    is_active boolean NOT NULL DEFAULT TRUE,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NOT NULL,
    updated_at timestamptz,
    updated_by uuid,
    row_version bigint NOT NULL DEFAULT 0,
    UNIQUE (tenant_id, code)
);

CREATE TABLE fiscal_years (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    year integer NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'Open',
    UNIQUE (tenant_id, year)
);

CREATE TABLE fiscal_periods (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    fiscal_year_id uuid NOT NULL REFERENCES fiscal_years(id),
    period_number smallint NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'Open',
    UNIQUE (tenant_id, fiscal_year_id, period_number)
);

CREATE TABLE tax_codes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    code varchar(30) NOT NOT NULL,
    name varchar(200) NOT NULL,
    tax_nature varchar(30) NOT NULL,
    sale_applicable boolean NOT NULL DEFAULT FALSE,
    purchase_applicable boolean NOT NULL DEFAULT FALSE,
    input_account_id uuid REFERENCES accounts(id),
    output_account_id uuid REFERENCES accounts(id),
    province varchar(100),
    is_active boolean NOT NULL DEFAULT TRUE,
    UNIQUE (tenant_id, code)
);

CREATE TABLE tax_rates (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    tax_code_id uuid NOT NULL REFERENCES tax_codes(id),
    rate_percent numeric(8,4) NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    CHECK (rate_percent >= 0)
);

CREATE TABLE journals (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    fiscal_period_id uuid NOT NULL REFERENCES fiscal_periods(id),
    journal_number varchar(50) NOT NULL,
    journal_date date NOT NULL,
    posting_date date NOT NULL,
    source_module varchar(30) NOT NULL,
    source_document_type varchar(50) NOT NULL,
    source_document_id uuid,
    idempotency_key varchar(100) NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'Draft',
    narration varchar(500),
    posted_at timestamptz,
    posted_by uuid,
    reversed_by uuid REFERENCES journals(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NOT NULL,
    row_version bigint NOT NULL DEFAULT 0,
    UNIQUE (tenant_id, journal_number),
    UNIQUE (tenant_id, idempotency_key)
);

CREATE TABLE journal_lines (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    journal_id uuid NOT NULL REFERENCES journals(id) ON DELETE CASCADE,
    account_id uuid NOT NULL REFERENCES accounts(id),
    debit_paisa bigint NOT NULL DEFAULT 0,
    credit_paisa bigint NOT NULL DEFAULT 0,
    description varchar(500),
    party_type varchar(20),
    party_id uuid,
    CHECK (debit_paisa >= 0),
    CHECK (credit_paisa >= 0),
    CHECK ((debit_paisa = 0) <> (credit_paisa = 0))
);

CREATE TABLE opening_balances (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    fiscal_year_id uuid NOT NULL REFERENCES fiscal_years(id),
    account_id uuid NOT NULL REFERENCES accounts(id),
    debit_paisa bigint NOT NULL DEFAULT 0,
    credit_paisa bigint NOT NULL DEFAULT 0,
    journal_id uuid REFERENCES journals(id),
    approved_at timestamptz,
    approved_by uuid,
    CHECK (debit_paisa >= 0),
    CHECK (credit_paisa >= 0),
    UNIQUE (tenant_id, fiscal_year_id, account_id)
);

CREATE INDEX idx_journals_tenant_posting ON journals (tenant_id, posting_date);
CREATE INDEX idx_journal_lines_account ON journal_lines (tenant_id, account_id);
CREATE INDEX idx_tax_rates_effective ON tax_rates (tenant_id, tax_code_id, effective_from);

CREATE OR REPLACE FUNCTION validate_balanced_journal(p_journal_id uuid)
RETURNS boolean LANGUAGE sql AS $$
    SELECT COALESCE(SUM(debit_paisa), 0) = COALESCE(SUM(credit_paisa), 0)
    FROM journal_lines
    WHERE journal_id = p_journal_id
$$;
