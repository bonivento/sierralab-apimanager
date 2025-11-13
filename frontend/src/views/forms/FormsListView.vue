<template>
  <div class="forms-list">
    <nav class="navbar">
      <div class="container">
        <h1>SierraLab API Manager</h1>
        <router-link to="/" class="btn btn-secondary">Back to Home</router-link>
      </div>
    </nav>

    <div class="container">
      <div class="page-header">
        <h2>Forms</h2>
        <router-link to="/forms/new" class="btn btn-primary">Create New Form</router-link>
      </div>

      <div class="forms-grid">
        <div v-for="form in forms" :key="form.id" class="card">
          <h3>{{ form.name }}</h3>
          <p>{{ form.description }}</p>
          <div class="card-actions">
            <router-link :to="`/forms/${form.id}`" class="btn btn-primary">View</router-link>
            <router-link :to="`/data/${form.id}`" class="btn btn-secondary">Data</router-link>
          </div>
        </div>

        <div v-if="forms.length === 0" class="empty-state">
          <p>No forms yet. Create your first form to get started!</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { formsApi } from '@/services/api'

const forms = ref([])

onMounted(async () => {
  try {
    const response = await formsApi.getAll()
    forms.value = response.data.forms || []
  } catch (error) {
    console.error('Error loading forms:', error)
  }
})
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

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
}

.forms-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 1.5rem;
}

.card h3 {
  margin-bottom: 0.5rem;
}

.card p {
  color: #6b7280;
  margin-bottom: 1rem;
}

.card-actions {
  display: flex;
  gap: 0.5rem;
}

.card-actions .btn {
  flex: 1;
}

.empty-state {
  grid-column: 1 / -1;
  text-align: center;
  padding: 3rem;
  color: #6b7280;
}
</style>
