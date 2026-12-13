import { Navigate, Route, Routes } from 'react-router-dom';
import { useAuth } from './auth/AuthContext';
import AppLayout from './components/AppLayout';
import { EmptyState, Loading } from './components/ui';
import CandidatesPage from './pages/CandidatesPage';
import DashboardPage from './pages/DashboardPage';
import ElectionDetailPage from './pages/ElectionDetailPage';
import ElectionsPage from './pages/ElectionsPage';
import LoginPage from './pages/LoginPage';
import VoterListPage from './pages/VoterListPage';
import ComplaintsPage from './pages/ComplaintsPage';
import VoterDrawer from './pages/VoterDrawer';
import VotersPage from './pages/VotersPage';

function RequireAdmin({ children }) {
  const { user, loading } = useAuth();

  if (loading) return <Loading />;
  if (!user) return <Navigate to="/login" replace />;
  return children;
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route
        element={
          <RequireAdmin>
            <AppLayout />
          </RequireAdmin>
        }
      >
        <Route index element={<DashboardPage />} />
        <Route path="voters" element={<VotersPage />}>
          <Route path=":id" element={<VoterDrawer />} />
        </Route>
        <Route path="voter-list" element={<VoterListPage />} />
        <Route path="elections" element={<ElectionsPage />} />
        <Route path="elections/:id" element={<ElectionDetailPage />} />
        <Route path="candidates" element={<CandidatesPage />} />
        <Route path="complaints" element={<ComplaintsPage />} />
        <Route path="*" element={<EmptyState icon="explore_off" title="Page not found" />} />
      </Route>
    </Routes>
  );
}
