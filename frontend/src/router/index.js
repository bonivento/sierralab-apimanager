import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/store/auth'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      name: 'home',
      component: () => import('@/views/HomeView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/login',
      name: 'login',
      component: () => import('@/views/auth/LoginView.vue'),
      meta: { requiresAuth: false }
    },
    {
      path: '/callback',
      name: 'callback',
      component: () => import('@/views/auth/CallbackView.vue'),
      meta: { requiresAuth: false }
    },
    {
      path: '/forms',
      name: 'forms',
      component: () => import('@/views/forms/FormsListView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/forms/new',
      name: 'forms-new',
      component: () => import('@/views/forms/FormBuilderView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/forms/:id',
      name: 'forms-detail',
      component: () => import('@/views/forms/FormDetailView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/data/:formId',
      name: 'data-view',
      component: () => import('@/views/data/DataSpreadsheetView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/dashboards',
      name: 'dashboards',
      component: () => import('@/views/dashboards/DashboardsListView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/dashboards/:id',
      name: 'dashboard-detail',
      component: () => import('@/views/dashboards/DashboardView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/api-config',
      name: 'api-config',
      component: () => import('@/views/api/ApiConfigView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/quality',
      name: 'data-quality',
      component: () => import('@/views/quality/DataQualityView.vue'),
      meta: { requiresAuth: true }
    }
  ]
})

// Navigation guard
router.beforeEach(async (to, from, next) => {
  const authStore = useAuthStore()

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    next({ name: 'login' })
  } else if (to.name === 'login' && authStore.isAuthenticated) {
    next({ name: 'home' })
  } else {
    next()
  }
})

export default router
