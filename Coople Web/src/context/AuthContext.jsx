import React, { createContext, useContext, useState, useEffect } from 'react';

export const AuthContext = createContext(null);

// Demo user accounts database
export const DEMO_ACCOUNTS = {
  admin: {
    email: 'admin@coople.com',
    password: 'admin123',
    name: 'Sarah Jenkins',
    role: 'SUPER_ADMIN',
    roleTitle: 'Platform Super Admin',
    venueId: null,
    venueName: 'Coople Global Network'
  },
  manager: {
    email: 'manager@roastery.com',
    password: 'partner123',
    name: 'Arun Nair',
    role: 'VENUE_MANAGER',
    roleTitle: 'Venue General Manager',
    venueId: 'ven_cafe_koz_014',
    venueName: 'The Roastery & Artisan Lab'
  },
  staff: {
    email: 'staff@roastery.com',
    password: 'staff123',
    name: 'Kavya Pillai',
    role: 'FLOOR_STAFF',
    roleTitle: 'Floor Lead / Staff',
    venueId: 'ven_cafe_koz_014',
    venueName: 'The Roastery & Artisan Lab'
  }
};

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    try {
      const stored = localStorage.getItem('coople_auth_user');
      return stored ? JSON.parse(stored) : null;
    } catch (e) {
      return null;
    }
  });

  const [authError, setAuthError] = useState(null);

  const login = (email, password) => {
    setAuthError(null);
    const cleanEmail = email.trim().toLowerCase();
    
    // Find matching demo account
    const matchedAccount = Object.values(DEMO_ACCOUNTS).find(
      acc => acc.email.toLowerCase() === cleanEmail && acc.password === password
    );

    if (matchedAccount) {
      const userData = {
        email: matchedAccount.email,
        name: matchedAccount.name,
        role: matchedAccount.role,
        roleTitle: matchedAccount.roleTitle,
        venueId: matchedAccount.venueId,
        venueName: matchedAccount.venueName,
        token: `jwt_mock_${Date.now()}`
      };
      setUser(userData);
      localStorage.setItem('coople_auth_user', JSON.stringify(userData));
      return { success: true };
    } else {
      const errorMsg = 'Invalid username or password. Try one of the quick demo accounts below.';
      setAuthError(errorMsg);
      return { success: false, error: errorMsg };
    }
  };

  const demoLogin = (accountKey) => {
    const matched = DEMO_ACCOUNTS[accountKey];
    if (matched) {
      const userData = {
        email: matched.email,
        name: matched.name,
        role: matched.role,
        roleTitle: matched.roleTitle,
        venueId: matched.venueId,
        venueName: matched.venueName,
        token: `jwt_mock_${Date.now()}`
      };
      setUser(userData);
      localStorage.setItem('coople_auth_user', JSON.stringify(userData));
      setAuthError(null);
    }
  };

  const logout = () => {
    setUser(null);
    localStorage.removeItem('coople_auth_user');
    setAuthError(null);
  };

  return (
    <AuthContext.Provider value={{ user, login, demoLogin, logout, authError, setAuthError }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
