// Khung HTTP client cho Web Admin (sẽ cài `axios` khi khởi tạo Vite ở Sprint 1).
const API_BASE_URL = import.meta?.env?.VITE_API_URL || 'http://localhost:8000/api/v1';

export async function apiRequest(path, options = {}) {
  const token = localStorage.getItem('cinemate_admin_token');
  const headers = {
    'Content-Type': 'application/json',
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
    ...options.headers,
  };

  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers,
  });

  if (!response.ok) {
    throw new Error(`API error: ${response.status}`);
  }
  return response.json();
}
