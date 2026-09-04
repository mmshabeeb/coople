import React, { useState, useEffect, useCallback } from 'react';
import { 
  Cpu, Key, Database, Globe, Check, Copy, Radio, 
  ShieldCheck, Layers, Terminal, Sparkles, Users, 
  Wifi, CheckCircle2, AlertTriangle, RefreshCw,
  Smartphone, Activity
} from 'lucide-react';

export default function TechSpecsHub() {
  const [activeTab, setActiveTab] = useState('hybrid');
  const [sessionKey, setSessionKey] = useState('k_sess_89f2a0b14c9d7e5f');
  const [epochCountdown, setEpochCountdown] = useState(72);
  const [generatedEpt, setGeneratedEpt] = useState('');
  const [copiedCode, setCopiedCode] = useState('');

  // Interactive Group BLE Mesh Simulator State
  const [simFormat, setSimFormat] = useState('quad'); // '1on1', 'quad', 'group'
  const [clusterDistance, setClusterDistance] = useState(2.2); // meters
  const [envPreset, setEnvPreset] = useState('hugamug'); // 'hugamug', 'beach', 'palaxi', 'drive'

  // Environmental presets for path-loss physics
  const envConfigs = {
    hugamug: {
      name: 'HugaMug Specialty Coffee',
      desc: 'Dense boutique cafe, timber/brick acoustics, moderate crowd',
      n: 2.2,
      rssi0: -42,
      noise: 2.5
    },
    beach: {
      name: 'Calicut Beach Walkway',
      desc: 'Open-air coastal maritime promenade, minimal RF reflection',
      n: 1.8,
      rssi0: -40,
      noise: 1.8
    },
    palaxi: {
      name: 'Palaxi Cineplex Lounge',
      desc: 'Reinforced concrete, escalators, multi-wall metal dampening',
      n: 2.7,
      rssi0: -45,
      noise: 3.2
    },
    drive: {
      name: 'Late Night Drive / Cabin',
      desc: 'Enclosed automotive Faraday frame, reflective close surfaces',
      n: 2.0,
      rssi0: -41,
      noise: 2.0
    }
  };

  const currentEnv = envConfigs[envPreset];

  const generateNewEpt = useCallback(() => {
    const epoch = Math.floor(Date.now() / 90000);
    let hash = 0;
    const str = `${sessionKey}_${epoch}`;
    for (let i = 0; i < str.length; i++) {
      hash = ((hash << 5) - hash) + str.charCodeAt(i);
      hash |= 0;
    }
    const hex = Math.abs(hash).toString(16).padStart(8, '0');
    const randomSuffix = Math.random().toString(16).substring(2, 10);
    setGeneratedEpt(`${hex}${randomSuffix}c001f9b3`);
  }, [sessionKey]);

  // 90-second epoch rotation simulator
  useEffect(() => {
    const timer = setInterval(() => {
      setEpochCountdown(prev => {
        if (prev <= 1) {
          generateNewEpt();
          return 90;
        }
        return prev - 1;
      });
    }, 1000);
    return () => clearInterval(timer);
  }, [generateNewEpt]);

  useEffect(() => {
    generateNewEpt();
  }, [generateNewEpt]);

  // Log-distance path loss calculation: RSSI = RSSI_0 - 10 * n * log10(d)
  const calculateRssi = (distance, nVal = currentEnv.n, r0Val = currentEnv.rssi0) => {
    const d = Math.max(0.4, distance);
    return Math.round(r0Val - 10 * nVal * (Math.log(d) / Math.LN10));
  };

  const currentRssi = calculateRssi(clusterDistance);
  const isSubThreeMeters = clusterDistance <= 3.0 && currentRssi >= -68;

  const copyToClipboard = (text, key) => {
    navigator.clipboard.writeText(text);
    setCopiedCode(key);
    setTimeout(() => setCopiedCode(''), 2000);
  };

  // Node configurations for simulator
  const simNodes = {
    '1on1': [
      { id: 'usr_maya', name: 'Maya Sen', gender: 'Female ♀', role: 'Host', angle: 0, offset: 0.1 },
      { id: 'usr_leo', name: 'Leo Varma', gender: 'Male ♂', role: 'Peer', angle: 180, offset: 0.2 }
    ],
    'quad': [
      { id: 'usr_maya', name: 'Maya Sen', gender: 'Female ♀', role: 'Host', angle: 45, offset: 0.1 },
      { id: 'usr_leo', name: 'Leo Varma', gender: 'Male ♂', role: 'Peer', angle: 135, offset: 0.2 },
      { id: 'usr_rohan', name: 'Rohan Kapoor', gender: 'Male ♂', role: 'Attendee', angle: 225, offset: -0.1 },
      { id: 'usr_aisha', name: 'Aisha Khan', gender: 'Female ♀', role: 'Attendee', angle: 315, offset: 0.3 }
    ],
    'group': [
      { id: 'usr_maya', name: 'Maya Sen', gender: 'Female ♀', role: 'Host', angle: 0, offset: 0.1 },
      { id: 'usr_leo', name: 'Leo Varma', gender: 'Male ♂', role: 'Attendee', angle: 60, offset: 0.2 },
      { id: 'usr_rohan', name: 'Rohan Kapoor', gender: 'Male ♂', role: 'Attendee', angle: 120, offset: -0.1 },
      { id: 'usr_aisha', name: 'Aisha Khan', gender: 'Female ♀', role: 'Attendee', angle: 180, offset: 0.3 },
      { id: 'usr_kabir', name: 'Kabir Mehta', gender: 'Male ♂', role: 'Attendee', angle: 240, offset: 0.0 },
      { id: 'usr_ananya', name: 'Ananya Pillai', gender: 'Female ♀', role: 'Attendee', angle: 300, offset: -0.2 }
    ]
  };

  const activeNodes = simNodes[simFormat];

  // Derive 16-byte packet chunks for inspector
  const packetChunks = [
    { label: 'Epoch Header', bytes: '4 Bytes', hex: `0x${generatedEpt.substring(0, 8)}`, desc: '32-bit big-endian epoch counter' },
    { label: 'Session HMAC', bytes: '8 Bytes', hex: `0x${generatedEpt.substring(8, 24)}`, desc: 'Truncated HMAC-SHA256 token' },
    { label: 'Salt Nonce', bytes: '2 Bytes', hex: `0x${generatedEpt.substring(24, 28)}`, desc: 'Dynamic beacon anti-replay salt' },
    { label: 'CRC-16', bytes: '2 Bytes', hex: `0x${generatedEpt.substring(28, 32)}`, desc: 'Packet parity error-check parity' }
  ];

  const postgresSchema = `-- =========================================================================
-- Coople Production DDL: Dating Identity, Micro-Proximity & Meets Schema
-- =========================================================================

-- Enable PostGIS Extension for zero-latency spatial polygon intersections
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- -------------------------------------------------------------------------
-- PART 1: CORE IDENTITY & DATING APP ATTRIBUTES
-- -------------------------------------------------------------------------

-- 1. Core User Identity & Account (Private / System)
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    phone_number VARCHAR(25) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    oauth_provider VARCHAR(50) DEFAULT 'Apple',
    date_of_birth DATE NOT NULL, -- Stored as YYYY-MM-DD; never displayed raw
    verification_status VARCHAR(20) DEFAULT 'verified' CHECK (verification_status IN ('unverified', 'pending', 'verified')),
    has_phone_verified BOOLEAN DEFAULT TRUE,
    has_id_check_badge BOOLEAN DEFAULT TRUE,
    is_shadowbanned BOOLEAN DEFAULT FALSE,
    report_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    last_active TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,

    -- Basic Discovery & Matching (Public / Filterable)
    display_name VARCHAR(50) NOT NULL, -- First name only or preferred moniker
    gender_identity VARCHAR(30) NOT NULL, -- 'Man', 'Woman', 'Non-binary', etc.
    bio TEXT,
    neighborhood VARCHAR(100) NOT NULL, -- e.g. "Beach Road, Kozhikode"
    city VARCHAR(100) DEFAULT 'Kozhikode',
    coordinates GEOMETRY(Point, 4326), -- Exact GPS (stored private)
    trust_score INT DEFAULT 96 CHECK (trust_score BETWEEN 0 AND 100)
);
CREATE INDEX idx_user_coords ON user_profiles USING GIST(coordinates);

-- 2. Visuals & Rich Media Gallery
CREATE TABLE user_media_gallery (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
    media_url TEXT NOT NULL,
    order_index INT NOT NULL CHECK (order_index BETWEEN 0 AND 5), -- 3-6 photos
    media_type VARCHAR(10) DEFAULT 'image' CHECK (media_type IN ('image', 'video')),
    is_primary BOOLEAN DEFAULT FALSE,
    caption VARCHAR(200),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Voice Prompt Note
CREATE TABLE user_voice_prompts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE UNIQUE,
    audio_url TEXT NOT NULL,
    duration_seconds INT NOT NULL CHECK (duration_seconds <= 60),
    prompt_question TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 4. Personality & Lifestyle Attributes
CREATE TABLE user_lifestyle_attributes (
    user_id UUID PRIMARY KEY REFERENCES user_profiles(id) ON DELETE CASCADE,
    height_cm INT CHECK (height_cm BETWEEN 100 AND 250), -- Filterable: Yes
    job_title VARCHAR(100),
    company VARCHAR(100),
    hide_company BOOLEAN DEFAULT FALSE,
    college VARCHAR(150),
    degree VARCHAR(100),
    children_status VARCHAR(30) DEFAULT 'Open', -- "Have kids", "Don't have kids", "Want kids", "Don't want kids", "Open"
    drinking VARCHAR(20) DEFAULT 'Socially',    -- Frequently, Socially, Rarely, Never, Sober
    smoking VARCHAR(20) DEFAULT 'Never',        -- Yes, Socially, Never
    exercise VARCHAR(20) DEFAULT 'Active',      -- Active, Sometimes, Rarely
    religion VARCHAR(50) DEFAULT 'Spiritual',   -- Multi-choice list + practicing
    politics VARCHAR(30) DEFAULT 'Moderate',    -- Liberal, Moderate, Conservative, Apolitical, Other
    zodiac_sign VARCHAR(30)                     -- Computed automatically from date_of_birth
);

-- 5. Engagement & Conversation Starters (Written Prompts & Connected Integrations)
CREATE TABLE user_prompts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
    prompt_id VARCHAR(50) NOT NULL,
    prompt_question TEXT NOT NULL,
    response_text VARCHAR(250) NOT NULL, -- Max 250 characters
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. Privacy & Discovery Controls
CREATE TABLE user_discovery_settings (
    user_id UUID PRIMARY KEY REFERENCES user_profiles(id) ON DELETE CASCADE,
    interested_in TEXT[] DEFAULT ARRAY['Men', 'Women'], -- Men, Women, Everyone, Non-binary
    max_distance_km INT DEFAULT 25 CHECK (max_distance_km BETWEEN 5 AND 100),
    min_age_pref INT DEFAULT 22 CHECK (min_age_pref >= 18),
    max_age_pref INT DEFAULT 34 CHECK (max_age_pref >= min_age_pref),
    relationship_intent VARCHAR(50) DEFAULT 'Long-term partner', -- Long-term, casual, marriage, short-term fun, new friends, figuring it out
    is_incognito BOOLEAN DEFAULT FALSE,       -- Ghost mode: hide from feed unless already swiped right
    hide_age BOOLEAN DEFAULT FALSE,           -- Premium flag
    hide_distance BOOLEAN DEFAULT FALSE,      -- Premium flag
    is_travel_mode BOOLEAN DEFAULT FALSE,     -- Travel mode toggle
    travel_coordinates GEOMETRY(Point, 4326)  -- Custom override coordinates
);

-- -------------------------------------------------------------------------
-- PART 2: VENUES, MEETS & GEOFENCING
-- -------------------------------------------------------------------------

-- 7. Partner Venues & Geofence Polygons (Tier 1 Macro Anchor)
CREATE TABLE partner_venues (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    city VARCHAR(100) DEFAULT 'Kozhikode',
    address TEXT NOT NULL,
    boundary_polygon GEOMETRY(Polygon, 4326) NOT NULL,
    macro_buffer_meters INT DEFAULT 50, -- 30m-70m Wake-up perimeter
    active_discount_perk VARCHAR(255) DEFAULT '15% Off Bills',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_venues_spatial ON partner_venues USING GIST(boundary_polygon);

-- 8. Meets & Group Rendezvous Catalog
CREATE TYPE meet_format_enum AS ENUM ('oneOnOne', 'twoMaleTwoFemale', 'equalGroup');

CREATE TABLE meets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    host_user_id UUID NOT NULL REFERENCES user_profiles(id),
    venue_id UUID NOT NULL REFERENCES partner_venues(id),
    title VARCHAR(200) NOT NULL, -- e.g. "Coffee @ HugaMug", "Morning Walk at Calicut Beach"
    purpose TEXT NOT NULL,       -- e.g. "Try pour-overs & talk design"
    category VARCHAR(50) NOT NULL,
    format meet_format_enum NOT NULL DEFAULT 'oneOnOne',
    male_capacity INT NOT NULL DEFAULT 1,
    female_capacity INT NOT NULL DEFAULT 1,
    scheduled_start TIMESTAMPTZ NOT NULL,
    scheduled_end TIMESTAMPTZ NOT NULL,
    required_interests TEXT[] DEFAULT '{}',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_meets_active ON meets(is_active, scheduled_start);

-- 9. Meet Attendees & Strict Gender Quota Ledger
CREATE TABLE meet_attendees (
    meet_id UUID NOT NULL REFERENCES meets(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
    verified_gender VARCHAR(10) NOT NULL CHECK (verified_gender IN ('male', 'female')),
    is_host BOOLEAN DEFAULT FALSE,
    in_venue_checkin_at TIMESTAMPTZ,
    ble_handshake_confirmed_at TIMESTAMPTZ,
    PRIMARY KEY (meet_id, user_id)
);

-- 10. Multi-Peer BLE Handshake Clusters (Tier 2 Sub-3m Attestation)
CREATE TABLE ble_cluster_handshakes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    meet_id UUID NOT NULL REFERENCES meets(id) ON DELETE CASCADE,
    session_key_hash VARCHAR(64) NOT NULL,
    quorum_size INT NOT NULL,            -- 2 for 1on1, 4 for Quad, 6 for Equal Group
    cluster_avg_rssi INT NOT NULL,       -- Sustained >= -68 dBm
    verified_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    lockout_expires_at TIMESTAMPTZ NOT NULL -- Now() + INTERVAL '15 minutes'
);

-- 11. Optical Fallback Ledger (QR / Cross-PIN verification when BLE congested)
CREATE TABLE optical_verifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    meet_id UUID NOT NULL REFERENCES meets(id) ON DELETE CASCADE,
    scanned_by_user_id UUID NOT NULL REFERENCES user_profiles(id),
    verified_pin VARCHAR(4) NOT NULL,
    confirmed_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 12. Trigger Function: Enforce Strict Equal Gender Quotas for Group Meets
CREATE OR REPLACE FUNCTION enforce_meet_gender_quotas()
RETURNS TRIGGER AS $$
DECLARE
    v_format meet_format_enum;
    v_male_count INT;
    v_female_count INT;
    v_male_cap INT;
    v_female_cap INT;
BEGIN
    SELECT format, male_capacity, female_capacity 
    INTO v_format, v_male_cap, v_female_cap 
    FROM meets WHERE id = NEW.meet_id;

    SELECT 
        COUNT(*) FILTER (WHERE verified_gender = 'male'),
        COUNT(*) FILTER (WHERE verified_gender = 'female')
    INTO v_male_count, v_female_count
    FROM meet_attendees WHERE meet_id = NEW.meet_id;

    IF NEW.verified_gender = 'male' AND v_male_count >= v_male_cap THEN
        RAISE EXCEPTION 'Male slots filled for this meet format (%)', v_format;
    ELSIF NEW.verified_gender = 'female' AND v_female_count >= v_female_cap THEN
        RAISE EXCEPTION 'Female slots filled for this meet format (%)', v_format;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verify_gender_slots
BEFORE INSERT ON meet_attendees
FOR EACH ROW EXECUTE FUNCTION enforce_meet_gender_quotas();`;

  return (
    <div style={{ maxWidth: '1280px', margin: '0 auto', padding: '24px', display: 'flex', flexDirection: 'column', gap: '28px' }}>
      
      {/* Header */}
      <div>
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
          <span className="badge badge-cyan">Engineering & Protocols v2.5</span>
          <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)' }}>Sub-3m Micro-Proximity & Mesh Cluster Specification</span>
        </div>
        <h1 style={{ fontSize: '2rem', fontWeight: 800, marginTop: '6px', color: 'var(--text-primary)' }}>
          Hybrid BLE Specs & Proximity Mesh Architecture
        </h1>
        <p style={{ color: 'var(--text-secondary)', fontSize: '0.95rem', marginTop: '4px' }}>
          Physics layer RF calibration, Tier 1 Geofence wake-up, Tier 2 Star-Mesh BLE Handshaking, and multi-peer cluster quorum attestation for <strong>1 on 1 Meets</strong>, <strong>2M + 2F Quads</strong>, and <strong>Equal M/F Groups</strong>.
        </p>
      </div>

      {/* Navigation Sub-Tabs */}
      <div style={{
        display: 'flex',
        borderBottom: '1px solid rgba(255, 255, 255, 0.1)',
        gap: '24px',
        overflowX: 'auto'
      }}>
        {[
          { id: 'hybrid', label: 'Hybrid "Anchor & Intersect" Model', icon: Cpu },
          { id: 'mesh', label: 'Multi-Peer BLE Mesh Simulator', icon: Users },
          { id: 'state', label: 'Battery & Duty-Cycle State Machine', icon: Activity },
          { id: 'comparison', label: 'Fixed Beacons vs P2P vs Hybrid', icon: Layers },
          { id: 'crypto', label: 'Rotating EPT Token Cryptography', icon: Key },
          { id: 'schemas', label: 'PostgreSQL & PostGIS Meets Schema', icon: Database },
          { id: 'api', label: 'REST & WebSocket Protocol Specs', icon: Globe }
        ].map(tab => {
          const Icon = tab.icon;
          const isActive = activeTab === tab.id;
          return (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id)}
              style={{
                background: 'transparent',
                border: 'none',
                borderBottom: isActive ? '2px solid var(--brand-pink)' : '2px solid transparent',
                color: isActive ? 'var(--text-primary)' : 'var(--text-muted)',
                fontWeight: isActive ? 600 : 500,
                fontSize: '0.9rem',
                fontFamily: 'var(--font-sans)',
                padding: '10px 4px',
                cursor: 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                whiteSpace: 'nowrap'
              }}
            >
              <Icon size={16} style={{ color: isActive ? 'var(--brand-pink)' : 'inherit' }} />
              {tab.label}
            </button>
          );
        })}
      </div>

      {/* TAB 1: HYBRID ARCHITECTURE & PHYSICS */}
      {activeTab === 'hybrid' && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
          <div className="glass-panel" style={{ padding: '28px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '16px' }}>
              <div>
                <h2 style={{ fontSize: '1.3rem', fontWeight: 800, display: 'flex', alignItems: 'center', gap: '10px' }}>
                  <Radio size={22} style={{ color: 'var(--brand-pink)' }} />
                  The 2-Tier "Anchor & Intersect" Physical Pipeline
                </h2>
                <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '6px', maxWidth: '820px', lineHeight: '1.6' }}>
                  Coople guarantees <strong>zero hardware overhead for partner venues</strong> while solving the <strong>iOS background peripheral sleep restriction</strong> and eliminating false positives (e.g. users across the street or on opposite ends of a large cafe).
                </p>
              </div>
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
                <span className="badge badge-rose">RSSI Cutoff: ≥ -68 dBm</span>
                <span className="badge badge-purple">Radius: ≤ 3.0 Meters</span>
                <span className="badge badge-emerald">Quorum Time: 5.0 Seconds</span>
              </div>
            </div>

            {/* 4 Pipeline Stages Cards */}
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))', gap: '16px', marginTop: '24px' }}>
              
              <div style={{ background: 'rgba(255, 255, 255, 0.03)', border: '1px solid rgba(6, 182, 212, 0.3)', borderRadius: 'var(--radius-md)', padding: '20px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-cyan">Tier 1: Macro Anchor</span>
                  <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>0% BLE Drain</span>
                </div>
                <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginTop: '12px' }}>OS Geofence Polygon</h3>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  A 30m–70m boundary polygon triggers entry via native iOS CoreLocation / Android Geofence API. Bluetooth radio remains dormant until <code>VENUE_ARRIVED</code> fires, preserving battery all day.
                </p>
              </div>

              <div style={{ background: 'rgba(255, 255, 255, 0.03)', border: '1px solid rgba(168, 85, 247, 0.3)', borderRadius: 'var(--radius-md)', padding: '20px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-purple">Session Coordination</span>
                  <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>Zero Pre-Chat</span>
                </div>
                <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginTop: '12px' }}>Ephemeral Seed Dispatch</h3>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  Central server pairs attendees of the scheduled Meet (1 on 1, 2M+2F, or Group) and dispatches a shared session seed $K_{session}$. High-priority push wakes the app into active scanning.
                </p>
              </div>

              <div style={{ background: 'rgba(255, 255, 255, 0.03)', border: '1px solid rgba(255, 90, 121, 0.3)', borderRadius: 'var(--radius-md)', padding: '20px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-rose">Tier 2: Micro Intersect</span>
                  <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>≤ 3m Precision</span>
                </div>
                <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginTop: '12px' }}>P2P BLE RSSI Quorum</h3>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  Custom 128-bit GATT service advertises rotating 90s EPT tokens. When all participants sustain RSSI ≥ -68 dBm for 5s, the 15-min digital lockout ring starts!
                </p>
              </div>

              <div style={{ background: 'rgba(255, 255, 255, 0.03)', border: '1px solid rgba(245, 158, 11, 0.3)', borderRadius: 'var(--radius-md)', padding: '20px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-amber">Optical Failsafe</span>
                  <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>100% Reliability</span>
                </div>
                <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginTop: '12px' }}>Dynamic Table QR & PIN</h3>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  If local radio frequency interference occurs or user has Bluetooth disabled, devices generate a rotating 30s optical QR and 4-digit mutual cross-PIN for manual table-side confirmation.
                </p>
              </div>

            </div>

            {/* Path Loss Physics Formula Box */}
            <div style={{ marginTop: '24px', background: '#07030c', borderRadius: 'var(--radius-md)', border: '1px solid rgba(255, 255, 255, 0.08)', padding: '20px' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px' }}>
                <h3 style={{ fontSize: '1rem', fontWeight: 700, color: 'var(--brand-pink)', display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <Sparkles size={16} />
                  Calibrated Indoor RF Path Loss Model (Calicut Field Tuned)
                </h3>
                <span className="badge badge-purple" style={{ fontFamily: 'var(--font-mono)' }}>RSSI_0 = -42 dBm | n = 2.2</span>
              </div>
              
              <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '8px', lineHeight: '1.6' }}>
                Bluetooth Low Energy 2.4 GHz signal propagation in commercial venues is modeled using the log-distance path loss formulation with zero-mean log-normal shadowing:
              </p>
              <div style={{ background: 'rgba(255, 255, 255, 0.05)', padding: '14px 20px', borderRadius: 'var(--radius-sm)', fontFamily: 'var(--font-mono)', fontSize: '0.95rem', color: '#A7F3D0', margin: '12px 0', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '8px' }}>
                <span>RSSI(d) = RSSI_0 - 10 · n · log₁₀(d) + X_σ</span>
                <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)' }}>Threshold: -68 dBm ⇄ 3.0m</span>
              </div>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
                Where $RSSI_0 = -42\text{ dBm}$ (measured at 1.0m calibrated reference distance), path-loss exponent $n = 2.2$ (calibrated for human body attenuation and cafe furnishings), and Gaussian shadowing noise $X_\sigma \approx 2.5\text{ dBm}$. This provides a mathematically robust cutoff preventing false matches between people seated at opposite ends of a cafe.
              </p>
            </div>
          </div>
        </div>
      )}

      {/* TAB 2: MULTI-PEER GROUP BLE MESH SIMULATOR */}
      {activeTab === 'mesh' && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
          <div className="glass-panel" style={{ padding: '28px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '16px' }}>
              <div>
                <h2 style={{ fontSize: '1.3rem', fontWeight: 800, display: 'flex', alignItems: 'center', gap: '10px' }}>
                  <Users size={22} style={{ color: 'var(--brand-purple)' }} />
                  Multi-Peer BLE Star-Mesh Quorum Simulator
                </h2>
                <p style={{ color: 'var(--text-secondary)', fontSize: '0.88rem', marginTop: '4px' }}>
                  Test physical table encounters for <strong>1 on 1 Meets</strong>, <strong>2M + 2F Quads</strong>, and <strong>Equal M/F Groups</strong> with real-time RF attenuation and SVG table-mesh layout.
                </p>
              </div>

              {/* Format Selector Pills */}
              <div style={{ display: 'flex', background: 'rgba(255, 255, 255, 0.05)', padding: '4px', borderRadius: 'var(--radius-pill)', border: '1px solid rgba(255, 255, 255, 0.1)' }}>
                <button
                  onClick={() => setSimFormat('1on1')}
                  style={{
                    padding: '6px 14px',
                    borderRadius: 'var(--radius-pill)',
                    border: 'none',
                    background: simFormat === '1on1' ? 'var(--brand-gradient)' : 'transparent',
                    color: '#fff',
                    fontWeight: 700,
                    fontSize: '0.8rem',
                    cursor: 'pointer'
                  }}
                >
                  1 on 1 (2 Nodes)
                </button>
                <button
                  onClick={() => setSimFormat('quad')}
                  style={{
                    padding: '6px 14px',
                    borderRadius: 'var(--radius-pill)',
                    border: 'none',
                    background: simFormat === 'quad' ? 'var(--brand-gradient)' : 'transparent',
                    color: '#fff',
                    fontWeight: 700,
                    fontSize: '0.8rem',
                    cursor: 'pointer'
                  }}
                >
                  2M + 2F Quad (4 Nodes)
                </button>
                <button
                  onClick={() => setSimFormat('group')}
                  style={{
                    padding: '6px 14px',
                    borderRadius: 'var(--radius-pill)',
                    border: 'none',
                    background: simFormat === 'group' ? 'var(--brand-gradient)' : 'transparent',
                    color: '#fff',
                    fontWeight: 700,
                    fontSize: '0.8rem',
                    cursor: 'pointer'
                  }}
                >
                  Equal Group (6 Nodes)
                </button>
              </div>
            </div>

            {/* Environment Preset Pills */}
            <div style={{ marginTop: '20px', display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
              <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', fontWeight: 600 }}>Calicut Environment Preset:</span>
              {Object.entries(envConfigs).map(([key, config]) => (
                <button
                  key={key}
                  onClick={() => setEnvPreset(key)}
                  style={{
                    background: envPreset === key ? 'rgba(255, 90, 121, 0.15)' : 'rgba(255, 255, 255, 0.04)',
                    border: `1px solid ${envPreset === key ? 'var(--brand-pink)' : 'rgba(255, 255, 255, 0.1)'}`,
                    borderRadius: 'var(--radius-sm)',
                    padding: '6px 12px',
                    color: envPreset === key ? '#fff' : 'var(--text-secondary)',
                    fontSize: '0.78rem',
                    fontWeight: 600,
                    cursor: 'pointer',
                    transition: 'all 0.2s ease'
                  }}
                >
                  {config.name} (n={config.n})
                </button>
              ))}
            </div>

            {/* Interactive Slider & Status */}
            <div style={{ marginTop: '20px', background: 'rgba(255, 255, 255, 0.03)', padding: '20px', borderRadius: 'var(--radius-md)', border: '1px solid rgba(255, 255, 255, 0.08)' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
                <div>
                  <span style={{ fontSize: '0.85rem', fontWeight: 700, color: 'var(--text-primary)' }}>
                    Physical Cluster Diameter / Table Distance:
                  </span>
                  <span style={{ fontSize: '1.2rem', fontWeight: 800, color: isSubThreeMeters ? 'var(--status-emerald)' : '#F87171', marginLeft: '10px' }}>
                    {clusterDistance.toFixed(1)} Meters
                  </span>
                </div>

                <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                  <div style={{ textAlign: 'right' }}>
                    <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Estimated BLE RSSI:</div>
                    <div style={{ fontFamily: 'var(--font-mono)', fontSize: '1.1rem', fontWeight: 800, color: isSubThreeMeters ? '#A7F3D0' : '#FECACA' }}>
                      {currentRssi} dBm
                    </div>
                  </div>
                  <div style={{
                    padding: '6px 14px',
                    borderRadius: 'var(--radius-pill)',
                    fontSize: '0.8rem',
                    fontWeight: 700,
                    background: isSubThreeMeters ? 'rgba(16, 185, 129, 0.15)' : 'rgba(239, 68, 68, 0.15)',
                    color: isSubThreeMeters ? 'var(--status-emerald)' : '#F87171',
                    border: `1px solid ${isSubThreeMeters ? 'rgba(16, 185, 129, 0.4)' : 'rgba(239, 68, 68, 0.4)'}`
                  }}>
                    {isSubThreeMeters ? '✓ Sub-3m Quorum Attested' : '⚠ Out of Range (> 3.0m)'}
                  </div>
                </div>
              </div>

              <input 
                type="range" 
                min="0.5" 
                max="8.0" 
                step="0.1" 
                value={clusterDistance}
                onChange={(e) => setClusterDistance(parseFloat(e.target.value))}
                style={{ width: '100%', marginTop: '16px', accentColor: 'var(--brand-pink)' }}
              />

              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', color: 'var(--text-dim)', marginTop: '4px' }}>
                <span>0.5m (Same Table Seating)</span>
                <span style={{ color: 'var(--status-emerald)', fontWeight: 700 }}>3.0m Threshold (-68 dBm)</span>
                <span>8.0m (Opposite Cafe Corner)</span>
              </div>
            </div>

            {/* SVG Interactive Table Topology Diagram */}
            <div style={{ marginTop: '24px', background: '#07030c', borderRadius: 'var(--radius-md)', border: '1px solid rgba(255, 255, 255, 0.08)', padding: '24px', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
              <div style={{ width: '100%', display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
                <span style={{ fontSize: '0.85rem', fontWeight: 700, color: 'var(--text-primary)', display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <Wifi size={16} style={{ color: 'var(--brand-pink)' }} />
                  Physical Table Star-Mesh Spatial Graph
                </span>
                <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                  Pairwise Mesh Links: {activeNodes.length === 2 ? 1 : activeNodes.length === 4 ? 6 : 15} channels
                </span>
              </div>

              {/* SVG Canvas */}
              <div style={{ width: '100%', maxWidth: '460px', height: '260px', position: 'relative' }}>
                <svg width="100%" height="100%" viewBox="0 0 460 260" style={{ overflow: 'visible' }}>
                  <defs>
                    <radialGradient id="tableGlow" cx="50%" cy="50%" r="50%">
                      <stop offset="0%" stopColor={isSubThreeMeters ? "rgba(16, 185, 129, 0.18)" : "rgba(239, 68, 68, 0.12)"} />
                      <stop offset="100%" stopColor="transparent" />
                    </radialGradient>
                  </defs>

                  {/* Table Surface */}
                  <circle cx="230" cy="130" r="75" fill="url(#tableGlow)" stroke={isSubThreeMeters ? "rgba(16, 185, 129, 0.4)" : "rgba(239, 68, 68, 0.3)"} strokeWidth="1.5" />
                  <circle cx="230" cy="130" r="45" fill="rgba(255, 255, 255, 0.03)" stroke="rgba(255, 255, 255, 0.1)" strokeDasharray="3 3" />
                  
                  {/* Table Center Status */}
                  <text x="230" y="125" textAnchor="middle" fill={isSubThreeMeters ? "#A7F3D0" : "#FCA5A5"} fontSize="10" fontWeight="700">
                    {isSubThreeMeters ? "QUORUM ACTIVE" : "SIGNAL ATTENUATED"}
                  </text>
                  <text x="230" y="142" textAnchor="middle" fill="var(--text-dim)" fontSize="9" fontFamily="var(--font-mono)">
                    {isSubThreeMeters ? "15-MIN LOCKOUT" : `d = ${clusterDistance.toFixed(1)}m`}
                  </text>

                  {/* Pairwise Mesh Lines */}
                  {activeNodes.map((nodeA, i) => {
                    const angleA = (nodeA.angle * Math.PI) / 180;
                    const rScale = Math.min(115, 75 + (clusterDistance - 0.5) * 12);
                    const xA = 230 + rScale * Math.cos(angleA);
                    const yA = 130 + rScale * Math.sin(angleA);

                    return activeNodes.slice(i + 1).map((nodeB) => {
                      const angleB = (nodeB.angle * Math.PI) / 180;
                      const xB = 230 + rScale * Math.cos(angleB);
                      const yB = 130 + rScale * Math.sin(angleB);

                      return (
                        <line
                          key={`${nodeA.id}-${nodeB.id}`}
                          x1={xA}
                          y1={yA}
                          x2={xB}
                          y2={yB}
                          stroke={isSubThreeMeters ? "rgba(16, 185, 129, 0.6)" : "rgba(239, 68, 68, 0.35)"}
                          strokeWidth={isSubThreeMeters ? "1.5" : "1"}
                          strokeDasharray={isSubThreeMeters ? "none" : "4 4"}
                        />
                      );
                    });
                  })}

                  {/* Node Pins */}
                  {activeNodes.map((node) => {
                    const angle = (node.angle * Math.PI) / 180;
                    const rScale = Math.min(115, 75 + (clusterDistance - 0.5) * 12);
                    const x = 230 + rScale * Math.cos(angle);
                    const y = 130 + rScale * Math.sin(angle);
                    const isFemale = node.gender.includes('Female');

                    return (
                      <g key={node.id} transform={`translate(${x}, ${y})`}>
                        <circle 
                          r="16" 
                          fill={isFemale ? "rgba(244, 114, 182, 0.25)" : "rgba(96, 165, 250, 0.25)"} 
                          stroke={isFemale ? "#F472B6" : "#60A5FA"} 
                          strokeWidth="2" 
                        />
                        <text x="0" y="4" textAnchor="middle" fill="#FFFFFF" fontSize="10" fontWeight="800">
                          {node.name.charAt(0)}
                        </text>
                        <text x="0" y="26" textAnchor="middle" fill="var(--text-secondary)" fontSize="8" fontWeight="600">
                          {node.name.split(' ')[0]}
                        </text>
                      </g>
                    );
                  })}
                </svg>
              </div>
            </div>

            {/* Simulated Nodes Table Mesh */}
            <div style={{ marginTop: '24px' }}>
              <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '12px', display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Wifi size={16} style={{ color: 'var(--brand-pink)' }} />
                Active BLE Star-Mesh Nodes ({activeNodes.length} Participants)
              </h3>

              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))', gap: '12px' }}>
                {activeNodes.map((node, i) => {
                  const nodeDist = Math.max(0.4, clusterDistance + node.offset);
                  const nodeRssi = calculateRssi(nodeDist);
                  const nodeOk = nodeDist <= 3.0 && nodeRssi >= -68;

                  return (
                    <div 
                      key={node.id} 
                      style={{
                        background: '#07030c',
                        border: `1px solid ${nodeOk ? 'rgba(16, 185, 129, 0.3)' : 'rgba(255, 255, 255, 0.08)'}`,
                        borderRadius: 'var(--radius-md)',
                        padding: '14px',
                        display: 'flex',
                        flexDirection: 'column',
                        gap: '8px'
                      }}
                    >
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                          <span style={{
                            width: '28px',
                            height: '28px',
                            borderRadius: '50%',
                            background: node.gender.includes('Female') ? 'rgba(244, 114, 182, 0.2)' : 'rgba(96, 165, 250, 0.2)',
                            color: node.gender.includes('Female') ? '#F472B6' : '#60A5FA',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            fontWeight: 700,
                            fontSize: '0.8rem'
                          }}>
                            {node.name.charAt(0)}
                          </span>
                          <div>
                            <div style={{ fontWeight: 700, fontSize: '0.85rem', color: '#fff' }}>{node.name}</div>
                            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>{node.gender} • {node.role}</div>
                          </div>
                        </div>

                        <span className={`badge ${nodeOk ? 'badge-emerald' : 'badge-rose'}`} style={{ fontSize: '0.7rem' }}>
                          {nodeOk ? 'SYNCED' : 'UNREACHABLE'}
                        </span>
                      </div>

                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.75rem', marginTop: '4px' }}>
                        <span style={{ color: 'var(--text-muted)' }}>Node Distance:</span>
                        <span style={{ fontFamily: 'var(--font-mono)', fontWeight: 600, color: '#fff' }}>{nodeDist.toFixed(1)}m</span>
                      </div>

                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.75rem' }}>
                        <span style={{ color: 'var(--text-muted)' }}>Measured RSSI:</span>
                        <span style={{ fontFamily: 'var(--font-mono)', fontWeight: 700, color: nodeOk ? '#A7F3D0' : '#F87171' }}>
                          {nodeRssi} dBm
                        </span>
                      </div>

                      <div style={{ fontSize: '0.65rem', fontFamily: 'var(--font-mono)', color: 'var(--text-dim)', background: 'rgba(255, 255, 255, 0.03)', padding: '4px 8px', borderRadius: '4px', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                        EPT: 0x{generatedEpt.substring(0, 10)}...{i}f
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Quorum Decision Alert */}
            <div style={{
              marginTop: '20px',
              padding: '16px',
              borderRadius: 'var(--radius-md)',
              background: isSubThreeMeters ? 'rgba(16, 185, 129, 0.08)' : 'rgba(245, 158, 11, 0.08)',
              border: `1px solid ${isSubThreeMeters ? 'rgba(16, 185, 129, 0.25)' : 'rgba(245, 158, 11, 0.25)'}`,
              display: 'flex',
              alignItems: 'center',
              gap: '12px'
            }}>
              {isSubThreeMeters ? (
                <CheckCircle2 size={20} style={{ color: 'var(--status-emerald)', flexShrink: 0 }} />
              ) : (
                <AlertTriangle size={20} style={{ color: '#F59E0B', flexShrink: 0 }} />
              )}
              <div style={{ fontSize: '0.85rem' }}>
                {isSubThreeMeters ? (
                  <span style={{ color: '#A7F3D0' }}>
                    <strong>Quorum Verified (All {activeNodes.length} Attendees Seated):</strong> Physical presence confirmed within 3.0 meters in {currentEnv.name}. The 15-Minute Digital Lockout Ring is initiated on all phones simultaneously.
                  </span>
                ) : (
                  <span style={{ color: '#FDE047' }}>
                    <strong>Awaiting Cluster Attestation:</strong> At {clusterDistance.toFixed(1)}m, signal is below -68 dBm cutoff in {currentEnv.name}. Attendees must be seated together at the table to trigger automatic handshake. Optical QR/PIN remains available as table-side fallback.
                  </span>
                )}
              </div>
            </div>

          </div>
        </div>
      )}

      {/* TAB 3: BATTERY & DUTY-CYCLE STATE MACHINE */}
      {activeTab === 'state' && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
          <div className="glass-panel" style={{ padding: '28px' }}>
            <h2 style={{ fontSize: '1.3rem', fontWeight: 800, display: 'flex', alignItems: 'center', gap: '10px' }}>
              <Activity size={22} style={{ color: 'var(--brand-pink)' }} />
              BLE Power Consumption & Duty-Cycling State Machine
            </h2>
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '6px', maxWidth: '820px' }}>
              Coople's state machine keeps the smartphone's Bluetooth radio completely dormant throughout normal daily use, activating high-frequency scanning only during the physical encounter window.
            </p>

            {/* 5 Stages Lifecycle Timeline */}
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(230px, 1fr))', gap: '14px', marginTop: '24px' }}>
              
              <div style={{ background: '#07030c', border: '1px solid rgba(255, 255, 255, 0.08)', borderRadius: 'var(--radius-md)', padding: '18px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-cyan">State 0</span>
                  <span style={{ fontSize: '0.75rem', color: '#10B981', fontWeight: 700 }}>0% Drain</span>
                </div>
                <h3 style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '10px' }}>Dormant Standby</h3>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  User is outside partner venues. BLE scanning and advertising are 100% OFF. OS CoreLocation geofence runs passively.
                </p>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-dim)', marginTop: '10px', fontFamily: 'var(--font-mono)' }}>
                  Duty Cycle: 0ms scan / 0ms adv
                </div>
              </div>

              <div style={{ background: '#07030c', border: '1px solid rgba(255, 255, 255, 0.08)', borderRadius: 'var(--radius-md)', padding: '18px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-purple">State 1</span>
                  <span style={{ fontSize: '0.75rem', color: 'var(--brand-pink)', fontWeight: 700 }}>~0.05% Drain</span>
                </div>
                <h3 style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '10px' }}>Macro Geofence Wake</h3>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  User enters venue polygon (r ≤ 50m). High-priority silent push delivers $K_{session}$ key and launches foreground radar.
                </p>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-dim)', marginTop: '10px', fontFamily: 'var(--font-mono)' }}>
                  OS Event: DID_ENTER_REGION
                </div>
              </div>

              <div style={{ background: '#07030c', border: '1px solid rgba(255, 90, 121, 0.3)', borderRadius: 'var(--radius-md)', padding: '18px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-rose">State 2</span>
                  <span style={{ fontSize: '0.75rem', color: '#F43F5E', fontWeight: 700 }}>~0.15% Burst</span>
                </div>
                <h3 style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '10px' }}>Micro-Burst Scan</h3>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  Active table discovery. 100ms scan window every 250ms with rotating EPT advertisements. Max timeout: 180 seconds.
                </p>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-dim)', marginTop: '10px', fontFamily: 'var(--font-mono)' }}>
                  Duty Cycle: 40% (100ms / 250ms)
                </div>
              </div>

              <div style={{ background: '#07030c', border: '1px solid rgba(16, 185, 129, 0.3)', borderRadius: 'var(--radius-md)', padding: '18px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-emerald">State 3</span>
                  <span style={{ fontSize: '0.75rem', color: '#10B981', fontWeight: 700 }}>~0.01% Drain</span>
                </div>
                <h3 style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '10px' }}>Quorum Lockout</h3>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  Sub-3m proximity attested! BLE advertising stops immediately. Scanner switches to ultra-low passive check (1s every 30s).
                </p>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-dim)', marginTop: '10px', fontFamily: 'var(--font-mono)' }}>
                  Duty Cycle: 3.3% (1s / 30s)
                </div>
              </div>

              <div style={{ background: '#07030c', border: '1px solid rgba(245, 158, 11, 0.3)', borderRadius: 'var(--radius-md)', padding: '18px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span className="badge badge-amber">State 4</span>
                  <span style={{ fontSize: '0.75rem', color: '#F59E0B', fontWeight: 700 }}>0% BLE</span>
                </div>
                <h3 style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '10px' }}>Optical Fallback</h3>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.5' }}>
                  If RF congestion prevents quorum after 180s, phone presents rolling 30s table QR code + mutual cross-PIN verification.
                </p>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-dim)', marginTop: '10px', fontFamily: 'var(--font-mono)' }}>
                  Optical: 4-digit PIN match
                </div>
              </div>

            </div>

            {/* Platform OS Constraints Matrix */}
            <div style={{ marginTop: '28px' }}>
              <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginBottom: '14px', display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Smartphone size={18} style={{ color: 'var(--brand-purple)' }} />
                Platform-Specific OS Constraints & Implementation Strategy
              </h3>

              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))', gap: '16px' }}>
                
                {/* iOS Strategy */}
                <div style={{ background: 'rgba(255, 255, 255, 0.02)', border: '1px solid rgba(255, 255, 255, 0.08)', borderRadius: 'var(--radius-md)', padding: '20px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                    <span className="badge badge-purple">Apple iOS CoreBluetooth</span>
                  </div>
                  <ul style={{ display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.82rem', color: 'var(--text-muted)', listStyle: 'none' }}>
                    <li>
                      <strong style={{ color: '#fff' }}>Background Peripheral Sleep:</strong> When iOS apps enter background, local names in advertising packets are moved to an internal overflow area. <em>Solved by waking the app via CoreLocation geofence boundary prior to table seating.</em>
                    </li>
                    <li>
                      <strong style={{ color: '#fff' }}>State Preservation & Restoration:</strong> Coople initializes <code>CBCentralManager</code> with <code>CBCentralManagerOptionRestoreIdentifierKey</code> to resume scanning if the OS suspends memory.
                    </li>
                    <li>
                      <strong style={{ color: '#fff' }}>Explicit Service UUID Filtering:</strong> iOS scanning must specify the exact 128-bit service UUID (<code>0000C001-0000-1000-8000-00805F9B34FB</code>) to scan with screen locked.
                    </li>
                  </ul>
                </div>

                {/* Android Strategy */}
                <div style={{ background: 'rgba(255, 255, 255, 0.02)', border: '1px solid rgba(255, 255, 255, 0.08)', borderRadius: 'var(--radius-md)', padding: '20px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                    <span className="badge badge-cyan">Google Android BLE</span>
                  </div>
                  <ul style={{ display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.82rem', color: 'var(--text-muted)', listStyle: 'none' }}>
                    <li>
                      <strong style={{ color: '#fff' }}>Android 14+ Foreground Service:</strong> Scans during the 3-minute burst use a Foreground Service with <code>foregroundServiceType="connectedDevice"</code> to prevent Doze mode throttling.
                    </li>
                    <li>
                      <strong style={{ color: '#fff' }}>Low Latency Scan Burst:</strong> While within the 3-minute table discovery window, scanner operates under <code>SCAN_MODE_LOW_LATENCY</code> for sub-second packet detection.
                    </li>
                    <li>
                      <strong style={{ color: '#fff' }}>Hardware Accelerated Advertising:</strong> Uses <code>BluetoothLeAdvertiser</code> with multi-advertisement support for instant token rotation.
                    </li>
                  </ul>
                </div>

              </div>
            </div>

          </div>
        </div>
      )}

      {/* TAB 4: COMPARISON MATRIX */}
      {activeTab === 'comparison' && (
        <div className="glass-panel" style={{ padding: '24px' }}>
          <h2 style={{ fontSize: '1.2rem', fontWeight: 700, marginBottom: '16px' }}>
            Architectural Trade-off Analysis: Fixed vs P2P vs Coople Hybrid
          </h2>
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
              <thead>
                <tr style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.12)', textAlign: 'left', color: 'var(--text-muted)' }}>
                  <th style={{ padding: '12px' }}>Vector</th>
                  <th style={{ padding: '12px', color: '#94A3B8' }}>Model A: Fixed Hardware Beacons</th>
                  <th style={{ padding: '12px', color: '#A78BFA' }}>Model B: Pure P2P Continuous</th>
                  <th style={{ padding: '12px', color: '#FF5A79' }}>Coople Hybrid Architecture</th>
                </tr>
              </thead>
              <tbody>
                {[
                  {
                    vector: 'Physical Hardware',
                    modelA: '1–3 physical beacons per venue ($80–$250 each)',
                    modelB: 'Zero dedicated hardware (user phones only)',
                    hybrid: 'Zero dedicated hardware (instant onboarding)'
                  },
                  {
                    vector: 'Micro-Proximity Precision',
                    modelA: 'Indirect (Room-level: 5–10m). Subject to "Opposite Corner" problem.',
                    modelB: 'Direct path attenuation between users (≤ 3m)',
                    hybrid: 'Direct path attenuation (≤ 3m verified table-side)'
                  },
                  {
                    vector: 'Group Meets (2M+2F & Groups)',
                    modelA: 'Cannot distinguish whether group is seated together',
                    modelB: 'High collision risk during multi-device broadcast',
                    hybrid: 'Coordinated Star-Mesh quorum with session seed'
                  },
                  {
                    vector: 'Operational Overhead',
                    modelA: 'High (shipping, battery replacement, audits)',
                    modelB: 'Zero merchant maintenance',
                    hybrid: 'Zero merchant maintenance'
                  },
                  {
                    vector: 'iOS Background Advertising',
                    modelA: 'Permissive (CoreLocation iBeacon)',
                    modelB: 'Restricted without foreground activation',
                    hybrid: 'Solved via Macro Geofence entry notification'
                  },
                  {
                    vector: 'Battery Efficiency',
                    modelA: 'Low phone drain (passive scan)',
                    modelB: 'High drain if scanned continuously in public',
                    hybrid: 'Optimal (BLE remains dormant until geofence entry)'
                  },
                  {
                    vector: 'Hardware Failure Fallback',
                    modelA: 'Total failure if beacon battery dies',
                    modelB: 'Vulnerable to OS permissions',
                    hybrid: 'Seamless 30s Optical QR & PIN table fallback'
                  }
                ].map((row, i) => (
                  <tr key={i} style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.05)' }}>
                    <td style={{ padding: '12px', fontWeight: 700, color: 'var(--text-primary)' }}>{row.vector}</td>
                    <td style={{ padding: '12px', color: 'var(--text-muted)' }}>{row.modelA}</td>
                    <td style={{ padding: '12px', color: '#CBD5E1' }}>{row.modelB}</td>
                    <td style={{ padding: '12px', color: '#FFB38A', fontWeight: 600 }}>{row.hybrid}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* TAB 5: CRYPTOGRAPHIC EPT SIMULATOR & PACKET BREAKDOWN */}
      {activeTab === 'crypto' && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
          
          <div style={{ display: 'grid', gridTemplateColumns: 'minmax(380px, 1.2fr) minmax(320px, 1fr)', gap: '24px' }}>
            <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
              <h2 style={{ fontSize: '1.2rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
                <Key size={20} style={{ color: 'var(--brand-pink)' }} />
                Ephemeral Proximity Token (EPT) Playground
              </h2>
              <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
                To prevent device MAC tracking and spoofing in public cafes, tokens rotate every 90 seconds using HMAC-SHA256 seeded by server-synchronized session keys.
              </p>

              <div>
                <label style={{ display: 'block', fontSize: '0.8rem', color: 'var(--text-muted)', marginBottom: '6px' }}>
                  Server Synchronized Session Key ($K_{session}$)
                </label>
                <input
                  type="text"
                  value={sessionKey}
                  onChange={(e) => setSessionKey(e.target.value)}
                  style={{
                    width: '100%',
                    background: 'rgba(255, 255, 255, 0.05)',
                    border: '1px solid rgba(255, 255, 255, 0.15)',
                    borderRadius: 'var(--radius-sm)',
                    padding: '10px 14px',
                    color: '#fff',
                    fontFamily: 'var(--font-mono)',
                    fontSize: '0.85rem'
                  }}
                />
              </div>

              <div style={{
                background: '#07030c',
                border: '1px solid rgba(255, 255, 255, 0.1)',
                borderRadius: 'var(--radius-md)',
                padding: '16px',
                display: 'flex',
                flexDirection: 'column',
                gap: '12px'
              }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Current 90s Epoch Timer:</span>
                  <span style={{ fontFamily: 'var(--font-mono)', fontWeight: 700, color: 'var(--brand-pink)' }}>
                    {epochCountdown}s left
                  </span>
                </div>

                <div style={{ width: '100%', height: '4px', background: 'rgba(255, 255, 255, 0.1)', borderRadius: '2px', overflow: 'hidden' }}>
                  <div style={{ width: `${(epochCountdown / 90) * 100}%`, height: '100%', background: 'var(--brand-gradient)', transition: 'width 1s linear' }} />
                </div>

                <div>
                  <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '4px' }}>
                    Advertised 16-Byte BLE Payload:
                  </div>
                  <div style={{ fontFamily: 'var(--font-mono)', fontSize: '0.95rem', color: '#A7F3D0', wordBreak: 'break-all' }}>
                    0x{generatedEpt}
                  </div>
                </div>
              </div>

              <button onClick={generateNewEpt} className="btn-secondary" style={{ fontSize: '0.85rem' }}>
                <RefreshCw size={14} />
                Force Token Epoch Rotation
              </button>
            </div>

            <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
              <h3 style={{ fontSize: '1rem', fontWeight: 700 }}>Security Guarantees</h3>
              <ul style={{ display: 'flex', flexDirection: 'column', gap: '12px', fontSize: '0.85rem', color: 'var(--text-secondary)', listStyle: 'none' }}>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <ShieldCheck size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>Anti-Sniffing:</strong> 90s token rotation stops malicious scanners from fingerprinting device presence across cafes.</span>
                </li>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <ShieldCheck size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>No Replay Attacks:</strong> Stale tokens older than 90s are immediately rejected by central validation backend.</span>
                </li>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <ShieldCheck size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>Zero Disk GPS:</strong> Physical GPS coordinates used for geofencing are evaluated in volatile RAM and immediately wiped.</span>
                </li>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <ShieldCheck size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>Double-Blind Graceful Rejection:</strong> If mutual chemistry isn't shared after the 15-min lockout, no chat unlocks and no awkward rejection is displayed.</span>
                </li>
              </ul>
            </div>
          </div>

          {/* 16-Byte BLE Advertisement Packet Breakdown */}
          <div className="glass-panel" style={{ padding: '24px' }}>
            <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginBottom: '8px', display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Terminal size={18} style={{ color: 'var(--brand-pink)' }} />
              GATT Advertisement Service Data: 16-Byte Payload Anatomy
            </h3>
            <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginBottom: '16px' }}>
              The rotating BLE packet fits within standard 31-byte legacy Bluetooth advertising limits without requiring secondary scan responses:
            </p>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))', gap: '14px' }}>
              {packetChunks.map((chunk, idx) => (
                <div key={idx} style={{ background: '#07030c', border: '1px solid rgba(255, 255, 255, 0.08)', borderRadius: 'var(--radius-md)', padding: '16px' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <span className="badge badge-purple" style={{ fontSize: '0.7rem' }}>{chunk.label}</span>
                    <span style={{ fontSize: '0.75rem', fontFamily: 'var(--font-mono)', color: 'var(--text-dim)' }}>{chunk.bytes}</span>
                  </div>
                  <div style={{ fontFamily: 'var(--font-mono)', fontSize: '0.9rem', color: '#A7F3D0', marginTop: '10px', wordBreak: 'break-all' }}>
                    {chunk.hex}
                  </div>
                  <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '6px', lineHeight: '1.4' }}>
                    {chunk.desc}
                  </p>
                </div>
              ))}
            </div>
          </div>

        </div>
      )}

      {/* TAB 6: DATABASE SCHEMAS */}
      {activeTab === 'schemas' && (
        <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
            <div>
              <h2 style={{ fontSize: '1.2rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Database size={20} style={{ color: 'var(--brand-purple)' }} />
                PostgreSQL & PostGIS Meets & BLE DDL Schema
              </h2>
              <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>
                Production schemas supporting geofence boundaries, 1 on 1 meets, 2M+2F quads, equal M/F groups, slot triggers, and cluster handshakes.
              </p>
            </div>
            <button
              onClick={() => copyToClipboard(postgresSchema, 'ddl')}
              className="btn-secondary"
              style={{ fontSize: '0.8rem', padding: '6px 12px' }}
            >
              {copiedCode === 'ddl' ? <Check size={14} style={{ color: 'var(--status-emerald)' }} /> : <Copy size={14} />}
              {copiedCode === 'ddl' ? "Copied SQL" : "Copy SQL"}
            </button>
          </div>

          <pre style={{
            background: '#07030c',
            border: '1px solid rgba(255, 255, 255, 0.08)',
            borderRadius: 'var(--radius-md)',
            padding: '16px',
            fontSize: '0.8rem',
            color: '#E2E8F0',
            fontFamily: 'var(--font-mono)',
            overflowX: 'auto',
            lineHeight: '1.5'
          }}>
            {postgresSchema}
          </pre>
        </div>
      )}

      {/* TAB 7: REST & WEBSOCKET PROTOCOLS */}
      {activeTab === 'api' && (
        <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
          <div>
            <h2 style={{ fontSize: '1.2rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Globe size={20} style={{ color: '#06B6D4' }} />
              REST & Real-Time WebSocket Proximity Protocol Specs
            </h2>
            <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem', marginTop: '4px' }}>
              Production specifications for Macro Geofence arrival, Sub-3m Attestation, Optical Fallback, and WebSocket Cluster state streaming.
            </p>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(340px, 1fr))', gap: '16px' }}>
            
            {/* Endpoint 1 */}
            <div style={{ background: '#07030c', border: '1px solid rgba(255, 255, 255, 0.08)', borderRadius: 'var(--radius-md)', padding: '16px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <span style={{ fontSize: '0.75rem', fontWeight: 800, color: 'var(--status-emerald)', background: 'rgba(16, 185, 129, 0.2)', padding: '2px 8px', borderRadius: '4px' }}>POST</span>
                <span style={{ fontFamily: 'var(--font-mono)', fontSize: '0.85rem' }}>/api/v1/venues/&#123;id&#125;/geofence-enter</span>
              </div>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '10px' }}>
                Tier 1 Macro Wake: Triggered when phone crosses the 30m-70m boundary polygon. Wakes app and seeds session keys.
              </p>
              <pre style={{ fontSize: '0.7rem', color: '#A7F3D0', fontFamily: 'var(--font-mono)', overflowX: 'auto' }}>
{`// Request Payload
{
  "user_id": "usr_maya_8192",
  "venue_id": "ven_hugamug_calicut",
  "location": { "lat": 11.2588, "lng": 75.7804 },
  "accuracy_meters": 8.4
}

// 200 OK Response
{
  "status": "VENUE_CHECKED_IN",
  "venue_name": "HugaMug Specialty Coffee",
  "session_key": "k_sess_89f2a0b14c9d7e5f",
  "active_meet": {
    "meet_id": "meet_hugamug_001",
    "format": "twoMaleTwoFemale",
    "peers_expected": 3
  }
}`}
              </pre>
            </div>

            {/* Endpoint 2 */}
            <div style={{ background: '#07030c', border: '1px solid rgba(255, 90, 121, 0.3)', borderRadius: 'var(--radius-md)', padding: '16px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <span style={{ fontSize: '0.75rem', fontWeight: 800, color: '#FF5A79', background: 'rgba(255, 90, 121, 0.2)', padding: '2px 8px', borderRadius: '4px' }}>POST</span>
                <span style={{ fontFamily: 'var(--font-mono)', fontSize: '0.85rem' }}>/api/v1/meets/&#123;id&#125;/ble-quorum</span>
              </div>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '10px' }}>
                Tier 2 Sub-3m Attestation: Submits multi-peer mutual RSSI readings to initiate the 15-minute phone-down buffer.
              </p>
              <pre style={{ fontSize: '0.7rem', color: '#A7F3D0', fontFamily: 'var(--font-mono)', overflowX: 'auto' }}>
{`// Request Payload
{
  "meet_id": "meet_hugamug_001",
  "format": "twoMaleTwoFemale",
  "peer_tokens": ["0x9f2a0b14...", "0x89c001f9..."],
  "sustained_rssi_dbm": -64,
  "handshake_timestamp": "2026-09-04T18:00:15Z"
}

// 200 OK Response -> Starts Lockout Buffer
{
  "status": "QUORUM_VERIFIED",
  "lockout_duration_seconds": 900,
  "icebreaker_card": "What is the most memorable travel spot you've visited?",
  "venue_perk": "15% off table bill"
}`}
              </pre>
            </div>

            {/* Endpoint 3 */}
            <div style={{ background: '#07030c', border: '1px solid rgba(245, 158, 11, 0.3)', borderRadius: 'var(--radius-md)', padding: '16px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <span style={{ fontSize: '0.75rem', fontWeight: 800, color: '#F59E0B', background: 'rgba(245, 158, 11, 0.2)', padding: '2px 8px', borderRadius: '4px' }}>POST</span>
                <span style={{ fontFamily: 'var(--font-mono)', fontSize: '0.85rem' }}>/api/v1/meets/&#123;id&#125;/optical-fallback</span>
              </div>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '10px' }}>
                Optical Failsafe: Invoked when RF interference or device Bluetooth restrictions prevent radio quorum within 180s.
              </p>
              <pre style={{ fontSize: '0.7rem', color: '#A7F3D0', fontFamily: 'var(--font-mono)', overflowX: 'auto' }}>
{`// Request Payload
{
  "meet_id": "meet_hugamug_001",
  "scanned_user_id": "usr_leo_3049",
  "cross_pin": "4819",
  "verification_mode": "OPTICAL_QR"
}

// 200 OK Response
{
  "status": "OPTICAL_CONFIRMED",
  "lockout_duration_seconds": 900,
  "venue_perk": "15% off table bill"
}`}
              </pre>
            </div>

            {/* Endpoint 4 */}
            <div style={{ background: '#07030c', border: '1px solid rgba(168, 85, 247, 0.3)', borderRadius: 'var(--radius-md)', padding: '16px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <span style={{ fontSize: '0.75rem', fontWeight: 800, color: '#A855F7', background: 'rgba(168, 85, 247, 0.2)', padding: '2px 8px', borderRadius: '4px' }}>WSS</span>
                <span style={{ fontFamily: 'var(--font-mono)', fontSize: '0.85rem' }}>/ws/v1/proximity/cluster</span>
              </div>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '10px' }}>
                Bi-directional WebSocket streaming live rotating tokens and real-time mutual node discovery.
              </p>
              <pre style={{ fontSize: '0.7rem', color: '#A7F3D0', fontFamily: 'var(--font-mono)', overflowX: 'auto' }}>
{`// Stream Message Event
{
  "event": "NODE_IN_RANGE",
  "peer_name": "Leo Varma",
  "peer_gender": "male",
  "measured_distance_meters": 1.8,
  "signal_rssi": -58,
  "cluster_readiness": "3_OF_4_CONFIRMED"
}`}
              </pre>
            </div>

          </div>
        </div>
      )}

    </div>
  );
}
