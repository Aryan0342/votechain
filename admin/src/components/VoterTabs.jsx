import { useLocation, useNavigate } from 'react-router-dom';
import { Segmented } from './ui';

/** Voters and the voter list are one subject: who may vote, and who has joined. */
export default function VoterTabs() {
  const navigate = useNavigate();
  const { pathname } = useLocation();
  return (
    <div style={{ marginBottom: 16 }}>
      <Segmented
        label="Voters"
        value={pathname.startsWith('/voter-list') ? '/voter-list' : '/voters'}
        onChange={navigate}
        options={[
          { value: '/voters', label: 'Registered voters', icon: 'group' },
          { value: '/voter-list', label: 'Voter list (allowed to register)', icon: 'fact_check' },
        ]}
      />
    </div>
  );
}
