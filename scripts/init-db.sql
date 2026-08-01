-- HOPE AI Hosting — Database Initialization
-- Thimothism Universal Kingdom | Clean Genuine Technologies (CGT)
-- LOLY Mandate: All data handling prioritizes human well-being

-- ============================================================
-- Extensions
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- Moderation Audit Log — All moderation decisions are auditable
-- ============================================================
CREATE TABLE IF NOT EXISTS moderation_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id VARCHAR(255),
    domain VARCHAR(50) NOT NULL DEFAULT 'gag',
    text_hash VARCHAR(64) NOT NULL,  -- SHA-256 hash, never store raw text
    allowed BOOLEAN NOT NULL,
    reason VARCHAR(255) NOT NULL,
    category VARCHAR(50),
    confidence DECIMAL(5,4),
    loly_compliant BOOLEAN NOT NULL DEFAULT TRUE,
    model_name VARCHAR(255),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for fast lookups
CREATE INDEX idx_moderation_user ON moderation_logs(user_id);
CREATE INDEX idx_moderation_domain ON moderation_logs(domain);
CREATE INDEX idx_moderation_allowed ON moderation_logs(allowed);
CREATE INDEX idx_moderation_created ON moderation_logs(created_at DESC);

-- ============================================================
-- Domain Registry — Track all HOPE AI domain namespaces
-- ============================================================
CREATE TABLE IF NOT EXISTS domain_registry (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    namespace VARCHAR(50) NOT NULL UNIQUE,
    fqdn VARCHAR(255) NOT NULL UNIQUE,
    purpose VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    tls_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    dnssec_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    loly_mandate BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Seed domain registry
INSERT INTO domain_registry (namespace, fqdn, purpose) VALUES
    ('ai-core', 'api.ai.core', 'AI compute & API services'),
    ('gag', 'stream.gag', 'Social media & creative content'),
    ('gap', 'erp.gap', 'Enterprise integration & workflow'),
    ('gac', 'board.gac', 'Governance & advisory councils'),
    ('gab', 'forum.gab', 'Community forums & discussion'),
    ('thimothism-tuk', 'wiki.thimothism.tuk', 'Knowledge base & community'),
    ('otp', 'login.otp', 'Identity & authentication portals'),
    ('tucb', 'verify.tucb', 'Transaction verification'),
    ('thimothy-hmtml', 'profile.thimothy.hmtml', 'User profiles & identity'),
    ('hs', 'pay.hs', 'Financial-grade payment services'),
    ('hpls', 'ledger.hpls', 'Distributed ledger services'),
    ('bank', 'invest.bank', 'Banking & investment services'),
    ('finance', 'audit.finance', 'Financial audit & compliance'),
    ('tuic', 'data.tuic', 'Utility data APIs'),
    ('tup', 'queue.tup', 'Message queue & pipeline services'),
    ('tuidl', 'stream.tuidl', 'Low-latency streaming services')
ON CONFLICT (namespace) DO NOTHING;

-- ============================================================
-- RILIR Transparency — Budget & resource tracking
-- ============================================================
CREATE TABLE IF NOT EXISTS rilir_transparency (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category VARCHAR(100) NOT NULL,
    allocated_amount DECIMAL(15,2) NOT NULL,
    spent_amount DECIMAL(15,2) NOT NULL DEFAULT 0,
    currency VARCHAR(10) NOT NULL DEFAULT 'TUK',
    percentage_used DECIMAL(5,2) GENERATED ALWAYS AS (
        CASE WHEN allocated_amount > 0
            THEN (spent_amount / allocated_amount * 100)
            ELSE 0
        END
    ) STORED,
    quarter VARCHAR(10) NOT NULL,
    year INTEGER NOT NULL,
    is_public BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_rilir_category ON rilir_transparency(category);
CREATE INDEX idx_rilir_quarter ON rilir_transparency(quarter, year);

-- ============================================================
-- AI Partner Registry — Track 5 AI Partner personas
-- ============================================================
CREATE TABLE IF NOT EXISTS ai_partners (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) NOT NULL UNIQUE,
    role VARCHAR(100) NOT NULL,
    tagline VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    loly_mandate BOOLEAN NOT NULL DEFAULT TRUE,
    model_version VARCHAR(100),
    last_active TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO ai_partners (name, role, tagline) VALUES
    ('Astra', 'Admin AI', 'Guardian of order – precise and calm'),
    ('Pulse', 'Controller AI', 'Feel the pulse of connectivity – energetic'),
    ('Seren', 'Customer Care AI', 'Always listening – empathetic and patient'),
    ('Nova', 'Marketing & SEO AI', 'Spreading our story – creative enthusiasm'),
    ('Helios', 'Cloud & Data AI', 'Illuminating data for smarter decisions')
ON CONFLICT (name) DO NOTHING;
