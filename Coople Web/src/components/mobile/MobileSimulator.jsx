import React, { useState, useEffect } from 'react';
import { 
  Smartphone, MapPin, Radio, Lock, Clock, Heart, X, Check, 
  MessageSquare, Sparkles, Send, ShieldCheck, QrCode, KeyRound, 
  FastForward, RotateCcw, Coffee, Palette, Compass, BookOpen, AlertCircle
} from 'lucide-react';
import confetti from 'canvas-confetti';

export default function MobileSimulator() {
  // Simulator View Mode: 'dual' (both phones side-by-side) or 'single' (focused on one)
  const [viewMode, setViewMode] = useState('dual');
  const [focusedUser, setFocusedUser] = useState('maya'); // 'maya' or 'leo'

  // Global Lifecycle Stage:
  // 1: 'intent' (Setting availability & vibe)
  // 2: 'arrived' (Tier 1 Macro geofence triggered)
  // 3: 'proximity' (Tier 2 Sub-3m BLE RSSI handshake & optical fallback)
  // 4: 'lockout' (10-15 min mandatory in-person buffer)
  // 5: 'rating' (Double-blind mutual decision prompt)
  // 6: 'resolved' (Match confirmed OR Silent expire)
  const [stage, setStage] = useState('intent');

  // User A (Maya) state
  const [userA, setUserA] = useState({
    name: 'Maya Sen',
    age: 26,
    role: 'Lead UX Designer',
    vibe: 'Espresso & Work',
    timeSlot: '5:30 PM – 7:00 PM',
    venue: 'The Roastery & Artisan Lab',
    ratingDecision: null, // 'connect' or 'pass'
    chatMessage: ''
  });

  // User B (Leo) state
  const [userB, setUserB] = useState({
    name: 'Leo Varma',
    age: 28,
    role: 'Urban Architect',
    vibe: 'Espresso & Work',
    timeSlot: '5:30 PM – 7:00 PM',
    venue: 'The Roastery & Artisan Lab',
    ratingDecision: null, // 'connect' or 'pass'
    chatMessage: ''
  });

  // BLE Handshake state
  const [simulatedDistance, setSimulatedDistance] = useState(8.5); // meters
  const [rssi, setRssi] = useState(-78); // dBm
  const [handshakeProgress, setHandshakeProgress] = useState(0); // 0 to 100%
  const [useOpticalFallback, setUseOpticalFallback] = useState(false);
  const [opticalPin] = useState('4829');

  // Lockout Timer (15:00 minutes)
  const [lockoutSecondsLeft, setLockoutSecondsLeft] = useState(900); // 15 mins = 900s
  const [isTimerRunning, setIsTimerRunning] = useState(false);

  // Chat conversation when matched
  const [messages, setMessages] = useState([
    { sender: 'system', text: 'Mutual interest confirmed! Digital chat unlocked.' },
    { sender: 'maya', text: 'Hey Leo! Great chatting about sustainable urban architecture.' },
    { sender: 'leo', text: 'Likewise Maya! Your thoughts on pedestrian-first streets were fascinating.' }
  ]);

  // Handle RSSI calculation based on distance
  useEffect(() => {
    // Free space path loss approximation for BLE: RSSI ~ -40 - 20*log10(dist)
    const computedRssi = Math.round(-42 - 22 * Math.log10(Math.max(0.5, simulatedDistance)));
    setRssi(computedRssi);

    // If distance <= 3.0 meters (RSSI >= -68 dBm), advance handshake progress
    if (stage === 'proximity') {
      if (simulatedDistance <= 3.0) {
        const interval = setInterval(() => {
          setHandshakeProgress(prev => {
            if (prev >= 100) {
              clearInterval(interval);
              // Auto-advance to lockout
              setTimeout(() => {
                setStage('lockout');
                setIsTimerRunning(true);
              }, 600);
              return 100;
            }
            return prev + 25;
          });
        }, 300);
        return () => clearInterval(interval);
      } else {
        setHandshakeProgress(0);
      }
    }
  }, [simulatedDistance, stage]);

  // Lockout countdown timer
  useEffect(() => {
    let timer;
    if (stage === 'lockout' && isTimerRunning && lockoutSecondsLeft > 0) {
      timer = setInterval(() => {
        setLockoutSecondsLeft(prev => {
          if (prev <= 1) {
            clearInterval(timer);
            setStage('rating');
            return 0;
          }
          return prev - 1;
        });
      }, 1000);
    }
    return () => clearInterval(timer);
  }, [stage, isTimerRunning, lockoutSecondsLeft]);

  // Trigger double-blind decision evaluation
  const handleRating = (user, decision) => {
    if (user === 'maya') {
      setUserA(prev => ({ ...prev, ratingDecision: decision }));
    } else {
      setUserB(prev => ({ ...prev, ratingDecision: decision }));
    }
  };

  // Evaluate match once both decisions are made
  useEffect(() => {
    if (stage === 'rating' && userA.ratingDecision && userB.ratingDecision) {
      setTimeout(() => {
        setStage('resolved');
        if (userA.ratingDecision === 'connect' && userB.ratingDecision === 'connect') {
          // Confetti celebration!
          confetti({
            particleCount: 100,
            spread: 70,
            origin: { y: 0.6 }
          });
        }
      }, 600);
    }
  }, [userA.ratingDecision, userB.ratingDecision, stage]);

  // Fast forward lockout timer for demo purposes
  const fastForwardLockout = () => {
    setLockoutSecondsLeft(0);
    setStage('rating');
  };

  // Reset demo
  const resetDemo = () => {
    setStage('intent');
    setSimulatedDistance(8.5);
    setHandshakeProgress(0);
    setLockoutSecondsLeft(900);
    setIsTimerRunning(false);
    setUseOpticalFallback(false);
    setUserA(prev => ({ ...prev, ratingDecision: null, chatMessage: '' }));
    setUserB(prev => ({ ...prev, ratingDecision: null, chatMessage: '' }));
  };

  // Format MM:SS
  const formatTime = (secs) => {
    const m = Math.floor(secs / 60);
    const s = secs % 60;
    return `${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
  };

  // Send message in unlocked chat
  const sendMessage = (sender) => {
    const text = sender === 'maya' ? userA.chatMessage : userB.chatMessage;
    if (!text.trim()) return;
    setMessages(prev => [...prev, { sender, text }]);
    if (sender === 'maya') setUserA(prev => ({ ...prev, chatMessage: '' }));
    else setUserB(prev => ({ ...prev, chatMessage: '' }));
  };

  // Vibe tag options
  const vibeOptions = [
    { label: 'Espresso & Work', icon: Coffee },
    { label: 'Art & Culture', icon: Palette },
    { label: 'Casual Conversation', icon: Compass },
    { label: 'Book Exchange', icon: BookOpen }
  ];

  return (
    <div style={{ maxWidth: '1280px', margin: '0 auto', padding: '24px', display: 'flex', flexDirection: 'column', gap: '24px' }}>
      
      {/* Top Simulation Toolbar */}
      <div className="glass-panel" style={{
        padding: '20px 28px',
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        flexWrap: 'wrap',
        gap: '16px'
      }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <span className="badge badge-rose">Live Dual-Device Sandbox</span>
            <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)' }}>
              Current Stage: <strong style={{ color: 'var(--text-primary)', textTransform: 'uppercase' }}>{stage}</strong>
            </span>
          </div>
          <h2 style={{ fontSize: '1.3rem', fontWeight: 800, marginTop: '4px' }}>
            The "Meet First, Match Later" Physical Lifecycle
          </h2>
        </div>

        {/* Stage Navigation & Controls */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
          <div style={{
            display: 'flex',
            background: 'rgba(255, 255, 255, 0.05)',
            borderRadius: 'var(--radius-pill)',
            padding: '3px',
            border: '1px solid rgba(255, 255, 255, 0.08)'
          }}>
            <button
              onClick={() => setViewMode('dual')}
              style={{
                border: 'none',
                padding: '6px 14px',
                borderRadius: 'var(--radius-pill)',
                fontSize: '0.75rem',
                fontWeight: 600,
                cursor: 'pointer',
                background: viewMode === 'dual' ? 'var(--brand-gradient)' : 'transparent',
                color: viewMode === 'dual' ? '#fff' : 'var(--text-muted)'
              }}
            >
              Dual Phone (Side-by-Side)
            </button>
            <button
              onClick={() => setViewMode('single')}
              style={{
                border: 'none',
                padding: '6px 14px',
                borderRadius: 'var(--radius-pill)',
                fontSize: '0.75rem',
                fontWeight: 600,
                cursor: 'pointer',
                background: viewMode === 'single' ? 'var(--brand-gradient)' : 'transparent',
                color: viewMode === 'single' ? '#fff' : 'var(--text-muted)'
              }}
            >
              Single Focused View
            </button>
          </div>

          {viewMode === 'single' && (
            <div style={{ display: 'flex', gap: '6px' }}>
              <button
                onClick={() => setFocusedUser('maya')}
                className={focusedUser === 'maya' ? 'btn-primary' : 'btn-secondary'}
                style={{ fontSize: '0.75rem', padding: '6px 12px' }}
              >
                Maya's Phone
              </button>
              <button
                onClick={() => setFocusedUser('leo')}
                className={focusedUser === 'leo' ? 'btn-primary' : 'btn-secondary'}
                style={{ fontSize: '0.75rem', padding: '6px 12px' }}
              >
                Leo's Phone
              </button>
            </div>
          )}

          <button onClick={resetDemo} className="btn-secondary" style={{ fontSize: '0.8rem', padding: '7px 14px' }}>
            <RotateCcw size={14} />
            Reset Flow
          </button>
        </div>
      </div>

      {/* Lifecycle Stage Steps Breadcrumbs */}
      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
        gap: '12px'
      }}>
        {[
          { key: 'intent', num: '1', label: 'Intent & Vibe' },
          { key: 'arrived', num: '2', label: 'Macro Geofence' },
          { key: 'proximity', num: '3', label: 'Sub-3m Handshake' },
          { key: 'lockout', num: '4', label: '15m In-Person Lock' },
          { key: 'rating', num: '5', label: 'Double-Blind Affirm' },
          { key: 'resolved', num: '6', label: 'Match / Expire' }
        ].map(step => {
          const isActive = stage === step.key;
          const isPassed = ['intent', 'arrived', 'proximity', 'lockout', 'rating', 'resolved'].indexOf(stage) >
                           ['intent', 'arrived', 'proximity', 'lockout', 'rating', 'resolved'].indexOf(step.key);

          return (
            <div
              key={step.key}
              onClick={() => setStage(step.key)}
              style={{
                background: isActive ? 'rgba(255, 90, 121, 0.12)' : 'rgba(255, 255, 255, 0.03)',
                border: isActive ? '1px solid var(--brand-pink)' : isPassed ? '1px solid rgba(16, 185, 129, 0.3)' : '1px solid rgba(255, 255, 255, 0.08)',
                borderRadius: 'var(--radius-md)',
                padding: '12px 14px',
                cursor: 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '10px',
                transition: 'all 0.2s'
              }}
            >
              <div style={{
                width: '24px',
                height: '24px',
                borderRadius: '50%',
                background: isActive ? 'var(--brand-pink)' : isPassed ? 'var(--status-emerald)' : 'rgba(255, 255, 255, 0.1)',
                color: '#fff',
                fontSize: '0.75rem',
                fontWeight: 700,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center'
              }}>
                {isPassed ? <Check size={14} /> : step.num}
              </div>
              <span style={{ fontSize: '0.85rem', fontWeight: isActive ? 700 : 500, color: isActive ? '#fff' : 'var(--text-secondary)' }}>
                {step.label}
              </span>
            </div>
          );
        })}
      </div>

      {/* Stage Interactive Controls Bar (Simulating Physical Real-World Events) */}
      <div className="glass-panel" style={{ padding: '18px 24px', background: 'rgba(20, 10, 34, 0.8)' }}>
        {stage === 'intent' && (
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px' }}>
            <div>
              <span style={{ fontWeight: 700, fontSize: '0.95rem', color: 'var(--text-primary)' }}>Step 1: Set Availability & Vibe</span>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Users define active slots and conversational context before leaving home.</p>
            </div>
            <button onClick={() => setStage('arrived')} className="btn-primary" style={{ fontSize: '0.85rem' }}>
              Simulate Arrival at Venue (Enter Geofence) →
            </button>
          </div>
        )}

        {stage === 'arrived' && (
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px' }}>
            <div>
              <span style={{ fontWeight: 700, fontSize: '0.95rem', color: '#06B6D4' }}>Step 2: Tier 1 Macro Geofence Triggered (`VENUE_ARRIVED`)</span>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Background OS geofence fired. Push alert sent to bring app to foreground table-side.</p>
            </div>
            <button onClick={() => setStage('proximity')} className="btn-primary" style={{ fontSize: '0.85rem' }}>
              Walk to Table & Start BLE Scanning →
            </button>
          </div>
        )}

        {stage === 'proximity' && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px' }}>
              <div>
                <span style={{ fontWeight: 700, fontSize: '0.95rem', color: 'var(--brand-pink)' }}>
                  Step 3: Sub-3m Mutual BLE Handshake (Anchor & Intersect)
                </span>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                  Drag proximity slider closer. Signal must be ≤ 3.0m (RSSI ≥ -68 dBm) for 5s to verify physical presence.
                </p>
              </div>

              <button
                onClick={() => setUseOpticalFallback(!useOpticalFallback)}
                className="btn-secondary"
                style={{ fontSize: '0.75rem', padding: '6px 12px' }}
              >
                <QrCode size={14} />
                {useOpticalFallback ? "Switch Back to BLE" : "Simulate BLE Fail (Use Optical QR/PIN)"}
              </button>
            </div>

            {/* Proximity Slider */}
            <div style={{ display: 'flex', alignItems: 'center', gap: '20px' }}>
              <div style={{ flex: 1 }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.8rem', marginBottom: '6px' }}>
                  <span>Physical Distance: <strong style={{ color: simulatedDistance <= 3.0 ? 'var(--status-emerald)' : 'var(--status-amber)' }}>{simulatedDistance.toFixed(1)}m</strong></span>
                  <span>Mutual RSSI: <strong style={{ fontFamily: 'var(--font-mono)' }}>{rssi} dBm</strong></span>
                  <span>Threshold: <strong>≤ 3.0m (≥ -68 dBm)</strong></span>
                </div>
                <input
                  type="range"
                  min="0.8"
                  max="14.0"
                  step="0.2"
                  value={simulatedDistance}
                  onChange={(e) => setSimulatedDistance(parseFloat(e.target.value))}
                />
              </div>

              {simulatedDistance <= 3.0 && (
                <div style={{ minWidth: '160px', textAlign: 'center' }}>
                  <div style={{ fontSize: '0.75rem', color: 'var(--status-emerald)', fontWeight: 600 }}>
                    Locking Handshake: {handshakeProgress}%
                  </div>
                  <div style={{ width: '100%', height: '6px', background: 'rgba(255, 255, 255, 0.1)', borderRadius: '3px', marginTop: '4px', overflow: 'hidden' }}>
                    <div style={{ width: `${handshakeProgress}%`, height: '100%', background: 'var(--status-emerald)', transition: 'width 0.3s' }} />
                  </div>
                </div>
              )}
            </div>
          </div>
        )}

        {stage === 'lockout' && (
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px' }}>
            <div>
              <span style={{ fontWeight: 700, fontSize: '0.95rem', color: '#A855F7' }}>
                Step 4: Mandatory 15-Minute Human Interaction Lockout
              </span>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                Digital blackout active. Messaging & profiles locked. Users engage in real-world dialogue.
              </p>
            </div>

            <button onClick={fastForwardLockout} className="btn-primary" style={{ fontSize: '0.85rem' }}>
              <FastForward size={16} />
              Fast-Forward 15-Min Buffer to 00:00 →
            </button>
          </div>
        )}

        {stage === 'rating' && (
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px' }}>
            <div>
              <span style={{ fontWeight: 700, fontSize: '0.95rem', color: 'var(--status-amber)' }}>
                Step 5: Private Double-Blind Decision Prompt
              </span>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                Submit private response on each phone below: "Connect on Coople?" [Connect] or [Pass].
              </p>
            </div>

            <div style={{ display: 'flex', gap: '8px' }}>
              <button
                onClick={() => {
                  handleRating('maya', 'connect');
                  handleRating('leo', 'pass');
                }}
                className="btn-secondary"
                style={{ fontSize: '0.75rem', padding: '6px 12px' }}
              >
                Test Silent Expire (Maya Connect, Leo Pass)
              </button>
              <button
                onClick={() => {
                  handleRating('maya', 'connect');
                  handleRating('leo', 'connect');
                }}
                className="btn-primary"
                style={{ fontSize: '0.75rem', padding: '6px 12px' }}
              >
                Test Mutual Match (Both Connect)
              </button>
            </div>
          </div>
        )}

        {stage === 'resolved' && (
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px' }}>
            <div>
              <span style={{ fontWeight: 700, fontSize: '0.95rem', color: (userA.ratingDecision === 'connect' && userB.ratingDecision === 'connect') ? 'var(--status-emerald)' : 'var(--text-muted)' }}>
                Step 6: Resolution Outcome
              </span>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                {(userA.ratingDecision === 'connect' && userB.ratingDecision === 'connect') 
                  ? "MATCH_CONFIRMED: Real-time encrypted chat and in-venue discount perk unlocked!"
                  : "SILENT EXPIRE: Session expired gracefully without notifying the other party of rejection."}
              </p>
            </div>

            <button onClick={resetDemo} className="btn-secondary" style={{ fontSize: '0.85rem' }}>
              <RotateCcw size={15} />
              Run Simulation Again
            </button>
          </div>
        )}
      </div>

      {/* Main Dual-Phone Frame Display */}
      <div style={{
        display: 'flex',
        justifyContent: 'center',
        alignItems: 'center',
        gap: '40px',
        flexWrap: 'wrap',
        margin: '10px 0'
      }}>
        
        {/* ========================================================================= */}
        {/* PHONE A: MAYA SEN */}
        {/* ========================================================================= */}
        {(viewMode === 'dual' || focusedUser === 'maya') && (
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '12px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <span className="badge badge-purple" style={{ textTransform: 'none', fontSize: '0.85rem' }}>
                User A: {userA.name} ({userA.age}) • {userA.role}
              </span>
            </div>

            <div className="phone-chassis">
              {/* Dynamic Island */}
              <div className="dynamic-island">
                <div style={{ width: '8px', height: '8px', borderRadius: '50%', background: '#10B981' }} />
                <span style={{ fontSize: '10px', color: '#fff', fontFamily: 'var(--font-mono)' }}>Coople BLE</span>
              </div>

              {/* Status Bar */}
              <div style={{ padding: '14px 24px 8px', display: 'flex', justifyContent: 'space-between', fontSize: '11px', color: '#CBD5E1' }}>
                <span>9:41</span>
                <span>5G • 98%</span>
              </div>

              {/* Screen Contents */}
              <div className="phone-screen">
                {renderPhoneContent('maya', userA, userB)}
              </div>

              {/* Home Indicator */}
              <div className="home-indicator" />
            </div>
          </div>
        )}

        {/* ========================================================================= */}
        {/* PHONE B: LEO VARMA */}
        {/* ========================================================================= */}
        {(viewMode === 'dual' || focusedUser === 'leo') && (
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '12px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <span className="badge badge-cyan" style={{ textTransform: 'none', fontSize: '0.85rem' }}>
                User B: {userB.name} ({userB.age}) • {userB.role}
              </span>
            </div>

            <div className="phone-chassis">
              {/* Dynamic Island */}
              <div className="dynamic-island">
                <div style={{ width: '8px', height: '8px', borderRadius: '50%', background: '#10B981' }} />
                <span style={{ fontSize: '10px', color: '#fff', fontFamily: 'var(--font-mono)' }}>Coople BLE</span>
              </div>

              {/* Status Bar */}
              <div style={{ padding: '14px 24px 8px', display: 'flex', justifyContent: 'space-between', fontSize: '11px', color: '#CBD5E1' }}>
                <span>9:41</span>
                <span>5G • 94%</span>
              </div>

              {/* Screen Contents */}
              <div className="phone-screen">
                {renderPhoneContent('leo', userB, userA)}
              </div>

              {/* Home Indicator */}
              <div className="home-indicator" />
            </div>
          </div>
        )}

      </div>

    </div>
  );

  // Helper renderer for phone screen content based on current stage
  function renderPhoneContent(userKey, me, peer) {
    const isMaya = userKey === 'maya';
    const accentColor = isMaya ? 'var(--brand-pink)' : '#06B6D4';

    return (
      <div style={{ padding: '20px 16px', display: 'flex', flexDirection: 'column', height: '100%', gap: '16px' }}>
        
        {/* Top App Header */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <img src="/coople_logo.png" alt="Coople" style={{ height: '22px' }} />
          <span className="badge badge-purple" style={{ fontSize: '0.65rem', padding: '2px 8px' }}>
            {stage === 'lockout' ? 'Locked Buffer' : stage === 'resolved' ? 'Matched' : 'Proximity Mode'}
          </span>
        </div>

        {/* STAGE 1: INTENT & AVAILABILITY */}
        {stage === 'intent' && (
          <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '16px', flex: 1 }}>
            <div style={{ textAlign: 'center', padding: '10px 0' }}>
              <h3 style={{ fontSize: '1.2rem', fontWeight: 800 }}>Schedule Intent</h3>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Meet in person before any digital chat</p>
            </div>

            <div style={{ background: 'rgba(255, 255, 255, 0.04)', borderRadius: 'var(--radius-md)', padding: '14px', border: '1px solid rgba(255, 255, 255, 0.08)' }}>
              <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Active Time Slot</div>
              <div style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '2px', color: accentColor }}>
                {me.timeSlot}
              </div>
            </div>

            <div>
              <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '8px' }}>Choose Vibe Tag</div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px' }}>
                {vibeOptions.map(v => {
                  const Icon = v.icon;
                  const isSelected = me.vibe === v.label;
                  return (
                    <div
                      key={v.label}
                      style={{
                        padding: '10px 8px',
                        borderRadius: 'var(--radius-sm)',
                        background: isSelected ? 'rgba(255, 90, 121, 0.15)' : 'rgba(255, 255, 255, 0.03)',
                        border: isSelected ? '1px solid var(--brand-pink)' : '1px solid rgba(255, 255, 255, 0.06)',
                        fontSize: '0.75rem',
                        fontWeight: 600,
                        display: 'flex',
                        alignItems: 'center',
                        gap: '6px',
                        color: isSelected ? '#fff' : 'var(--text-secondary)'
                      }}
                    >
                      <Icon size={14} style={{ color: isSelected ? 'var(--brand-pink)' : 'inherit' }} />
                      <span style={{ fontSize: '0.7rem' }}>{v.label}</span>
                    </div>
                  );
                })}
              </div>
            </div>

            <div style={{ background: 'rgba(255, 255, 255, 0.04)', borderRadius: 'var(--radius-md)', padding: '14px', border: '1px solid rgba(255, 255, 255, 0.08)' }}>
              <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Target Partner Venue</div>
              <div style={{ fontSize: '0.9rem', fontWeight: 700, marginTop: '2px', display: 'flex', alignItems: 'center', gap: '6px' }}>
                <MapPin size={14} style={{ color: 'var(--brand-pink)' }} />
                {me.venue}
              </div>
            </div>

            <div style={{ marginTop: 'auto' }}>
              <button
                onClick={() => setStage('arrived')}
                className="btn-primary"
                style={{ width: '100%', padding: '12px', fontSize: '0.85rem' }}
              >
                I'm Heading Out
              </button>
            </div>
          </div>
        )}

        {/* STAGE 2: VENUE ARRIVED (MACRO GEOFENCE TRIGGER) */}
        {stage === 'arrived' && (
          <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '16px', flex: 1, justifyContent: 'center', alignItems: 'center', textAlign: 'center' }}>
            <div style={{
              width: '80px',
              height: '80px',
              borderRadius: '50%',
              background: 'rgba(6, 182, 212, 0.15)',
              border: '1px solid rgba(6, 182, 212, 0.4)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: '#06B6D4'
            }}>
              <MapPin size={36} />
            </div>

            <div>
              <span className="badge badge-cyan" style={{ fontSize: '0.7rem' }}>VENUE_ARRIVED</span>
              <h3 style={{ fontSize: '1.25rem', fontWeight: 800, marginTop: '8px' }}>
                Welcome to The Roastery!
              </h3>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '4px', padding: '0 10px' }}>
                You've entered the 50m venue perimeter. Find a seat and keep Coople open on your table to initiate physical handshake.
              </p>
            </div>

            {/* Notification alert banner */}
            <div style={{
              background: 'rgba(255, 255, 255, 0.05)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              borderRadius: 'var(--radius-md)',
              padding: '12px',
              fontSize: '0.75rem',
              color: 'var(--text-secondary)',
              textAlign: 'left',
              width: '100%'
            }}>
              <div style={{ fontWeight: 700, color: '#fff', marginBottom: '2px' }}>🔔 Local System Notification</div>
              "You've arrived! Keep Coople open on your table to connect with your pair."
            </div>

            <button
              onClick={() => setStage('proximity')}
              className="btn-primary"
              style={{ width: '100%', padding: '12px', fontSize: '0.85rem', marginTop: '10px' }}
            >
              Take a Seat (Start BLE Sync)
            </button>
          </div>
        )}

        {/* STAGE 3: SUB-3M PHYSICAL BLE HANDSHAKE / OPTICAL FALLBACK */}
        {stage === 'proximity' && (
          <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '14px', flex: 1 }}>
            <div style={{ textAlign: 'center' }}>
              <span className="badge badge-rose" style={{ fontSize: '0.7rem' }}>Scanning for Pair</span>
              <h3 style={{ fontSize: '1.15rem', fontWeight: 800, marginTop: '6px' }}>
                Micro-Proximity Verification
              </h3>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                Conversational range (≤ 3.0 meters required)
              </p>
            </div>

            {/* BLE Radar or Optical View */}
            {!useOpticalFallback ? (
              <div style={{
                position: 'relative',
                height: '190px',
                background: 'radial-gradient(circle, rgba(168, 85, 247, 0.2) 0%, rgba(12, 6, 23, 0.9) 75%)',
                borderRadius: 'var(--radius-lg)',
                border: '1px solid rgba(255, 255, 255, 0.08)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                overflow: 'hidden'
              }}>
                {/* Radar Rings */}
                <div className="radar-ring" style={{ width: '60px', height: '60px' }} />
                <div className="radar-ring" style={{ width: '110px', height: '110px', animationDelay: '0.9s' }} />
                <div className="radar-ring" style={{ width: '160px', height: '160px', animationDelay: '1.8s' }} />

                {/* Center Device Icon */}
                <div style={{
                  position: 'relative',
                  zIndex: 2,
                  width: '42px',
                  height: '42px',
                  borderRadius: '50%',
                  background: 'var(--brand-gradient)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  boxShadow: '0 0 20px rgba(255, 90, 121, 0.6)'
                }}>
                  <Radio size={20} color="#fff" />
                </div>

                {/* Status Pill */}
                <div style={{
                  position: 'absolute',
                  bottom: '10px',
                  background: 'rgba(0, 0, 0, 0.6)',
                  backdropFilter: 'blur(8px)',
                  padding: '4px 10px',
                  borderRadius: 'var(--radius-pill)',
                  fontSize: '0.7rem',
                  fontFamily: 'var(--font-mono)',
                  color: simulatedDistance <= 3.0 ? 'var(--status-emerald)' : '#CBD5E1'
                }}>
                  {simulatedDistance <= 3.0 ? `RSSI: ${rssi} dBm (Sub-3m Lock)` : `Distance: ${simulatedDistance.toFixed(1)}m (${rssi} dBm)`}
                </div>
              </div>
            ) : (
              /* Optical Fallback Mode */
              <div style={{
                background: 'rgba(255, 255, 255, 0.03)',
                border: '1px solid rgba(245, 158, 11, 0.3)',
                borderRadius: 'var(--radius-lg)',
                padding: '16px',
                textAlign: 'center',
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                gap: '10px'
              }}>
                <span className="badge badge-amber" style={{ fontSize: '0.65rem' }}>Optical Fallback Mode</span>
                <div style={{ background: '#fff', padding: '10px', borderRadius: '8px' }}>
                  <QrCode size={110} color="#000" />
                </div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                  Mutual 4-Digit Table PIN:
                </div>
                <div style={{ fontSize: '1.4rem', fontWeight: 800, fontFamily: 'var(--font-mono)', letterSpacing: '4px', color: '#F59E0B' }}>
                  {opticalPin}
                </div>
                <button
                  onClick={() => {
                    setStage('lockout');
                    setIsTimerRunning(true);
                  }}
                  className="btn-primary"
                  style={{ width: '100%', fontSize: '0.75rem', padding: '8px' }}
                >
                  Table Confirmed PIN →
                </button>
              </div>
            )}

            {/* Telemetry info */}
            <div style={{ background: 'rgba(255, 255, 255, 0.03)', padding: '10px 12px', borderRadius: 'var(--radius-sm)', fontSize: '0.7rem', color: 'var(--text-muted)' }}>
              <div>Service UUID: <code>0000c001-0000-1000-8000-00805f9b34fb</code></div>
              <div style={{ marginTop: '2px' }}>Rotating Ephemeral Token: <code>e8b1_9a42... (90s)</code></div>
            </div>
          </div>
        )}

        {/* STAGE 4: MANDATORY 15-MINUTE IN-PERSON INTERACTION LOCKOUT BUFFER */}
        {stage === 'lockout' && (
          <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '16px', flex: 1, alignItems: 'center', textAlign: 'center', justifyContent: 'center' }}>
            <div style={{
              width: '50px',
              height: '50px',
              borderRadius: '50%',
              background: 'rgba(255, 90, 121, 0.15)',
              border: '1px solid rgba(255, 90, 121, 0.3)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: 'var(--brand-pink)'
            }}>
              <Lock size={22} />
            </div>

            <div>
              <span className="badge badge-rose" style={{ fontSize: '0.7rem' }}>Digital Lockout Active</span>
              <h3 style={{ fontSize: '1.25rem', fontWeight: 800, marginTop: '6px' }}>
                Put Down Your Phones
              </h3>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '2px' }}>
                Mandatory face-to-face interaction buffer. Messaging is locked.
              </p>
            </div>

            {/* Circular Countdown Ring */}
            <div style={{
              width: '140px',
              height: '140px',
              borderRadius: '50%',
              border: '4px solid rgba(255, 255, 255, 0.08)',
              borderTopColor: 'var(--brand-pink)',
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              animation: 'pulseGlow 2s ease-in-out infinite'
            }}>
              <div style={{ fontSize: '1.8rem', fontWeight: 800, fontFamily: 'var(--font-mono)', color: '#fff' }}>
                {formatTime(lockoutSecondsLeft)}
              </div>
              <div style={{ fontSize: '0.7rem', color: 'var(--text-dim)' }}>human buffer</div>
            </div>

            {/* Conversation Starter Spark Card */}
            <div style={{
              background: 'rgba(255, 255, 255, 0.04)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              borderRadius: 'var(--radius-md)',
              padding: '12px 14px',
              textAlign: 'left',
              width: '100%'
            }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.75rem', fontWeight: 700, color: 'var(--brand-peach)', marginBottom: '4px' }}>
                <Sparkles size={14} />
                Conversation Spark
              </div>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', lineHeight: '1.4' }}>
                "Ask your pair about what inspired their current work, or their favorite hidden coffee corner in the city."
              </p>
            </div>
          </div>
        )}

        {/* STAGE 5: DOUBLE-BLIND RATING DECISION */}
        {stage === 'rating' && (
          <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '16px', flex: 1, justifyContent: 'center', alignItems: 'center', textAlign: 'center' }}>
            <div style={{
              width: '54px',
              height: '54px',
              borderRadius: '50%',
              background: 'rgba(168, 85, 247, 0.15)',
              border: '1px solid rgba(168, 85, 247, 0.3)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: '#A855F7'
            }}>
              <Heart size={24} />
            </div>

            <div>
              <span className="badge badge-purple" style={{ fontSize: '0.7rem' }}>Buffer Concluded</span>
              <h3 style={{ fontSize: '1.3rem', fontWeight: 800, marginTop: '8px' }}>
                Connect on Coople?
              </h3>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '4px', padding: '0 8px' }}>
                Your response is strictly private. If either user passes, no notification is sent.
              </p>
            </div>

            {/* Decision Buttons */}
            {me.ratingDecision === null ? (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px', width: '100%', marginTop: '10px' }}>
                <button
                  onClick={() => handleRating(userKey, 'connect')}
                  className="btn-primary"
                  style={{ padding: '14px', fontSize: '0.95rem' }}
                >
                  <Check size={18} />
                  Connect with {peer.name}
                </button>

                <button
                  onClick={() => handleRating(userKey, 'pass')}
                  className="btn-secondary"
                  style={{ padding: '12px', fontSize: '0.9rem' }}
                >
                  <X size={16} />
                  Pass Gracefully (Silent)
                </button>
              </div>
            ) : (
              <div style={{
                background: 'rgba(255, 255, 255, 0.05)',
                borderRadius: 'var(--radius-md)',
                padding: '20px',
                width: '100%',
                border: '1px solid rgba(255, 255, 255, 0.1)'
              }}>
                <div style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>Your Private Vote:</div>
                <div style={{ fontSize: '1.1rem', fontWeight: 800, marginTop: '4px', color: me.ratingDecision === 'connect' ? 'var(--status-emerald)' : 'var(--text-muted)' }}>
                  {me.ratingDecision === 'connect' ? '✓ Affirmative (Connect)' : '✕ Pass (Silent Expire)'}
                </div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-dim)', marginTop: '8px' }}>
                  Awaiting asynchronous resolution...
                </div>
              </div>
            )}
          </div>
        )}

        {/* STAGE 6: RESOLVED (MATCH CONFIRMED OR SILENT EXPIRE) */}
        {stage === 'resolved' && (
          <div className="animate-fade-in" style={{ display: 'flex', flexDirection: 'column', gap: '14px', flex: 1 }}>
            {userA.ratingDecision === 'connect' && userB.ratingDecision === 'connect' ? (
              /* MATCH CONFIRMED: UNLOCK CHAT & PERK */
              <div style={{ display: 'flex', flexDirection: 'column', height: '100%', gap: '12px' }}>
                <div style={{
                  background: 'linear-gradient(135deg, rgba(255, 90, 121, 0.2) 0%, rgba(168, 85, 247, 0.2) 100%)',
                  borderRadius: 'var(--radius-md)',
                  padding: '12px',
                  border: '1px solid rgba(255, 90, 121, 0.3)',
                  textAlign: 'center'
                }}>
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '6px', fontSize: '0.85rem', fontWeight: 800, color: '#fff' }}>
                    <Sparkles size={16} style={{ color: 'var(--brand-pink)' }} />
                    MATCH CONFIRMED!
                  </div>
                  <p style={{ fontSize: '0.7rem', color: 'var(--text-secondary)', marginTop: '2px' }}>
                    Encrypted chat unlocked • 15% table discount ready
                  </p>
                </div>

                {/* In-Venue Discount Coupon */}
                <div style={{
                  background: 'rgba(255, 255, 255, 0.04)',
                  border: '1px dashed rgba(16, 185, 129, 0.5)',
                  borderRadius: 'var(--radius-sm)',
                  padding: '8px 12px',
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  fontSize: '0.75rem'
                }}>
                  <div>
                    <div style={{ fontWeight: 700, color: 'var(--status-emerald)' }}>15% Off Barista Bill</div>
                    <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)' }}>Code: COOPLE-ROAST-15</div>
                  </div>
                  <span className="badge badge-emerald" style={{ fontSize: '0.65rem' }}>Show Staff</span>
                </div>

                {/* Chat Messages Log */}
                <div style={{
                  flex: 1,
                  overflowY: 'auto',
                  background: 'rgba(0, 0, 0, 0.25)',
                  borderRadius: 'var(--radius-md)',
                  padding: '10px',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: '8px',
                  border: '1px solid rgba(255, 255, 255, 0.05)'
                }}>
                  {messages.map((m, idx) => {
                    if (m.sender === 'system') {
                      return (
                        <div key={idx} style={{ textAlign: 'center', fontSize: '0.65rem', color: 'var(--text-dim)', margin: '4px 0' }}>
                          🔒 {m.text}
                        </div>
                      );
                    }
                    const isMyMsg = m.sender === userKey;
                    return (
                      <div
                        key={idx}
                        style={{
                          alignSelf: isMyMsg ? 'flex-end' : 'flex-start',
                          background: isMyMsg ? 'var(--brand-gradient)' : 'rgba(255, 255, 255, 0.08)',
                          color: '#fff',
                          padding: '8px 12px',
                          borderRadius: isMyMsg ? '14px 14px 2px 14px' : '14px 14px 14px 2px',
                          fontSize: '0.75rem',
                          maxWidth: '85%',
                          lineHeight: '1.4'
                        }}
                      >
                        {m.text}
                      </div>
                    );
                  })}
                </div>

                {/* Chat Input Field */}
                <div style={{ display: 'flex', gap: '6px' }}>
                  <input
                    type="text"
                    value={me.chatMessage}
                    onChange={(e) => {
                      const val = e.target.value;
                      if (isMaya) setUserA(prev => ({ ...prev, chatMessage: val }));
                      else setUserB(prev => ({ ...prev, chatMessage: val }));
                    }}
                    onKeyDown={(e) => {
                      if (e.key === 'Enter') sendMessage(userKey);
                    }}
                    placeholder={`Message ${peer.name}...`}
                    style={{
                      flex: 1,
                      background: 'rgba(255, 255, 255, 0.06)',
                      border: '1px solid rgba(255, 255, 255, 0.12)',
                      borderRadius: 'var(--radius-pill)',
                      padding: '8px 14px',
                      color: '#fff',
                      fontSize: '0.75rem',
                      outline: 'none'
                    }}
                  />
                  <button
                    onClick={() => sendMessage(userKey)}
                    style={{
                      width: '34px',
                      height: '34px',
                      borderRadius: '50%',
                      background: 'var(--brand-gradient)',
                      border: 'none',
                      color: '#fff',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      cursor: 'pointer'
                    }}
                  >
                    <Send size={14} />
                  </button>
                </div>
              </div>
            ) : (
              /* SILENT EXPIRE */
              <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', flex: 1, textAlign: 'center', gap: '12px' }}>
                <div style={{
                  width: '50px',
                  height: '50px',
                  borderRadius: '50%',
                  background: 'rgba(255, 255, 255, 0.05)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  color: 'var(--text-muted)'
                }}>
                  <Clock size={24} />
                </div>
                <div>
                  <h4 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Session Concluded</h4>
                  <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '4px', padding: '0 10px' }}>
                    Thank you for meeting at The Roastery! Your session has silently wrapped up with zero exposure.
                  </p>
                </div>
                <div style={{
                  background: 'rgba(255, 255, 255, 0.03)',
                  border: '1px solid rgba(255, 255, 255, 0.08)',
                  borderRadius: 'var(--radius-md)',
                  padding: '12px',
                  fontSize: '0.75rem',
                  color: 'var(--text-secondary)',
                  textAlign: 'left'
                }}>
                  🛡️ <strong>Double-Blind Guarantee:</strong> Neither party receives an explicit rejection notification. Safe, pressure-free real-world encounters.
                </div>
                <button
                  onClick={resetDemo}
                  className="btn-secondary"
                  style={{ fontSize: '0.8rem', padding: '8px 16px', marginTop: '10px' }}
                >
                  Return to Discovery Feed
                </button>
              </div>
            )}
          </div>
        )}

      </div>
    );
  }
}
