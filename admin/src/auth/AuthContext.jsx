import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { onUnauthorized, tokenStore } from '../api/client';
import { authApi } from '../api/endpoints';

const ADMIN_ROLES = ['admin', 'super_admin'];

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(Boolean(tokenStore.get()));
  const [notice, setNotice] = useState('');

  const logout = useCallback((message = '') => {
    tokenStore.clear();
    setUser(null);
    setNotice(message);
  }, []);

  useEffect(() => {
    onUnauthorized(() => logout('Your session expired. Please sign in again.'));
  }, [logout]);

  useEffect(() => {
    if (!tokenStore.get()) return;

    authApi
      .me()
      .then(({ user: me }) => {
        if (ADMIN_ROLES.includes(me.role)) {
          setUser(me);
        } else {
          logout();
        }
      })
      .catch(() => logout())
      .finally(() => setLoading(false));
  }, [logout]);

  const login = useCallback(async (email, password) => {
    const { user: loggedIn, token } = await authApi.login(email, password);

    if (!ADMIN_ROLES.includes(loggedIn.role)) {
      throw new Error('This account does not have admin access.');
    }

    tokenStore.set(token);
    setNotice('');
    setUser(loggedIn);
  }, []);

  return (
    <AuthContext.Provider value={{ user, loading, notice, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
