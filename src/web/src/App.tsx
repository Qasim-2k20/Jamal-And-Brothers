import { useMemo, useState } from 'react';
import { Activity, ArrowDownToLine, ArrowUpRight, Boxes, ChevronDown, CircleHelp, ClipboardList, CreditCard, FileText, LayoutDashboard, Menu, MoreHorizontal, Package, Plus, Search, Settings, ShoppingBag, Truck, Users, X } from 'lucide-react';

type View = 'Overview' | 'Inventory' | 'Purchasing' | 'Sales';
type Product = { sku: string; name: string; category: string; batch: string; expiry: string; stock: number; reorder: number; unit: string; value: number; status: 'Healthy' | 'Low stock' | 'Expiring soon' };

const products: Product[] = [
  { sku: 'NB-0012', name: 'Nestlé Everyday Milk Powder 390g', category: 'Dairy', batch: 'NLP-2408-A', expiry: '18 Dec 2026', stock: 184, reorder: 60, unit: 'cartons', value: 294400, status: 'Healthy' },
  { sku: 'UB-0045', name: 'Unilever Lifebuoy Soap 4-pack', category: 'Personal care', batch: 'LB-2409-C', expiry: '02 Sep 2027', stock: 32, reorder: 50, unit: 'cases', value: 41600, status: 'Low stock' },
  { sku: 'CC-0031', name: 'Coca-Cola 1.5L PET', category: 'Beverages', batch: 'CC-2410-B', expiry: '14 Jan 2027', stock: 96, reorder: 40, unit: 'crates', value: 115200, status: 'Healthy' },
  { sku: 'PD-0028', name: 'P&G Ariel Detergent 1kg', category: 'Home care', batch: 'AR-2407-D', expiry: '30 Nov 2026', stock: 21, reorder: 35, unit: 'cartons', value: 88200, status: 'Expiring soon' },
  { sku: 'MC-0096', name: 'Mitchell’s Fruit Jam 450g', category: 'Grocery', batch: 'MJ-2411-A', expiry: '05 Mar 2027', stock: 145, reorder: 45, unit: 'cases', value: 188500, status: 'Healthy' },
  { sku: 'PD-0071', name: 'Pampers Baby-Dry Size 4', category: 'Personal care', batch: 'PB-2406-A', expiry: '22 Aug 2027', stock: 17, reorder: 25, unit: 'cartons', value: 127500, status: 'Low stock' },
];

const purchasing = [
  { ref: 'GRN-2026-0048', party: 'United Distributors', date: '29 Nov 2026', amount: 2485000, status: 'Received' },
  { ref: 'PO-2026-0136', party: 'Premier Agencies', date: '28 Nov 2026', amount: 876000, status: 'Awaiting goods' },
  { ref: 'GRN-2026-0047', party: 'Al-Fatah Trading Co.', date: '27 Nov 2026', amount: 542300, status: 'Received' },
];
const sales = [
  { ref: 'INV-2026-0924', party: 'City Mart — Gulberg', date: '29 Nov 2026', amount: 184500, status: 'Unpaid' },
  { ref: 'INV-2026-0923', party: 'Fresh Basket Superstore', date: '29 Nov 2026', amount: 328750, status: 'Paid' },
  { ref: 'INV-2026-0922', party: 'Al-Madina General Store', date: '28 Nov 2026', amount: 96500, status: 'Part paid' },
];
const money = (amount: number) => new Intl.NumberFormat('en-PK', { style: 'currency', currency: 'PKR', maximumFractionDigits: 0 }).format(amount);

