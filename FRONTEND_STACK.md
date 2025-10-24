# 🎨 FRONTEND STACK - UAILOOP

> Stack recomendada para o Frontend Web e Mobile
> Projeto Separado do Backend (repositório independente)
> Data: Outubro 2025

---

## 📑 ÍNDICE

1. [Visão Geral](#visão-geral)
2. [Stack Recomendada - Web](#stack-web)
3. [Stack Recomendada - Mobile](#stack-mobile)
4. [Estrutura do Projeto Frontend](#estrutura-projeto)
5. [Integração com Backend](#integração-backend)
6. [Deploy e CI/CD](#deploy)
7. [Performance e Otimização](#performance)
8. [Localização Brasileira](#localizacao)

---

## 🎯 VISÃO GERAL {#visão-geral}

### Arquitetura Frontend

```
┌─────────────────────────────────────────────────────────────┐
│                FRONTEND (Repositório Separado)               │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌────────────────────┐       ┌──────────────────────────┐ │
│  │   WEB APP (SPA)    │       │  MOBILE APP (Futuro)     │ │
│  │                    │       │                          │ │
│  │  React + TS        │       │  React Native + TS       │ │
│  │  Vite              │       │  Expo                    │ │
│  │  TailwindCSS       │       │  NativeWind              │ │
│  │  React Query       │       │  React Query             │ │
│  │  Zustand           │       │  Zustand                 │ │
│  │  React Hook Form   │       │  React Hook Form         │ │
│  │  Zod               │       │  Zod                     │ │
│  │                    │       │                          │ │
│  │  Deploy: Vercel    │       │  Deploy: Expo EAS        │ │
│  └────────────────────┘       └──────────────────────────┘ │
│                                                              │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       │ HTTPS REST API (JSON)
                       │ Authorization: Bearer {JWT}
                       │
                       ▼
              ┌─────────────────┐
              │  BACKEND API    │
              │  FastAPI        │
              │  /api/v1/*      │
              └─────────────────┘
```

### Princípios

- ✅ **SPA (Single Page Application)**: Navegação sem reload
- ✅ **TypeScript**: Type safety em todo o código
- ✅ **Component-Based**: Componentização reutilizável
- ✅ **State Management**: Gerenciamento de estado global
- ✅ **API Integration**: Comunicação REST com backend
- ✅ **Responsivo**: Mobile-first design
- ✅ **PWA**: Progressive Web App (offline-first)
- ✅ **i18n**: Internacionalização (PT-BR prioritário)

---

## 🚀 STACK RECOMENDADA - WEB {#stack-web}

### Opção 1: React + Vite (Recomendado)

```json
{
  "name": "uailoop-frontend",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview",
    "lint": "eslint . --ext ts,tsx --report-unused-disable-directives --max-warnings 0"
  },
  "dependencies": {
    // Core
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "react-router-dom": "^6.26.2",

    // State Management
    "zustand": "^4.5.5",                    // State global (simples e rápido)

    // Data Fetching & Cache
    "@tanstack/react-query": "^5.56.2",    // Server state + cache
    "axios": "^1.7.7",                      // HTTP client

    // Forms & Validation
    "react-hook-form": "^7.53.0",          // Forms performáticos
    "zod": "^3.23.8",                       // Schema validation
    "@hookform/resolvers": "^3.9.0",       // Integração Zod + RHF

    // UI & Styling
    "tailwindcss": "^3.4.12",              // Utility-first CSS
    "@headlessui/react": "^2.1.8",         // Unstyled components
    "lucide-react": "^0.446.0",            // Icons
    "clsx": "^2.1.1",                      // Conditional classes
    "tailwind-merge": "^2.5.2",            // Merge Tailwind classes

    // Maps & Geolocation
    "leaflet": "^1.9.4",                   // Maps (alternativa ao Google Maps)
    "react-leaflet": "^4.2.1",

    // Date & Time
    "date-fns": "^4.1.0",                  // Date manipulation
    "date-fns-tz": "^3.2.0",               // Timezone (America/Sao_Paulo)

    // i18n
    "react-i18next": "^15.0.2",            // Internacionalização
    "i18next": "^23.15.1",

    // Utils
    "clsx": "^2.1.1",                      // Conditional classnames
    "react-hot-toast": "^2.4.1"            // Notifications
  },
  "devDependencies": {
    "@types/react": "^18.3.9",
    "@types/react-dom": "^18.3.0",
    "@types/leaflet": "^1.9.12",
    "@vitejs/plugin-react": "^4.3.2",
    "typescript": "^5.6.2",
    "vite": "^5.4.8",
    "eslint": "^9.11.1",
    "prettier": "^3.3.3",
    "tailwindcss": "^3.4.12",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.4.47"
  }
}
```

### Por Que React + Vite?

✅ **Performance:**
- Vite: Build ultra-rápido (HMR em ~50ms)
- React 18: Concurrent rendering, Suspense

✅ **Ecossistema:**
- Maior comunidade
- Mais libs disponíveis
- Melhor suporte

✅ **Type Safety:**
- TypeScript first-class
- Types para todas as libs

✅ **Developer Experience:**
- Hot Module Replacement instantâneo
- Error overlay claro
- DevTools poderoso

---

### Opção 2: Svelte + SvelteKit (Alternativa)

```json
{
  "dependencies": {
    "svelte": "^4.2.19",
    "@sveltejs/kit": "^2.5.28",
    "sveltekit-superforms": "^2.19.1",   // Forms
    "zod": "^3.23.8"                      // Validation
  }
}
```

**Vantagens:**
- Código mais simples
- Bundle menor (~30% menor que React)
- Performance melhor em benchmarks

**Desvantagens:**
- Ecossistema menor
- Menos desenvolvedores disponíveis no mercado

---

## 📱 STACK RECOMENDADA - MOBILE {#stack-mobile}

### React Native + Expo (Recomendado)

```json
{
  "name": "uailoop-mobile",
  "version": "1.0.0",
  "main": "expo-router/entry",
  "dependencies": {
    // Core
    "expo": "^51.0.32",
    "react": "18.3.1",
    "react-native": "0.75.3",

    // Navigation
    "expo-router": "^3.5.23",              // File-based routing

    // State & Data
    "zustand": "^4.5.5",
    "@tanstack/react-query": "^5.56.2",
    "axios": "^1.7.7",

    // Forms
    "react-hook-form": "^7.53.0",
    "zod": "^3.23.8",

    // UI
    "nativewind": "^4.1.10",               // TailwindCSS for RN
    "react-native-reanimated": "^3.15.3",  // Animations

    // Maps & Location
    "expo-location": "^17.0.1",            // GPS
    "react-native-maps": "1.18.0",         // Maps

    // Push Notifications
    "expo-notifications": "^0.28.16",

    // Camera & Media
    "expo-image-picker": "^15.0.7",
    "expo-camera": "^15.0.16"
  }
}
```

---

## 📁 ESTRUTURA DO PROJETO FRONTEND {#estrutura-projeto}

```
uailoop-frontend/
├── public/                          # Arquivos estáticos
│   ├── logo.svg
│   ├── favicon.ico
│   └── manifest.json
│
├── src/
│   ├── app/                         # Pages (React Router ou App Router)
│   │   ├── (auth)/
│   │   │   ├── login/
│   │   │   │   └── page.tsx
│   │   │   └── register/
│   │   │       └── page.tsx
│   │   │
│   │   ├── (customer)/              # Área do cliente
│   │   │   ├── dashboard/
│   │   │   ├── subscriptions/
│   │   │   └── profile/
│   │   │
│   │   ├── (seller)/                # Área do vendedor
│   │   │   ├── dashboard/
│   │   │   ├── products/
│   │   │   ├── customers/
│   │   │   └── analytics/
│   │   │
│   │   └── (public)/                # Área pública
│   │       ├── home/
│   │       ├── explore/
│   │       └── about/
│   │
│   ├── components/                  # Componentes reutilizáveis
│   │   ├── ui/                      # Base components
│   │   │   ├── Button.tsx
│   │   │   ├── Input.tsx
│   │   │   ├── Modal.tsx
│   │   │   └── Card.tsx
│   │   │
│   │   ├── forms/                   # Form components
│   │   │   ├── LoginForm.tsx
│   │   │   ├── RegisterForm.tsx
│   │   │   └── ProductForm.tsx
│   │   │
│   │   ├── maps/                    # Map components
│   │   │   ├── SellerMap.tsx
│   │   │   └── LocationPicker.tsx
│   │   │
│   │   └── layout/                  # Layout components
│   │       ├── Header.tsx
│   │       ├── Footer.tsx
│   │       └── Sidebar.tsx
│   │
│   ├── features/                    # Feature-based organization
│   │   ├── auth/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   ├── services/
│   │   │   └── types/
│   │   │
│   │   ├── sellers/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   ├── services/
│   │   │   └── types/
│   │   │
│   │   └── subscriptions/
│   │       ├── components/
│   │       ├── hooks/
│   │       ├── services/
│   │       └── types/
│   │
│   ├── services/                    # API integration
│   │   ├── api.ts                   # Axios instance
│   │   ├── auth.service.ts
│   │   ├── sellers.service.ts
│   │   ├── customers.service.ts
│   │   ├── products.service.ts
│   │   └── subscriptions.service.ts
│   │
│   ├── stores/                      # Zustand stores
│   │   ├── auth.store.ts
│   │   ├── cart.store.ts
│   │   └── filters.store.ts
│   │
│   ├── hooks/                       # Custom hooks
│   │   ├── useAuth.ts
│   │   ├── useGeolocation.ts
│   │   ├── useNearbyLellers.ts
│   │   └── useDebounce.ts
│   │
│   ├── lib/                         # Utilities
│   │   ├── utils.ts
│   │   ├── cn.ts                    # classnames helper
│   │   ├── formatters.ts            # BR formatters
│   │   └── validators.ts            # Zod schemas
│   │
│   ├── types/                       # TypeScript types
│   │   ├── api.types.ts
│   │   ├── seller.types.ts
│   │   ├── customer.types.ts
│   │   └── subscription.types.ts
│   │
│   ├── config/                      # Configuration
│   │   ├── env.ts                   # Environment variables
│   │   ├── constants.ts
│   │   └── routes.ts
│   │
│   └── main.tsx                     # Entry point
│
├── .env.example                     # Environment template
├── .env.local                       # Local environment (gitignored)
├── vite.config.ts
├── tsconfig.json
├── tailwind.config.js
├── package.json
└── README.md
```

---

## 🔗 INTEGRAÇÃO COM BACKEND {#integração-backend}

### Configuração do Axios

```typescript
// src/services/api.ts

import axios, { AxiosInstance, AxiosError } from 'axios'
import { useAuthStore } from '@/stores/auth.store'

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000'

// Criar instância do Axios
export const api: AxiosInstance = axios.create({
  baseURL: `${API_BASE_URL}/api/v1`,
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Request Interceptor - Adiciona JWT token
api.interceptors.request.use(
  (config) => {
    const token = useAuthStore.getState().accessToken

    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }

    return config
  },
  (error) => Promise.reject(error)
)

// Response Interceptor - Refresh token automaticamente
api.interceptors.response.use(
  (response) => response,
  async (error: AxiosError) => {
    const originalRequest = error.config

    // Se 401 e não é rota de login
    if (error.response?.status === 401 && !originalRequest?.url?.includes('/auth/login')) {
      try {
        const refreshToken = useAuthStore.getState().refreshToken

        // Tentar refresh
        const response = await axios.post(`${API_BASE_URL}/api/v1/auth/refresh`, {
          refresh_token: refreshToken
        })

        const { access_token } = response.data

        // Atualizar token no store
        useAuthStore.getState().setAccessToken(access_token)

        // Retry request original
        if (originalRequest) {
          originalRequest.headers.Authorization = `Bearer ${access_token}`
          return axios(originalRequest)
        }
      } catch (refreshError) {
        // Refresh falhou, fazer logout
        useAuthStore.getState().logout()
        window.location.href = '/login'
      }
    }

    return Promise.reject(error)
  }
)
```

### Services - Exemplo

```typescript
// src/services/sellers.service.ts

import { api } from './api'
import type { Seller, NearbyLellersParams } from '@/types/seller.types'

export const sellersService = {
  /**
   * Busca vendedores próximos
   */
  async getNearby(params: NearbyLellersParams): Promise<Seller[]> {
    const { data } = await api.get('/sellers/nearby', { params })
    return data.sellers
  },

  /**
   * Busca vendedor por ID
   */
  async getById(id: string): Promise<Seller> {
    const { data } = await api.get(`/sellers/${id}`)
    return data
  },

  /**
   * Cria novo vendedor
   */
  async create(seller: Partial<Seller>): Promise<Seller> {
    const { data } = await api.post('/sellers', seller)
    return data
  },

  /**
   * Atualiza vendedor
   */
  async update(id: string, updates: Partial<Seller>): Promise<Seller> {
    const { data } = await api.patch(`/sellers/${id}`, updates)
    return data
  }
}
```

### React Query - Cache & Fetching

```typescript
// src/features/sellers/hooks/useNearbyLellers.ts

import { useQuery } from '@tanstack/react-query'
import { sellersService } from '@/services/sellers.service'
import type { NearbyLellersParams } from '@/types/seller.types'

export function useNearbyLellers(params: NearbyLellersParams) {
  return useQuery({
    queryKey: ['sellers', 'nearby', params],
    queryFn: () => sellersService.getNearby(params),
    staleTime: 5 * 60 * 1000, // 5 minutos (mesmo TTL do backend)
    gcTime: 10 * 60 * 1000,   // 10 minutos no cache
    enabled: !!params.lat && !!params.lng, // Só busca se tiver coordenadas
  })
}

// Uso no componente
function NearbyLellersMap() {
  const [location, setLocation] = useState<{lat: number, lng: number}>()

  const { data: sellers, isLoading, error } = useNearbyLellers({
    lat: location?.lat,
    lng: location?.lng,
    radius: 10
  })

  if (isLoading) return <Spinner />
  if (error) return <ErrorMessage error={error} />

  return <SellerMap sellers={sellers} />
}
```

---

## 🚀 DEPLOY E CI/CD {#deploy}

### Opção 1: Vercel (Recomendado para MVP)

```yaml
# vercel.json
{
  "buildCommand": "npm run build",
  "outputDirectory": "dist",
  "framework": "vite",
  "env": {
    "VITE_API_URL": "@api-url-production"
  },
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        {
          "key": "X-Frame-Options",
          "value": "DENY"
        },
        {
          "key": "X-Content-Type-Options",
          "value": "nosniff"
        }
      ]
    }
  ]
}
```

**Deploy:**
```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
vercel --prod
```

**Vantagens:**
- ✅ Deploy automático no git push
- ✅ Preview deployments (branches)
- ✅ Edge caching global
- ✅ Free tier generoso (100GB bandwidth)
- ✅ SSL automático

---

### Opção 2: Netlify (Alternativa)

```toml
# netlify.toml
[build]
  command = "npm run build"
  publish = "dist"

[build.environment]
  VITE_API_URL = "https://api.uailoop.com.br"

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200  # SPA redirect

[[headers]]
  for = "/*"
  [headers.values]
    X-Frame-Options = "DENY"
    X-Content-Type-Options = "nosniff"
```

---

### GitHub Actions - CI/CD

```yaml
# .github/workflows/frontend-deploy.yml

name: Frontend Deploy

on:
  push:
    branches: [main]
    paths:
      - 'frontend/**'

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
          cache-dependency-path: frontend/package-lock.json

      - name: Install dependencies
        run: npm ci
        working-directory: ./frontend

      - name: Lint
        run: npm run lint
        working-directory: ./frontend

      - name: Type check
        run: npm run type-check
        working-directory: ./frontend

      - name: Build
        run: npm run build
        working-directory: ./frontend
        env:
          VITE_API_URL: ${{ secrets.API_URL }}

      - name: Deploy to Vercel
        uses: amondnet/vercel-action@v25
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
          vercel-args: '--prod'
          working-directory: ./frontend
```

---

## ⚡ PERFORMANCE E OTIMIZAÇÃO {#performance}

### Code Splitting

```typescript
// Lazy loading de rotas
import { lazy, Suspense } from 'react'

const SellerDashboard = lazy(() => import('@/app/(seller)/dashboard/page'))
const CustomerDashboard = lazy(() => import('@/app/(customer)/dashboard/page'))

function App() {
  return (
    <Suspense fallback={<LoadingSpinner />}>
      <Routes>
        <Route path="/seller/*" element={<SellerDashboard />} />
        <Route path="/customer/*" element={<CustomerDashboard />} />
      </Routes>
    </Suspense>
  )
}
```

### Image Optimization

```typescript
// Usar next/image ou componente otimizado
<img
  src={seller.logo_url}
  srcSet={`
    ${seller.logo_url}?w=300 300w,
    ${seller.logo_url}?w=600 600w,
    ${seller.logo_url}?w=1200 1200w
  `}
  sizes="(max-width: 768px) 300px, 600px"
  loading="lazy"
  alt={seller.business_name}
/>
```

### Bundle Size

```bash
# Analisar bundle
npm run build
npx vite-bundle-visualizer

# Target: < 200KB initial bundle (gzipped)
```

---

## 🇧🇷 LOCALIZAÇÃO BRASILEIRA {#localizacao}

### Formatadores

```typescript
// src/lib/formatters.ts

export const formatters = {
  /**
   * Formata CPF: 12345678901 → 123.456.789-01
   */
  cpf: (value: string) => {
    return value
      .replace(/\D/g, '')
      .replace(/(\d{3})(\d)/, '$1.$2')
      .replace(/(\d{3})(\d)/, '$1.$2')
      .replace(/(\d{3})(\d{1,2})$/, '$1-$2')
  },

  /**
   * Formata CNPJ: 12345678000190 → 12.345.678/0001-90
   * Suporta alfanumérico (2026+)
   */
  cnpj: (value: string) => {
    const clean = value.replace(/[^A-Z0-9]/gi, '').toUpperCase()
    return clean
      .replace(/^(\w{2})(\w)/, '$1.$2')
      .replace(/^(\w{2})\.(\w{3})(\w)/, '$1.$2.$3')
      .replace(/\.(\w{3})(\w)/, '.$1/$2')
      .replace(/(\w{4})(\w)/, '$1-$2')
  },

  /**
   * Formata moeda: 4590 (centavos) → R$ 45,90
   */
  currency: (cents: number) => {
    const reais = cents / 100
    return new Intl.NumberFormat('pt-BR', {
      style: 'currency',
      currency: 'BRL'
    }).format(reais)
  },

  /**
   * Formata CEP: 30110000 → 30110-000
   */
  cep: (value: string) => {
    return value
      .replace(/\D/g, '')
      .replace(/^(\d{5})(\d)/, '$1-$2')
  },

  /**
   * Formata telefone: 31987654321 → (31) 98765-4321
   */
  phone: (value: string) => {
    const digits = value.replace(/\D/g, '')
    if (digits.length === 11) {
      return digits.replace(/^(\d{2})(\d{5})(\d{4})$/, '($1) $2-$3')
    }
    if (digits.length === 10) {
      return digits.replace(/^(\d{2})(\d{4})(\d{4})$/, '($1) $2-$3')
    }
    return value
  },

  /**
   * Formata data: 2025-10-24 → 24/10/2025
   */
  date: (date: string | Date) => {
    return new Intl.DateTimeFormat('pt-BR').format(new Date(date))
  },

  /**
   * Formata data/hora com timezone brasileiro
   */
  datetime: (date: string | Date) => {
    return new Intl.DateTimeFormat('pt-BR', {
      dateStyle: 'short',
      timeStyle: 'short',
      timeZone: 'America/Sao_Paulo'
    }).format(new Date(date))
  }
}
```

### Uso nos Componentes

```typescript
import { formatters } from '@/lib/formatters'

function SellerCard({ seller }: { seller: Seller }) {
  return (
    <div>
      <h3>{seller.business_name}</h3>
      <p>CNPJ: {formatters.cnpj(seller.business_document)}</p>
      <p>Telefone: {formatters.phone(seller.phone)}</p>
      <p>CEP: {formatters.cep(seller.address.cep)}</p>
    </div>
  )
}
```

---

## 📚 REFERÊNCIAS

- **React**: https://react.dev/
- **Vite**: https://vitejs.dev/
- **TailwindCSS**: https://tailwindcss.com/
- **React Query**: https://tanstack.com/query/latest
- **Zustand**: https://zustand-demo.pmnd.rs/
- **React Hook Form**: https://react-hook-form.com/
- **Zod**: https://zod.dev/
- **Vercel**: https://vercel.com/docs
- **React Native**: https://reactnative.dev/
- **Expo**: https://docs.expo.dev/

---

**Última atualização**: Outubro 2025
**Versão**: 1.0.0
