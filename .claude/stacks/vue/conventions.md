# Vue.js Stack Conventions

## Overview

Conventions for Vue 3 projects using Composition API, TypeScript, and Vite.

## Project Structure

```
src/
├── assets/              # Static assets
├── components/          # Vue components
│   ├── ui/             # UI components
│   └── features/       # Feature components
├── composables/        # Composition API composables
│   ├── useAuth.ts
│   └── useFetch.ts
├── layouts/            # Layout components
│   └── DefaultLayout.vue
├── pages/              # Page components (or views/)
│   ├── HomePage.vue
│   └── AboutPage.vue
├── router/             # Vue Router
│   └── index.ts
├── stores/             # Pinia stores
│   └── userStore.ts
├── types/              # TypeScript types
│   └── index.ts
├── utils/              # Utilities
│   └── api.ts
├── App.vue             # Root component
└── main.ts             # Entry point
```

## Component Structure

```vue
<!-- components/UserCard.vue -->
<script setup lang="ts">
// 1. Imports
import { ref, computed } from 'vue'
import type { User } from '@/types'

// 2. Props
interface Props {
  user: User
  showEmail?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  showEmail: true
})

// 3. Emits
const emit = defineEmits<{
  edit: [id: string]
  delete: [id: string]
}>()

// 4. State
const isExpanded = ref(false)

// 5. Computed
const fullName = computed(() => {
  return `${props.user.firstName} ${props.user.lastName}`
})

// 6. Methods
function handleEdit() {
  emit('edit', props.user.id)
}
</script>

<template>
  <div class="user-card">
    <h3>{{ fullName }}</h3>
    <p v-if="showEmail">{{ user.email }}</p>
    <button @click="handleEdit">Edit</button>
  </div>
</template>

<style scoped>
.user-card {
  padding: 1rem;
  border: 1px solid #ccc;
  border-radius: 8px;
}
</style>
```

## Composables

```typescript
// composables/useFetch.ts
import { ref } from 'vue'

export function useFetch<T>(url: string) {
  const data = ref<T | null>(null)
  const error = ref<Error | null>(null)
  const loading = ref(false)

  async function fetchData() {
    loading.value = true
    error.value = null

    try {
      const response = await fetch(url)
      if (!response.ok) throw new Error('Failed to fetch')
      data.value = await response.json()
    } catch (e) {
      error.value = e as Error
    } finally {
      loading.value = false
    }
  }

  return { data, error, loading, fetchData }
}

// composables/useAuth.ts
import { computed } from 'vue'
import { useUserStore } from '@/stores/userStore'

export function useAuth() {
  const userStore = useUserStore()

  const isAuthenticated = computed(() => !!userStore.user)
  const user = computed(() => userStore.user)

  async function login(email: string, password: string) {
    await userStore.login(email, password)
  }

  function logout() {
    userStore.logout()
  }

  return {
    isAuthenticated,
    user,
    login,
    logout,
  }
}
```

## Pinia Stores

```typescript
// stores/userStore.ts
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { User } from '@/types'

export const useUserStore = defineStore('user', () => {
  // State
  const user = ref<User | null>(null)
  const token = ref<string | null>(null)

  // Getters
  const isAuthenticated = computed(() => !!user.value)
  const fullName = computed(() =>
    user.value ? `${user.value.firstName} ${user.value.lastName}` : ''
  )

  // Actions
  async function login(email: string, password: string) {
    const response = await fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    })

    const data = await response.json()
    user.value = data.user
    token.value = data.token
    localStorage.setItem('token', data.token)
  }

  function logout() {
    user.value = null
    token.value = null
    localStorage.removeItem('token')
  }

  return {
    user,
    token,
    isAuthenticated,
    fullName,
    login,
    logout,
  }
})
```

## Router

```typescript
// router/index.ts
import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '@/stores/userStore'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      name: 'home',
      component: () => import('@/pages/HomePage.vue'),
    },
    {
      path: '/about',
      name: 'about',
      component: () => import('@/pages/AboutPage.vue'),
    },
    {
      path: '/dashboard',
      name: 'dashboard',
      component: () => import('@/pages/DashboardPage.vue'),
      meta: { requiresAuth: true },
    },
  ],
})

// Navigation guard
router.beforeEach((to, from, next) => {
  const userStore = useUserStore()

  if (to.meta.requiresAuth && !userStore.isAuthenticated) {
    next({ name: 'login' })
  } else {
    next()
  }
})

export default router
```

## Forms (Vee-Validate + Zod)

```vue
<script setup lang="ts">
import { useForm } from 'vee-validate'
import { toTypedSchema } from '@vee-validate/zod'
import * as z from 'zod'

const schema = toTypedSchema(
  z.object({
    email: z.string().email('Invalid email'),
    password: z.string().min(8, 'Password must be at least 8 characters'),
  })
)

const { handleSubmit, errors, defineField } = useForm({
  validationSchema: schema,
})

const [email, emailAttrs] = defineField('email')
const [password, passwordAttrs] = defineField('password')

const onSubmit = handleSubmit((values) => {
  console.log('Form submitted:', values)
})
</script>

<template>
  <form @submit="onSubmit">
    <div>
      <input v-model="email" v-bind="emailAttrs" type="email" />
      <span v-if="errors.email">{{ errors.email }}</span>
    </div>

    <div>
      <input v-model="password" v-bind="passwordAttrs" type="password" />
      <span v-if="errors.password">{{ errors.password }}</span>
    </div>

    <button type="submit">Login</button>
  </form>
</template>
```

## Resources

- [Vue 3 Documentation](https://vuejs.org)
- [Pinia Documentation](https://pinia.vuejs.org)
- [Vue Router Documentation](https://router.vuejs.org)
- [VeeValidate Documentation](https://vee-validate.logaretm.com)
