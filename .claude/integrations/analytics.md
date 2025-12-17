# Analytics Integration Guide

Setup analytics tracking for your application using Google Analytics 4 or PostHog.

## Google Analytics 4 (GA4)

### Installation

```bash
npm install react-ga4
# or
npm install @next/third-parties
```

### Next.js Setup

```typescript
// app/layout.tsx
import { GoogleAnalytics } from '@next/third-parties/google'

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body>
        {children}
        <GoogleAnalytics gaId={process.env.NEXT_PUBLIC_GA_ID!} />
      </body>
    </html>
  )
}
```

### React SPA Setup

```typescript
// lib/analytics.ts
import ReactGA from 'react-ga4'

export function initGA() {
  ReactGA.initialize(import.meta.env.VITE_GA_ID)
}

export function logPageView() {
  ReactGA.send({ hitType: 'pageview', page: window.location.pathname })
}

export function logEvent(category: string, action: string, label?: string) {
  ReactGA.event({
    category,
    action,
    label,
  })
}

// main.tsx
import { initGA } from './lib/analytics'

initGA()
```

### Track Page Views

```typescript
// app/layout.tsx or _app.tsx
'use client'

import { usePathname, useSearchParams } from 'next/navigation'
import { useEffect } from 'react'

export function Analytics() {
  const pathname = usePathname()
  const searchParams = useSearchParams()

  useEffect(() => {
    if (pathname) {
      window.gtag('config', process.env.NEXT_PUBLIC_GA_ID, {
        page_path: pathname + searchParams.toString(),
      })
    }
  }, [pathname, searchParams])

  return null
}
```

### Track Events

```typescript
// lib/analytics.ts
export const trackEvent = (
  action: string,
  category: string,
  label?: string,
  value?: number
) => {
  window.gtag('event', action, {
    event_category: category,
    event_label: label,
    value: value,
  })
}

// Usage in components
import { trackEvent } from '@/lib/analytics'

function ProductCard({ product }: { product: Product }) {
  const handleAddToCart = () => {
    trackEvent('add_to_cart', 'ecommerce', product.name, product.price)
    // ... add to cart logic
  }

  return (
    <button onClick={handleAddToCart}>Add to Cart</button>
  )
}
```

### Common Events to Track

```typescript
// E-commerce events
trackEvent('purchase', 'ecommerce', orderId, orderTotal)
trackEvent('add_to_cart', 'ecommerce', productName, price)
trackEvent('begin_checkout', 'ecommerce')

// User engagement
trackEvent('signup', 'user', 'email')
trackEvent('login', 'user')
trackEvent('search', 'engagement', searchTerm)
trackEvent('click', 'navigation', buttonName)

// Content interaction
trackEvent('video_play', 'content', videoTitle)
trackEvent('file_download', 'content', fileName)
trackEvent('share', 'social', platform)
```

## PostHog (Alternative - Open Source)

### Installation

```bash
npm install posthog-js
```

### Setup

```typescript
// lib/posthog.ts
import posthog from 'posthog-js'

export function initPostHog() {
  if (typeof window !== 'undefined') {
    posthog.init(process.env.NEXT_PUBLIC_POSTHOG_KEY!, {
      api_host: process.env.NEXT_PUBLIC_POSTHOG_HOST || 'https://app.posthog.com',
      loaded: (posthog) => {
        if (process.env.NODE_ENV === 'development') posthog.debug()
      },
    })
  }
}

// Track page views
export function trackPageView() {
  posthog.capture('$pageview')
}

// Track events
export function trackEvent(eventName: string, properties?: Record<string, any>) {
  posthog.capture(eventName, properties)
}

// Identify user
export function identifyUser(userId: string, traits?: Record<string, any>) {
  posthog.identify(userId, traits)
}
```

### Usage

```typescript
// app/layout.tsx
'use client'

import { useEffect } from 'react'
import { usePathname } from 'next/navigation'
import { initPostHog, trackPageView } from '@/lib/posthog'

export function PostHogProvider() {
  const pathname = usePathname()

  useEffect(() => {
    initPostHog()
  }, [])

  useEffect(() => {
    if (pathname) {
      trackPageView()
    }
  }, [pathname])

  return null
}
```

## Environment Variables

```bash
# .env.local
NEXT_PUBLIC_GA_ID="G-XXXXXXXXXX"
NEXT_PUBLIC_POSTHOG_KEY="phc_xxxxxxxxxxxxx"
NEXT_PUBLIC_POSTHOG_HOST="https://app.posthog.com"
```

## Privacy & GDPR Compliance

```typescript
// lib/analytics.ts
export function getUserConsent(): boolean {
  return localStorage.getItem('analytics-consent') === 'true'
}

export function setUserConsent(consent: boolean) {
  localStorage.setItem('analytics-consent', consent.toString())

  if (consent) {
    initGA()
  } else {
    // Disable analytics
    window.gtag('consent', 'update', {
      analytics_storage: 'denied',
    })
  }
}

// CookieConsent component
export function CookieConsent() {
  const [showBanner, setShowBanner] = useState(true)

  const handleAccept = () => {
    setUserConsent(true)
    setShowBanner(false)
  }

  const handleDecline = () => {
    setUserConsent(false)
    setShowBanner(false)
  }

  if (!showBanner) return null

  return (
    <div className="cookie-banner">
      <p>We use cookies to improve your experience.</p>
      <button onClick={handleAccept}>Accept</button>
      <button onClick={handleDecline}>Decline</button>
    </div>
  )
}
```

## Testing

```typescript
// Disable analytics in development
if (process.env.NODE_ENV === 'production') {
  initGA()
}

// Debug mode
if (process.env.NODE_ENV === 'development') {
  window.gtag = (...args) => console.log('GA Event:', args)
}
```

---

**Resources**:
- [GA4 Documentation](https://developers.google.com/analytics/devguides/collection/ga4)
- [PostHog Documentation](https://posthog.com/docs)
