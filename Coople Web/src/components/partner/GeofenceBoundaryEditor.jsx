import React, { useState, useRef } from 'react';
import { MapPin, ShieldAlert, Check, Copy, RefreshCw, Layers, Crosshair, HelpCircle } from 'lucide-react';

export default function GeofenceBoundaryEditor({ venue, onUpdateBoundary }) {
  // Default polygon coordinates (normalized 0-100% on the map canvas)
  const [points, setPoints] = useState([
    { x: 30, y: 30 },
    { x: 70, y: 25 },
    { x: 75, y: 75 },
    { x: 35, y: 80 }
  ]);
  const [activePointIndex, setActivePointIndex] = useState(null);
  const [bufferRadius, setBufferRadius] = useState(50); // meters
  const [copied, setCopied] = useState(false);
  const [saveSuccess, setSaveSuccess] = useState(false);
  const canvasRef = useRef(null);

  // Compute approximate polygon area using Shoelace formula
  // Assume canvas 500x350 corresponds to 60m x 42m physical space -> 1% = 0.6m x 0.42m
  const calculateArea = () => {
    let area = 0;
    const n = points.length;
    for (let i = 0; i < n; i++) {
      const j = (i + 1) % n;
      const x1 = points[i].x * 0.6;
      const y1 = points[i].y * 0.42;
      const x2 = points[j].x * 0.6;
      const y2 = points[j].y * 0.42;
      area += x1 * y2 - x2 * y1;
    }
    return Math.abs(area / 2).toFixed(1);
  };

  const areaSqMeters = calculateArea();
  const isValidSize = areaSqMeters > 80 && areaSqMeters < 1200;

  // Convert SVG canvas coordinates to GeoJSON lon/lat centered around venue base
  const baseLat = 11.2588;
  const baseLng = 75.7805;
  const toGeoJson = () => {
    const coords = points.map(p => {
      const lng = (baseLng + (p.x - 50) * 0.00008).toFixed(6);
      const lat = (baseLat - (p.y - 50) * 0.00007).toFixed(6);
      return [parseFloat(lng), parseFloat(lat)];
    });
    // Close the polygon
    coords.push(coords[0]);
    return {
      type: "Polygon",
      coordinates: [coords]
    };
  };

  const geoJsonPayload = {
    venue_id: venue?.id || "ven_cafe_koz_014",
    boundary: toGeoJson(),
    macro_buffer_threshold_meters: bufferRadius,
    metadata: {
      venue_name: venue?.name || "The Roastery & Artisan Lab",
      calculated_area_sq_meters: parseFloat(areaSqMeters),
      verification_status: isValidSize ? "COMPLIANT_COMMERCIAL" : "OUT_OF_BOUNDS"
    }
  };

  const handlePointerDown = (index) => {
    setActivePointIndex(index);
  };

  const handlePointerMove = (e) => {
    if (activePointIndex === null || !canvasRef.current) return;
    const rect = canvasRef.current.getBoundingClientRect();
    const x = Math.max(5, Math.min(95, ((e.clientX - rect.left) / rect.width) * 100));
    const y = Math.max(5, Math.min(95, ((e.clientY - rect.top) / rect.height) * 100));

    const updated = [...points];
    updated[activePointIndex] = { x: Math.round(x * 10) / 10, y: Math.round(y * 10) / 10 };
    setPoints(updated);
  };

  const handlePointerUp = () => {
    setActivePointIndex(null);
  };

  const copyPayload = () => {
    navigator.clipboard.writeText(JSON.stringify(geoJsonPayload, null, 2));
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const handleSave = () => {
    setSaveSuccess(true);
    if (onUpdateBoundary) onUpdateBoundary(geoJsonPayload);
    setTimeout(() => setSaveSuccess(false), 2500);
  };

  const resetBoundary = () => {
    setPoints([
      { x: 30, y: 30 },
      { x: 70, y: 25 },
      { x: 75, y: 75 },
      { x: 35, y: 80 }
    ]);
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Header Info */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
            <Layers style={{ color: 'var(--brand-pink)' }} size={24} />
            Interactive Geofence & Boundary Management
          </h2>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
            Configure Tier 1 Macro Check-In polygon and calibrate the 30m–70m presence buffer.
          </p>
        </div>

        <div style={{ display: 'flex', gap: '10px' }}>
          <button onClick={resetBoundary} className="btn-secondary" style={{ fontSize: '0.85rem' }}>
            <RefreshCw size={15} />
            Reset Perimeter
          </button>
          <button onClick={handleSave} className="btn-primary" style={{ fontSize: '0.85rem' }}>
            {saveSuccess ? <Check size={16} /> : <MapPin size={16} />}
            {saveSuccess ? "Boundary Saved!" : "Save & Publish Boundary"}
          </button>
        </div>
      </div>

      {/* Main Workspace: 2-Column Grid */}
      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(400px, 1.4fr) minmax(320px, 1fr)', gap: '24px' }}>
        
        {/* Left: Interactive Canvas Map */}
        <div className="glass-panel" style={{ padding: '20px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Crosshair size={18} style={{ color: 'var(--brand-purple)' }} />
              <span style={{ fontWeight: 600, fontSize: '0.95rem' }}>Venue Ground Floor & Perimeter Canvas</span>
            </div>
            <span className={`badge ${isValidSize ? 'badge-emerald' : 'badge-amber'}`}>
              {isValidSize ? `Valid Footprint: ${areaSqMeters} m²` : `Warning: Check Dimensions (${areaSqMeters} m²)`}
            </span>
          </div>

          <div
            ref={canvasRef}
            onPointerMove={handlePointerMove}
            onPointerUp={handlePointerUp}
            style={{
              position: 'relative',
              width: '100%',
              height: '380px',
              background: 'radial-gradient(circle at center, #1b0e30 0%, #0d0617 100%)',
              borderRadius: 'var(--radius-md)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              overflow: 'hidden',
              userSelect: 'none',
              cursor: activePointIndex !== null ? 'grabbing' : 'default'
            }}
          >
            {/* Dark Map Grid & Cafe Floor Details */}
            <svg style={{ position: 'absolute', inset: 0, width: '100%', height: '100%' }}>
              <defs>
                <pattern id="grid" width="30" height="30" patternUnits="userSpaceOnUse">
                  <path d="M 30 0 L 0 0 0 30" fill="none" stroke="rgba(255, 255, 255, 0.04)" strokeWidth="1" />
                </pattern>
                <linearGradient id="polyGrad" x1="0%" y1="0%" x2="100%" y2="100%">
                  <stop offset="0%" stopColor="rgba(255, 90, 121, 0.35)" />
                  <stop offset="100%" stopColor="rgba(168, 85, 247, 0.2)" />
                </linearGradient>
              </defs>
              <rect width="100%" height="100%" fill="url(#grid)" />

              {/* Cafe Structural Blueprint Elements */}
              <rect x="25%" y="22%" width="52%" height="60%" rx="8" fill="rgba(255, 255, 255, 0.02)" stroke="rgba(255, 255, 255, 0.08)" strokeDasharray="4 4" />
              <text x="27%" y="27%" fill="rgba(255, 255, 255, 0.3)" fontSize="11" fontFamily="var(--font-sans)">☕ ESPRESSO BAR / COUNTER</text>
              <circle cx="45%" cy="50%" r="14" fill="rgba(168, 85, 247, 0.12)" stroke="rgba(168, 85, 247, 0.3)" />
              <text x="45%" y="52%" fill="rgba(255, 255, 255, 0.4)" fontSize="9" textAnchor="middle" fontFamily="var(--font-sans)">Table A</text>
              <circle cx="62%" cy="50%" r="14" fill="rgba(168, 85, 247, 0.12)" stroke="rgba(168, 85, 247, 0.3)" />
              <text x="62%" y="52%" fill="rgba(255, 255, 255, 0.4)" fontSize="9" textAnchor="middle" fontFamily="var(--font-sans)">Table B</text>

              {/* Macro Geofence Buffer Ring (Outer threshold circle) */}
              <circle
                cx="50%"
                cy="50%"
                r={`${(bufferRadius / 100) * 45}%`}
                fill="none"
                stroke="rgba(6, 182, 212, 0.4)"
                strokeWidth="1.5"
                strokeDasharray="6 6"
              />
              <text x="50%" y={`${50 - (bufferRadius / 100) * 45 + 5}%`} fill="#06B6D4" fontSize="10" textAnchor="middle" fontFamily="var(--font-mono)">
                Macro Buffer: {bufferRadius}m Radius (VENUE_ARRIVED Zone)
              </text>

              {/* Polygon Shape */}
              <polygon
                points={points.map(p => `${p.x}%,${p.y}%`).join(' ')}
                fill="url(#polyGrad)"
                stroke="var(--brand-pink)"
                strokeWidth="2.5"
              />
            </svg>

            {/* Draggable Vertex Handles */}
            {points.map((p, idx) => (
              <div
                key={idx}
                onPointerDown={(e) => {
                  e.stopPropagation();
                  handlePointerDown(idx);
                }}
                style={{
                  position: 'absolute',
                  left: `${p.x}%`,
                  top: `${p.y}%`,
                  transform: 'translate(-50%, -50%)',
                  width: '18px',
                  height: '18px',
                  borderRadius: '50%',
                  background: activePointIndex === idx ? '#FFFFFF' : 'var(--brand-pink)',
                  border: '2px solid #000000',
                  boxShadow: '0 0 10px rgba(255, 90, 121, 0.8)',
                  cursor: 'grab',
                  zIndex: 10,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center'
                }}
                title={`Vertex #${idx + 1}: Drag to adjust`}
              >
                <span style={{ fontSize: '9px', fontWeight: 800, color: '#000' }}>{idx + 1}</span>
              </div>
            ))}

            {/* Overlay Instructions */}
            <div style={{
              position: 'absolute',
              bottom: '12px',
              left: '12px',
              background: 'rgba(12, 6, 23, 0.85)',
              backdropFilter: 'blur(10px)',
              padding: '6px 12px',
              borderRadius: 'var(--radius-sm)',
              fontSize: '0.75rem',
              color: 'var(--text-muted)',
              border: '1px solid rgba(255, 255, 255, 0.08)'
            }}>
              💡 Drag numbered vertex points to fit cafe boundary.
            </div>
          </div>

          {/* Buffer Radius Controls */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', marginTop: '6px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.85rem' }}>
              <span style={{ color: 'var(--text-secondary)' }}>Macro Geofence Buffer Threshold:</span>
              <span style={{ fontWeight: 700, color: '#06B6D4' }}>{bufferRadius} meters (Standard: 30–70m)</span>
            </div>
            <input
              type="range"
              min="30"
              max="70"
              value={bufferRadius}
              onChange={(e) => setBufferRadius(parseInt(e.target.value))}
            />
          </div>
        </div>

        {/* Right: API Contract & Validation Details */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          
          {/* Status & Validation Card */}
          <div className="glass-panel" style={{ padding: '18px' }}>
            <h3 style={{ fontSize: '1rem', fontWeight: 600, marginBottom: '12px', display: 'flex', alignItems: 'center', gap: '8px' }}>
              <ShieldAlert size={18} style={{ color: isValidSize ? 'var(--status-emerald)' : 'var(--status-amber)' }} />
              Boundary Validation Telemetry
            </h3>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.85rem' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', paddingBottom: '6px', borderBottom: '1px solid rgba(255, 255, 255, 0.06)' }}>
                <span style={{ color: 'var(--text-muted)' }}>Enclosed Area:</span>
                <span style={{ fontWeight: 700, color: 'var(--text-primary)' }}>{areaSqMeters} m²</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', paddingBottom: '6px', borderBottom: '1px solid rgba(255, 255, 255, 0.06)' }}>
                <span style={{ color: 'var(--text-muted)' }}>Commercial Max Threshold:</span>
                <span>1,200 m²</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', paddingBottom: '6px', borderBottom: '1px solid rgba(255, 255, 255, 0.06)' }}>
                <span style={{ color: 'var(--text-muted)' }}>Overlap Check:</span>
                <span style={{ color: 'var(--status-emerald)' }}>✓ 0 Overlapping Venues</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                <span style={{ color: 'var(--text-muted)' }}>Signal Noise Risk:</span>
                <span style={{ color: 'var(--status-emerald)' }}>Low (Clear BLE LoS)</span>
              </div>
            </div>
          </div>

          {/* GeoJSON REST Payload Preview */}
          <div className="glass-panel" style={{ padding: '18px', flex: 1, display: 'flex', flexDirection: 'column' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <span style={{ fontSize: '0.75rem', fontWeight: 700, color: '#A855F7', background: 'rgba(168, 85, 247, 0.15)', padding: '2px 8px', borderRadius: '4px' }}>
                  PUT /api/v1/partner/venues/{venue?.id || 'ven_cafe_koz_014'}/boundary
                </span>
              </div>
              <button onClick={copyPayload} className="btn-ghost" style={{ fontSize: '0.75rem', padding: '4px 8px' }}>
                {copied ? <Check size={14} style={{ color: 'var(--status-emerald)' }} /> : <Copy size={14} />}
                {copied ? "Copied" : "Copy"}
              </button>
            </div>

            <pre style={{
              flex: 1,
              background: '#07030c',
              border: '1px solid rgba(255, 255, 255, 0.08)',
              borderRadius: 'var(--radius-sm)',
              padding: '12px',
              fontSize: '0.75rem',
              color: '#A7F3D0',
              fontFamily: 'var(--font-mono)',
              overflowY: 'auto',
              maxHeight: '230px'
            }}>
              {JSON.stringify(geoJsonPayload, null, 2)}
            </pre>
          </div>

        </div>

      </div>
    </div>
  );
}
