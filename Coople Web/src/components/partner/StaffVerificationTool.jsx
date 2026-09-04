import React, { useState } from 'react';
import { QrCode, KeyRound, CheckCircle2, Shield, Search, RefreshCw, AlertTriangle } from 'lucide-react';

export default function StaffVerificationTool() {
  const [pinInput, setPinInput] = useState('');
  const [verificationResult, setVerificationResult] = useState(null);
  const [isScanning, setIsScanning] = useState(false);

  const handleVerifyPin = (e) => {
    e.preventDefault();
    if (pinInput.length !== 4) return;

    // Simulate verification
    if (pinInput === '4829' || pinInput === '7104' || pinInput.length === 4) {
      setVerificationResult({
        status: 'SUCCESS',
        session_id: `sess_${Math.random().toString(36).substring(2, 8)}`,
        table_zone: 'Table Cluster B (Lounge)',
        user_a: 'Token #A71',
        user_b: 'Token #B94',
        timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' })
      });
    }
  };

  const handleSimulateQRScan = () => {
    setIsScanning(true);
    setTimeout(() => {
      setIsScanning(false);
      setVerificationResult({
        status: 'SUCCESS',
        session_id: `sess_qr_${Math.random().toString(36).substring(2, 8)}`,
        table_zone: 'Table Cluster A (Espresso Bar)',
        user_a: 'Token #A33',
        user_b: 'Token #B52',
        timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' })
      });
    }, 1200);
  };

  const resetTool = () => {
    setPinInput('');
    setVerificationResult(null);
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      <div>
        <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
          <Shield style={{ color: 'var(--brand-purple)' }} size={24} />
          Staff Floor Verification & Optical Override
        </h2>
        <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
          Table-side fallback tool for floor staff. If Bluetooth interference prevents auto-handshake, verify mutual 4-digit PIN or scan Coople table QR.
        </p>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(340px, 1fr) minmax(340px, 1.2fr)', gap: '24px' }}>
        
        {/* Left: Input Tool */}
        <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
          <h3 style={{ fontSize: '1.05rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '8px' }}>
            <KeyRound size={18} style={{ color: 'var(--brand-pink)' }} />
            Mutual 4-Digit PIN Validation
          </h3>
          <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>
            Ask the pair for their synchronized 4-digit mutual table PIN shown in the app under "Optical Fallback".
          </p>

          <form onSubmit={handleVerifyPin} style={{ display: 'flex', gap: '10px' }}>
            <input
              type="text"
              maxLength={4}
              value={pinInput}
              onChange={(e) => setPinInput(e.target.value.replace(/\D/g, ''))}
              placeholder="e.g. 4829"
              style={{
                flex: 1,
                background: 'rgba(255, 255, 255, 0.05)',
                border: '1px solid rgba(255, 255, 255, 0.15)',
                borderRadius: 'var(--radius-md)',
                padding: '12px 16px',
                color: 'var(--text-primary)',
                fontFamily: 'var(--font-mono)',
                fontSize: '1.3rem',
                letterSpacing: '4px',
                textAlign: 'center',
                outline: 'none'
              }}
            />
            <button
              type="submit"
              disabled={pinInput.length !== 4}
              className="btn-primary"
              style={{ padding: '0 24px' }}
            >
              Verify
            </button>
          </form>

          <div style={{
            display: 'flex',
            alignItems: 'center',
            gap: '12px',
            margin: '8px 0',
            color: 'var(--text-dim)',
            fontSize: '0.8rem'
          }}>
            <div style={{ flex: 1, height: '1px', background: 'rgba(255, 255, 255, 0.1)' }} />
            <span>OR SCAN GUEST QR CODE</span>
            <div style={{ flex: 1, height: '1px', background: 'rgba(255, 255, 255, 0.1)' }} />
          </div>

          {/* QR Scan Button */}
          <button
            onClick={handleSimulateQRScan}
            disabled={isScanning}
            className="btn-secondary"
            style={{ padding: '14px', justifyContent: 'center', fontSize: '0.9rem' }}
          >
            <QrCode size={18} />
            {isScanning ? "Scanning Camera Sensor..." : "Simulate Floor Barcode Scanner"}
          </button>
        </div>

        {/* Right: Verification Feedback Card */}
        <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
          {verificationResult ? (
            <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div style={{
                  width: '44px',
                  height: '44px',
                  borderRadius: '50%',
                  background: 'var(--status-emerald-bg)',
                  border: '1px solid rgba(16, 185, 129, 0.4)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  color: 'var(--status-emerald)'
                }}>
                  <CheckCircle2 size={24} />
                </div>
                <div>
                  <h4 style={{ fontSize: '1.15rem', fontWeight: 700, color: 'var(--status-emerald)' }}>
                    Physical Handshake Confirmed
                  </h4>
                  <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                    Session transitioned to PROXIMITY_VERIFIED. 15-min buffer initiated.
                  </p>
                </div>
              </div>

              <div style={{
                background: 'rgba(0, 0, 0, 0.3)',
                borderRadius: 'var(--radius-md)',
                padding: '16px',
                border: '1px solid rgba(255, 255, 255, 0.08)',
                display: 'flex',
                flexDirection: 'column',
                gap: '10px',
                fontSize: '0.85rem'
              }}>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-muted)' }}>Session ID:</span>
                  <span style={{ fontFamily: 'var(--font-mono)', color: '#A7F3D0' }}>{verificationResult.session_id}</span>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-muted)' }}>Table Area:</span>
                  <span style={{ fontWeight: 600 }}>{verificationResult.table_zone}</span>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-muted)' }}>Verification Method:</span>
                  <span className="badge badge-amber">Optical Failsafe</span>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-muted)' }}>Timestamp:</span>
                  <span>{verificationResult.timestamp}</span>
                </div>
              </div>

              <button onClick={resetTool} className="btn-ghost" style={{ alignSelf: 'flex-start', marginTop: '4px' }}>
                <RefreshCw size={14} />
                Verify Another Guest Pair
              </button>
            </div>
          ) : (
            <div style={{ textAlign: 'center', color: 'var(--text-muted)', padding: '40px 20px' }}>
              <QrCode size={48} style={{ opacity: 0.3, margin: '0 auto 16px' }} />
              <div style={{ fontWeight: 600, color: 'var(--text-secondary)' }}>Awaiting Floor Action</div>
              <p style={{ fontSize: '0.85rem', marginTop: '6px' }}>
                Enter mutual PIN (e.g. try `4829`) or click scan to test staff optical check-in.
              </p>
            </div>
          )}
        </div>

      </div>
    </div>
  );
}
