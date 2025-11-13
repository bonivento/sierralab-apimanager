<template>
  <div class="home">
    <nav class="navbar">
      <div class="container">
        <h1>SierraLab API Manager</h1>
        <div class="nav-links">
          <router-link to="/forms">Forms</router-link>
          <router-link to="/dashboards">Dashboards</router-link>
          <router-link to="/api-config">API Config</router-link>
          <router-link to="/quality">Data Quality</router-link>
          <button @click="handleLogout" class="btn btn-secondary">Logout</button>
        </div>
      </div>
    </nav>

    <div class="container">
      <div class="welcome-section">
        <h2>Welcome to API Manager</h2>
        <p>Create dynamic forms, generate APIs, and manage your data with quality controls and dashboards.</p>
      </div>

      <div class="grid grid-cols-3 gap-6">
        <div class="card">
          <h3>Forms</h3>
          <p>Create and manage dynamic forms</p>
          <router-link to="/forms" class="btn btn-primary">Go to Forms</router-link>
        </div>

        <div class="card">
          <h3>Dashboards</h3>
          <p>Visualize your data with custom dashboards</p>
          <router-link to="/dashboards" class="btn btn-primary">Go to Dashboards</router-link>
        </div>

        <div class="card">
          <h3>API Configuration</h3>
          <p>Configure auto-generated APIs</p>
          <router-link to="/api-config" class="btn btn-primary">Configure APIs</router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/store/auth'

const router = useRouter()
const authStore = useAuthStore()

const handleLogout = async () => {
  await authStore.logout()
  router.push('/login')
}
</script>

<style scoped>
.navbar {
  background: white;
  box-shadow: 0 1px 3px rgba(0,0,0,0.1);
  padding: 1rem 0;
  margin-bottom: 2rem;
}

.container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1rem;
}

.navbar .container {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.nav-links {
  display: flex;
  gap: 1rem;
  align-items: center;
}

.nav-links a {
  text-decoration: none;
  color: #2563eb;
  padding: 0.5rem 1rem;
}

.nav-links a:hover {
  background: #f3f4f6;
  border-radius: 0.375rem;
}

.welcome-section {
  text-align: center;
  margin: 3rem 0;
}

.welcome-section h2 {
  font-size: 2rem;
  margin-bottom: 1rem;
}

.card {
  text-align: center;
}

.card h3 {
  margin-bottom: 0.5rem;
  font-size: 1.5rem;
}

.card p {
  margin-bottom: 1rem;
  color: #6b7280;
}

.card .btn {
  width: 100%;
}
</style>