function App() {
  const [view, setView] = useState<View>('Overview');
  const [query, setQuery] = useState('');
  const [mobileOpen, setMobileOpen] = useState(false);
  const [notice, setNotice] = useState('');
  const [modal, setModal] = useState<'product' | 'purchase' | 'sale' | null>(null);

  const filteredProducts = useMemo(() => products.filter((p) => `${p.sku} ${p.name} ${p.category} ${p.batch}`.toLowerCase().includes(query.toLowerCase())), [query]);
  const showNotice = (message: string) => { setNotice(message); window.setTimeout(() => setNotice(''), 3200); };
  const nav = [
    { label: 'Overview' as const, icon: LayoutDashboard },
    { label: 'Inventory' as const, icon: Package },
    { label: 'Purchasing' as const, icon: ShoppingBag },
    { label: 'Sales' as const, icon: CreditCard },
  ];

  return <div className="app-shell">
    <aside className={`sidebar ${mobileOpen ? 'sidebar-open' : ''}`}>
      <div className="brand"><div className="brand-mark">JB</div><div><strong>jamal & brothers</strong><span>Distribution ERP</span></div><button className="mobile-close icon-button" onClick={() => setMobileOpen(false)} aria-label="Close menu"><X size={18}/></button></div>
      <div className="company-switch"><div className="company-avatar">JB</div><div><strong>Jamal & Brothers</strong><span>Main Branch · Lahore</span></div><ChevronDown size={16}/></div>
      <div className="nav-caption">WORKSPACE</div>
      <nav>{nav.map(({label, icon: Icon}) => <button key={label} className={`nav-item ${view === label ? 'active' : ''}`} onClick={() => {setView(label); setMobileOpen(false);}}><Icon size={18}/><span>{label}</span>{label === 'Inventory' && <span className="nav-count">3</span>}</button>)}</nav>
      <div className="nav-caption section-caption">MANAGEMENT</div>
      <button className="nav-item" onClick={() => showNotice('Customer and supplier directory is coming in the next module.')}><Users size={18}/><span>Customers & suppliers</span></button>
      <button className="nav-item" onClick={() => showNotice('Route and vehicle operations are planned for a future release.')}><Truck size={18}/><span>Routes & vehicles</span></button>
      <button className="nav-item" onClick={() => showNotice('Accounting reports will be connected to the accounting API.')}><FileText size={18}/><span>Accounting</span></button>
      <div className="sidebar-bottom"><button className="nav-item" onClick={() => showNotice('Settings will be available to authorized administrators.')}><Settings size={18}/><span>Settings</span></button><button className="help-card" onClick={() => showNotice('Contact your system administrator for help.')}><span className="help-icon"><CircleHelp size={17}/></span><span><strong>Need a hand?</strong><small>Visit the help centre</small></span><ArrowUpRight size={15}/></button><div className="user-profile"><div className="user-avatar">QK</div><div><strong>Qasim Khan</strong><span>Administrator</span></div><MoreHorizontal size={19}/></div></div>
    </aside>
    {mobileOpen && <button className="backdrop" onClick={() => setMobileOpen(false)} aria-label="Close menu"/>}
    <main className="main-area">
      <header className="topbar"><button className="mobile-menu icon-button" onClick={() => setMobileOpen(true)} aria-label="Open menu"><Menu size={20}/></button><div className="breadcrumb">Workspace <span>/</span> <strong>{view}</strong></div><div className="top-actions"><label className="search-box"><Search size={16}/><input aria-label="Search inventory" placeholder="Search products, invoices..." value={query} onChange={(e) => setQuery(e.target.value)}/><kbd>⌘ K</kbd></label><button className="icon-button" onClick={() => showNotice('You’re all caught up.')} aria-label="Activity"><Activity size={18}/></button><button className="top-user">QK</button></div></header>
      <div className="page-content">
        <section className="page-heading"><div><div className="eyebrow">SATURDAY, 29 NOVEMBER 2026 <span className="live-dot"/> LIVE</div><h1>{view === 'Overview' ? 'Good morning, Qasim' : view}</h1><p>{view === 'Overview' ? 'Here’s what’s happening with your distribution business today.' : `Manage ${view.toLowerCase()} activity across your Lahore branch.`}</p></div><div className="heading-actions"><button className="button button-secondary" onClick={() => showNotice('Report export will be available when connected to live data.')}><ArrowDownToLine size={16}/> Export</button><button className="button button-primary" onClick={() => setModal(view === 'Purchasing' ? 'purchase' : view === 'Sales' ? 'sale' : 'product')}><Plus size={17}/> {view === 'Purchasing' ? 'New purchase' : view === 'Sales' ? 'New invoice' : 'Add product'}</button></div></section>
        <section className="metrics-grid">
          <Metric label="Sales this month" value={money(12485000)} change="12.8%" icon={<ArrowUpRight size={17}/>} detail="vs. last month" tone="green"/>
          <Metric label="Outstanding receivables" value={money(3284500)} detail="Across 38 customers" icon={<CreditCard size={17}/>} tone="amber"/>
          <Metric label="Inventory value" value={money(18720000)} change="6.4%" icon={<Boxes size={17}/>} detail="Weighted average" tone="blue"/>
          <Metric label="Open purchase orders" value="12" detail="3 due this week" icon={<ClipboardList size={17}/>} tone="purple"/>
        </section>
        <div className="content-grid"><section className="panel inventory-panel"><div className="panel-heading"><div><div className="panel-title">{view === 'Purchasing' ? 'Recent purchases' : view === 'Sales' ? 'Recent sales invoices' : 'Inventory snapshot'}</div><div className="panel-subtitle">{view === 'Purchasing' ? 'Latest supplier receipts and orders' : view === 'Sales' ? 'Latest customer invoices' : 'Batch and expiry status across your warehouse'}</div></div><button className="text-button" onClick={() => setView(view === 'Sales' ? 'Sales' : view === 'Purchasing' ? 'Purchasing' : 'Inventory')}>View all <ArrowUpRight size={14}/></button></div>
          {view === 'Purchasing' ? <DocumentTable rows={purchasing}/> : view === 'Sales' ? <DocumentTable rows={sales}/> : <InventoryTable rows={filteredProducts.slice(0, 5)}/>}
        </section><aside className="right-column"><section className="panel alert-panel"><div className="panel-heading compact"><div><div className="panel-title">Needs attention</div><div className="panel-subtitle">A few things to look at</div></div><span className="alert-count">3</span></div><div className="alert-row"><span className="alert-symbol expiring">!</span><div><strong>Expiring stock</strong><span>2 batches expire within 30 days</span></div><button onClick={() => setView('Inventory')} aria-label="View expiring stock"><ArrowUpRight size={15}/></button></div><div className="alert-row"><span className="alert-symbol low"><Package size={14}/></span><div><strong>Low stock items</strong><span>3 products below reorder level</span></div><button onClick={() => setView('Inventory')} aria-label="View low stock"><ArrowUpRight size={15}/></button></div><div className="alert-row"><span className="alert-symbol due"><CreditCard size={14}/></span><div><strong>Overdue invoices</strong><span>5 customers have overdue balances</span></div><button onClick={() => setView('Sales')} aria-label="View overdue invoices"><ArrowUpRight size={15}/></button></div></section><section className="panel quick-panel"><div className="panel-title">Quick actions</div><div className="quick-actions"><QuickAction icon={<Plus size={17}/>} label="New sale" onClick={() => setModal('sale')}/><QuickAction icon={<ArrowDownToLine size={17}/>} label="Receive stock" onClick={() => setModal('purchase')}/><QuickAction icon={<Users size={17}/>} label="Add customer" onClick={() => showNotice('Customer setup is coming in the next module.')}/><QuickAction icon={<FileText size={17}/>} label="Record expense" onClick={() => showNotice('Expense entry will be available in the accounting module.')}/></div></section><section className="tip-card"><div className="tip-top"><span>GOOD TO KNOW</span><MoreHorizontal size={17}/></div><strong>Follow FEFO for fresher stock</strong><p>Pick batches with the earliest expiry date first to reduce write-offs and keep products moving.</p><button onClick={() => showNotice('FEFO selection will be enforced during dispatch posting.')}>Learn about FEFO <ArrowUpRight size={14}/></button></section></aside></div>
        <footer className="footer"><span>© 2026 Jamal & Brothers Distribution</span><span><i/> All systems operational</span><span>PKR · Pakistan</span></footer>
      </div>
    </main>
    {notice && <div className="toast" role="status">{notice}</div>}
    {modal && <div className="modal-backdrop" onClick={() => setModal(null)}><div className="modal" onClick={(e) => e.stopPropagation()}><button className="modal-close icon-button" onClick={() => setModal(null)} aria-label="Close"><X size={18}/></button><div className="modal-icon"><Plus size={20}/></div><h2>{modal === 'sale' ? 'Create sales invoice' : modal === 'purchase' ? 'Receive a purchase' : 'Add a product'}</h2><p>This starter UI is using sample data. Connect the API before creating production records.</p><label>{modal === 'sale' ? 'Customer' : modal === 'purchase' ? 'Supplier' : 'Product name'}<input placeholder={modal === 'sale' ? 'Search customers...' : modal === 'purchase' ? 'Search suppliers...' : 'Enter product name'} /></label><label>{modal === 'product' ? 'SKU' : 'Reference'}<input placeholder={modal === 'product' ? 'e.g. FMCG-001' : 'Optional reference'} /></label><div className="modal-actions"><button className="button button-secondary" onClick={() => setModal(null)}>Cancel</button><button className="button button-primary" onClick={() => {setModal(null); showNotice('Demo only — no records were saved.');}}>Continue</button></div></div></div>}
  </div>;
}

