import React, { useState } from 'react';
import { 
  DollarSign, Download, Receipt, FileText, CheckCircle2, 
  CreditCard, Calendar, ArrowUpRight, ShieldCheck, X
} from 'lucide-react';

export default function SettlementAndBilling({ venue }) {
  const [selectedInvoice, setSelectedInvoice] = useState(null);

  // Billing summary
  const billingSummary = {
    planName: 'Growth Partner Subscription',
    planRate: '$199.00 / month',
    billingCycle: 'Aug 01, 2026 – Aug 31, 2026',
    verifiedArrivalsThisMonth: 77,
    arrivalFeeRate: '$0.75 / verified arrival',
    arrivalSubtotal: (77 * 0.75).toFixed(2), // $57.75
    monthlySaaS: '199.00',
    totalDue: (77 * 0.75 + 199.00).toFixed(2), // $256.75
    nextBillingDate: 'Sep 01, 2026',
    paymentMethod: 'HDFC Corporate Card •••• 4092'
  };

  // Historical invoice statements
  const invoices = [
    {
      id: 'INV-2026-08',
      period: 'August 2026 (Current)',
      arrivals: 77,
      footfallCost: '$57.75',
      subscriptionCost: '$199.00',
      totalAmount: '$256.75',
      status: 'PENDING_CYCLE',
      date: 'Aug 31, 2026'
    },
    {
      id: 'INV-2026-07',
      period: 'July 2026',
      arrivals: 142,
      footfallCost: '$106.50',
      subscriptionCost: '$199.00',
      totalAmount: '$305.50',
      status: 'PAID',
      date: 'Jul 31, 2026'
    },
    {
      id: 'INV-2026-06',
      period: 'June 2026',
      arrivals: 118,
      footfallCost: '$88.50',
      subscriptionCost: '$199.00',
      totalAmount: '$287.50',
      status: 'PAID',
      date: 'Jun 30, 2026'
    }
  ];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
            <DollarSign style={{ color: 'var(--status-emerald)' }} size={24} />
            Settlement & Footfall Billing
          </h2>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
            Monetization logs based on verified in-person check-ins and monthly subscription tier.
          </p>
        </div>

        <div style={{ display: 'flex', gap: '8px' }}>
          <span className="badge badge-emerald" style={{ padding: '6px 14px', fontSize: '0.8rem' }}>
            Active Subscription: Growth Partner
          </span>
        </div>
      </div>

      {/* Top 3 Billing Metric Cards */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))', gap: '16px' }}>
        
        <div className="glass-panel" style={{ padding: '22px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-muted)', fontSize: '0.85rem' }}>
            <span>Verified Arrivals (MTD)</span>
            <span style={{ color: '#06B6D4' }}>$0.75 / arrival</span>
          </div>
          <div style={{ fontSize: '1.9rem', fontWeight: 800, marginTop: '8px', color: 'var(--text-primary)' }}>
            77 <span style={{ fontSize: '0.85rem', color: 'var(--text-dim)', fontWeight: 400 }}>arrivals = ${billingSummary.arrivalSubtotal}</span>
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Pay-per-arrival only billed after `PROXIMITY_VERIFIED`
          </div>
        </div>

        <div className="glass-panel" style={{ padding: '22px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-muted)', fontSize: '0.85rem' }}>
            <span>Current Accrued Balance</span>
            <span style={{ color: 'var(--status-emerald)' }}>Auto-Pay On</span>
          </div>
          <div style={{ fontSize: '1.9rem', fontWeight: 800, marginTop: '8px', color: 'var(--status-emerald)' }}>
            ${billingSummary.totalDue}
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Includes $199.00 SaaS + $57.75 footfall traffic
          </div>
        </div>

        <div className="glass-panel" style={{ padding: '22px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-muted)', fontSize: '0.85rem' }}>
            <span>Payment Method</span>
            <span style={{ color: 'var(--brand-pink)' }}>Primary</span>
          </div>
          <div style={{ fontSize: '1.2rem', fontWeight: 700, marginTop: '12px', color: 'var(--text-primary)' }}>
            {billingSummary.paymentMethod}
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '6px' }}>
            Next billing run: September 01, 2026
          </div>
        </div>

      </div>

      {/* Invoices & Settlement History Table */}
      <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div>
            <h3 style={{ fontSize: '1.1rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Receipt size={18} style={{ color: 'var(--brand-purple)' }} />
              Itemized Settlement Statements & Tax Invoices
            </h3>
            <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
              Download official GST compliant invoices and check-in audit logs.
            </p>
          </div>
        </div>

        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
            <thead>
              <tr style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.1)', textAlign: 'left', color: 'var(--text-muted)' }}>
                <th style={{ padding: '10px 12px' }}>Invoice ID</th>
                <th style={{ padding: '10px 12px' }}>Billing Period</th>
                <th style={{ padding: '10px 12px' }}>Verified Arrivals</th>
                <th style={{ padding: '10px 12px' }}>Footfall Fee</th>
                <th style={{ padding: '10px 12px' }}>Platform Subscription</th>
                <th style={{ padding: '10px 12px' }}>Total Amount</th>
                <th style={{ padding: '10px 12px' }}>Status</th>
                <th style={{ padding: '10px 12px', textAlign: 'right' }}>Document</th>
              </tr>
            </thead>
            <tbody>
              {invoices.map(inv => (
                <tr key={inv.id} style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.04)' }}>
                  <td style={{ padding: '14px 12px', fontFamily: 'var(--font-mono)', color: '#C084FC' }}>
                    {inv.id}
                  </td>
                  <td style={{ padding: '14px 12px', color: 'var(--text-secondary)' }}>
                    {inv.period}
                  </td>
                  <td style={{ padding: '14px 12px', fontWeight: 600 }}>
                    {inv.arrivals} arrivals
                  </td>
                  <td style={{ padding: '14px 12px', color: '#CBD5E1' }}>
                    {inv.footfallCost}
                  </td>
                  <td style={{ padding: '14px 12px', color: '#CBD5E1' }}>
                    {inv.subscriptionCost}
                  </td>
                  <td style={{ padding: '14px 12px', fontWeight: 700, color: 'var(--status-emerald)' }}>
                    {inv.totalAmount}
                  </td>
                  <td style={{ padding: '14px 12px' }}>
                    <span className={`badge ${inv.status === 'PAID' ? 'badge-emerald' : 'badge-amber'}`}>
                      {inv.status === 'PAID' ? 'Paid' : 'Current Cycle'}
                    </span>
                  </td>
                  <td style={{ padding: '14px 12px', textAlign: 'right' }}>
                    <button
                      onClick={() => setSelectedInvoice(inv)}
                      className="btn-secondary"
                      style={{ padding: '5px 12px', fontSize: '0.75rem' }}
                    >
                      <Download size={13} />
                      View Invoice
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Invoice Modal Preview */}
      {selectedInvoice && (
        <div style={{
          position: 'fixed',
          inset: 0,
          background: 'rgba(0, 0, 0, 0.75)',
          backdropFilter: 'blur(10px)',
          zIndex: 9999,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          padding: '20px'
        }}>
          <div className="glass-panel" style={{
            width: '100%',
            maxWidth: '560px',
            background: '#0d0617',
            border: '1px solid rgba(255, 90, 121, 0.3)',
            borderRadius: 'var(--radius-lg)',
            padding: '28px',
            display: 'flex',
            flexDirection: 'column',
            gap: '20px',
            position: 'relative'
          }}>
            <button
              onClick={() => setSelectedInvoice(null)}
              style={{
                position: 'absolute',
                top: '18px',
                right: '18px',
                background: 'transparent',
                border: 'none',
                color: 'var(--text-muted)',
                cursor: 'pointer'
              }}
            >
              <X size={20} />
            </button>

            {/* Modal Header */}
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
              <div>
                <img src="/coople_logo.png" alt="Coople" style={{ height: '28px', marginBottom: '8px' }} />
                <h3 style={{ fontSize: '1.25rem', fontWeight: 800 }}>Official Tax Invoice</h3>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Coople Technologies Pvt Ltd • GSTIN32AAAC1234F1Z1</div>
              </div>
              <div style={{ textAlign: 'right' }}>
                <div style={{ fontSize: '0.95rem', fontWeight: 700, color: 'var(--brand-pink)' }}>{selectedInvoice.id}</div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Date: {selectedInvoice.date}</div>
              </div>
            </div>

            <div style={{ height: '1px', background: 'rgba(255, 255, 255, 0.1)' }} />

            {/* Billed To */}
            <div style={{ fontSize: '0.85rem' }}>
              <div style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>BILLED TO:</div>
              <div style={{ fontWeight: 700, color: '#fff', marginTop: '2px' }}>The Roastery & Artisan Lab (Beach Rd)</div>
              <div style={{ color: 'var(--text-secondary)' }}>Kozhikode Flagship, Kerala 673001</div>
              <div style={{ color: 'var(--text-dim)', fontSize: '0.75rem' }}>GSTIN: 32AABCR9912E1Z8</div>
            </div>

            {/* Itemized Table */}
            <div style={{
              background: 'rgba(255, 255, 255, 0.03)',
              borderRadius: 'var(--radius-sm)',
              padding: '12px',
              display: 'flex',
              flexDirection: 'column',
              gap: '10px',
              fontSize: '0.85rem'
            }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', paddingBottom: '6px', borderBottom: '1px solid rgba(255, 255, 255, 0.06)' }}>
                <span>Growth Partner Platform Subscription</span>
                <span>{selectedInvoice.subscriptionCost}</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', paddingBottom: '6px', borderBottom: '1px solid rgba(255, 255, 255, 0.06)' }}>
                <span>Verified Real-World Footfall ({selectedInvoice.arrivals} arrivals @ $0.75)</span>
                <span>{selectedInvoice.footfallCost}</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontWeight: 800, fontSize: '1rem', color: 'var(--status-emerald)', paddingTop: '4px' }}>
                <span>Total Amount Due</span>
                <span>{selectedInvoice.totalAmount}</span>
              </div>
            </div>

            {/* Download Action */}
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px' }}>
              <button onClick={() => setSelectedInvoice(null)} className="btn-secondary" style={{ fontSize: '0.85rem' }}>
                Close
              </button>
              <button onClick={() => alert(`Downloading official PDF for ${selectedInvoice.id}`)} className="btn-primary" style={{ fontSize: '0.85rem' }}>
                <Download size={15} />
                Download PDF Invoice
              </button>
            </div>
          </div>
        </div>
      )}

    </div>
  );
}
