/**
 * Mock Auth Store for Local Development
 *
 * This version doesn't require AWS Cognito and uses localStorage for authentication.
 * To use this in local development:
 * 1. Rename this file to auth.js (backup the original first)
 * 2. Or import this directly in main.js
 */

import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useAuthStore = defineStore('auth', () => {
  const user = ref(null)
  const loading = ref(false)
  const error = ref(null)

  const isAuthenticated = computed(() => !!user.value)

  async function checkAuth() {
    const savedUser = localStorage.getItem('local_user')
    if (savedUser) {
      try {
        user.value = JSON.parse(savedUser)
        return true
      } catch (err) {
        localStorage.removeItem('local_user')
        return false
      }
    }
    return false
  }

  async function login(username, password) {
    try {
      loading.value = true
      error.value = null

      // Mock login - accepts any credentials in local mode
      // For more security in local dev, you could check specific credentials here
      if (!username || !password) {
        throw new Error('Username and password are required')
      }

      const mockUser = {
        username: username,
        email: username,
        id: 'local-user-' + Date.now(),
        attributes: {
          email: username,
          name: username.split('@')[0] || 'Local Developer',
          'custom:tenant_id': 'tenant-local',
          'custom:role': 'admin'
        }
      }

      user.value = mockUser
      localStorage.setItem('local_user', JSON.stringify(mockUser))

      console.log('✅ Mock login successful:', username)
      return true
    } catch (err) {
      error.value = err.message
      console.error('❌ Mock login failed:', err.message)
      throw err
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    try {
      loading.value = true
      user.value = null
      localStorage.removeItem('local_user')
      console.log('✅ Mock logout successful')
    } catch (err) {
      error.value = err.message
      console.error('❌ Mock logout failed:', err.message)
      throw err
    } finally {
      loading.value = false
    }
  }

  return {
    user,
    loading,
    error,
    isAuthenticated,
    checkAuth,
    login,
    logout
  }
})
