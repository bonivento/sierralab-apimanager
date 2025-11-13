import axios from 'axios'
import { fetchAuthSession } from 'aws-amplify/auth'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || '/api/v1',
  headers: {
    'Content-Type': 'application/json'
  }
})

// Request interceptor to add auth token
api.interceptors.request.use(
  async (config) => {
    try {
      const session = await fetchAuthSession()
      const token = session.tokens?.idToken?.toString()

      if (token) {
        config.headers.Authorization = `Bearer ${token}`
      }
    } catch (error) {
      console.error('Error getting auth token:', error)
    }

    return config
  },
  (error) => {
    return Promise.reject(error)
  }
)

// Response interceptor for error handling
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Redirect to login if unauthorized
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

// Forms API
export const formsApi = {
  getAll: () => api.get('/forms'),
  getById: (id) => api.get(`/forms/${id}`),
  create: (data) => api.post('/forms', data),
  update: (id, data) => api.put(`/forms/${id}`, data),
  delete: (id) => api.delete(`/forms/${id}`),
  submit: (id, data) => api.post(`/forms/${id}/submit`, data)
}

// Data API
export const dataApi = {
  getFormData: (formId) => api.get(`/data/${formId}`),
  export: (formId, format) => api.post(`/data/${formId}/export`, { format })
}

// Dashboard API
export const dashboardsApi = {
  getAll: () => api.get('/dashboards'),
  getById: (id) => api.get(`/dashboards/${id}`),
  create: (data) => api.post('/dashboards', data),
  update: (id, data) => api.put(`/dashboards/${id}`, data),
  delete: (id) => api.delete(`/dashboards/${id}`)
}

// Data Quality API
export const dataQualityApi = {
  getRules: () => api.get('/data-quality/rules'),
  createRule: (data) => api.post('/data-quality/rules', data),
  checkQuality: (data) => api.post('/data-quality/check', data)
}

// API Configuration API
export const apiConfigApi = {
  getAll: () => api.get('/api-config'),
  create: (data) => api.post('/api-config', data)
}

export default api
