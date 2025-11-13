import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { signIn, signOut, getCurrentUser, fetchAuthSession } from 'aws-amplify/auth'

export const useAuthStore = defineStore('auth', () => {
  const user = ref(null)
  const loading = ref(false)
  const error = ref(null)

  const isAuthenticated = computed(() => !!user.value)

  async function checkAuth() {
    try {
      loading.value = true
      const currentUser = await getCurrentUser()
      const session = await fetchAuthSession()

      user.value = {
        ...currentUser,
        attributes: currentUser.signInUserSession?.idToken?.payload || {},
        tokens: session.tokens
      }

      return true
    } catch (err) {
      user.value = null
      return false
    } finally {
      loading.value = false
    }
  }

  async function login(username, password) {
    try {
      loading.value = true
      error.value = null

      const { isSignedIn, nextStep } = await signIn({ username, password })

      if (isSignedIn) {
        await checkAuth()
        return true
      }

      return false
    } catch (err) {
      error.value = err.message
      throw err
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    try {
      loading.value = true
      await signOut()
      user.value = null
    } catch (err) {
      error.value = err.message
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
