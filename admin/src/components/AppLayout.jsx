import { useEffect, useState } from 'react';
import { NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthContext';
import RelayerAlert from './RelayerAlert';
import { Avatar, BrandMark, Button, Icon, IconButton } from './ui';

const NAV_ITEMS = [
  { to: '/', label: 'Dashboard', icon: 'dashboard', end: true },
  { to: '/voters', label: 'Voters', icon: 'group', also: ['/voter-list'] },
  { to: '/elections', label: 'Elections', icon: 'how_to_vote' },
  { to: '/candidates', label: 'Candidates', icon: 'person_search' },
  { to: '/complaints', label: 'Concerns', icon: 'support_agent' },
];

function roleLabel(role = '') {
  return role === 'super_admin' ? 'Super admin' : 'Administrator';
}

export default function AppLayout() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [navOpen, setNavOpen] = useState(false);

  // Close the mobile navigation after every route change.
  useEffect(() => setNavOpen(false), [location.pathname]);

  const section = NAV_ITEMS.slice()
    .reverse()
    .find((item) =>
      item.end
        ? location.pathname === item.to
        : [item.to, ...(item.also || [])].some((path) => location.pathname.startsWith(path)),
    );

  return (
    <div className={`app-shell${navOpen ? ' nav-open' : ''}`}>
      <aside className="sidebar" aria-label="Sidebar">
        <div className="brand">
          <span className="brand-tile">
            <BrandMark />
          </span>
          <div>
            <div className="brand-name">VoteChain</div>
            <div className="brand-sub">Admin Portal</div>
          </div>
          <IconButton icon="close" label="Close navigation" className="sidebar-close" onClick={() => setNavOpen(false)} />
        </div>

        <nav className="nav" aria-label="Main">
          {NAV_ITEMS.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              className={({ isActive }) =>
                isActive || (item.also || []).some((path) => location.pathname.startsWith(path)) ? 'active' : undefined
              }
            >
              <Icon name={item.icon} />
              {item.label}
            </NavLink>
          ))}
        </nav>

        <div className="sidebar-footer">
          <Button icon="add" block onClick={() => navigate('/elections/new')}>
            Create election
          </Button>
        </div>
      </aside>

      <div className="sidebar-scrim" onClick={() => setNavOpen(false)} aria-hidden="true" />

      <div className="main-column">
        <header className="topbar">
          <IconButton icon="menu" label="Open navigation" className="menu-btn" onClick={() => setNavOpen(true)} />
          <div className="topbar-context">
            <span className="text-secondary">VoteChain Admin</span>
            {section && (
              <>
                <Icon name="chevron_right" />
                <strong>{section.label}</strong>
              </>
            )}
          </div>
          <div className="spacer" />
          <div className="topbar-user">
            <div className="topbar-user-text">
              <strong className="truncate">Admin</strong>
              <span>{roleLabel(user.role)}</span>
            </div>
            <Avatar name="Admin" size={36} tone="primary" />
          </div>
          <span className="topbar-divider" aria-hidden="true" />
          <Button variant="ghost" size="sm" icon="logout" onClick={() => logout()} className="signout-btn">
            <span className="signout-label">Sign out</span>
          </Button>
        </header>

        <main className="main">
          <div className="main-inner">
            <RelayerAlert />
            <Outlet />
          </div>
        </main>
      </div>
    </div>
  );
}