function Metric({label, value, detail, change, icon, tone}: {label:string; value:string; detail:string; change?:string; icon:React.ReactNode; tone:string}) { return <article className="metric-card"><div className={`metric-icon ${tone}`}>{icon}</div><div className="metric-label">{label}</div><div className="metric-value">{value}</div><div className="metric-foot">{change && <span className="metric-change">↗ {change}</span>}<span>{detail}</span></div></article>; }
function InventoryTable({rows}: {rows:Product[]}) { return <div className="table-wrap"><table><thead><tr><th>PRODUCT</th><th>BATCH / EXPIRY</th><th>ON HAND</th><th>STOCK VALUE</th><th>STATUS</th></tr></thead><tbody>{rows.map((p) => <tr key={p.sku}><td><div className="product-cell"><div className="product-thumb">{p.name.split(' ').slice(0,2).map((w) => w[0]).join('')}</div><div><strong>{p.name}</strong><span>{p.sku} · {p.category}</span></div></div></td><td><div className="batch-cell"><strong>{p.batch}</strong><span>Exp. {p.expiry}</span></div></td><td><strong>{p.stock}</strong><span className="unit-label"> {p.unit}</span></td><td className="value-cell">{money(p.value)}</td><td><span className={`status-pill ${p.status.toLowerCase().replace(' ', '-')}`}><i/>{p.status}</span></td></tr>)}</tbody></table>{rows.length === 0 && <div className="empty-state">No matching products found.</div>}</div>; }
function DocumentTable({rows}: {rows:typeof purchasing}) { return <div className="table-wrap"><table><thead><tr><th>REFERENCE</th><th>SUPPLIER / CUSTOMER</th><th>DATE</th><th>AMOUNT</th><th>STATUS</th></tr></thead><tbody>{rows.map((r) => <tr key={r.ref}><td><strong>{r.ref}</strong></td><td>{r.party}</td><td>{r.date}</td><td className="value-cell">{money(r.amount)}</td><td><span className={`status-pill ${r.status.toLowerCase().replaceAll(' ', '-')}`}><i/>{r.status}</span></td></tr>)}</tbody></table></div>; }
function QuickAction({icon,label,onClick}: {icon:React.ReactNode;label:string;onClick:()=>void}) { return <button className="quick-action" onClick={onClick}><span>{icon}</span>{label}</button>; }

export default App;
