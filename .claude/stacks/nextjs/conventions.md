# Next.js Stack Conventions

## Overview

This file contains Next.js-specific conventions for projects using Next.js 14+ with App Router.

## Project Structure

```
src/
├── app/                    # App Router pages
│   ├── (auth)/            # Route groups
│   │   ├── login/
│   │   └── register/
│   ├── (dashboard)/
│   │   ├── layout.tsx
│   │   └── page.tsx
│   ├── api/               # API routes
│   │   └── users/
│   │       └── route.ts
│   ├── layout.tsx         # Root layout
│   ├── page.tsx           # Home page
│   └── error.tsx          # Error boundary
├── components/            # React components
│   ├── ui/               # shadcn/ui components
│   └── shared/           # Shared components
├── lib/                  # Utility functions
│   ├── utils.ts
│   └── db.ts
├── hooks/                # Custom React hooks
├── types/                # TypeScript types
└── styles/               # Global styles
```

## File Naming

- **Pages**: `page.tsx` (App Router convention)
- **Layouts**: `layout.tsx`
- **Loading states**: `loading.tsx`
- **Error boundaries**: `error.tsx`
- **Components**: PascalCase (`Button.tsx`, `UserCard.tsx`)
- **Utilities**: camelCase (`formatDate.ts`, `api.ts`)
- **API Routes**: `route.ts` in folders named with kebab-case

## Routing

### App Router (Next.js 14+)

```typescript
// app/page.tsx - Home page
export default function HomePage() {
  return <main>Home</main>
}

// app/blog/[slug]/page.tsx - Dynamic route
interface PageProps {
  params: { slug: string }
  searchParams: { [key: string]: string | string[] | undefined }
}

export default function BlogPost({ params, searchParams }: PageProps) {
  return <article>{params.slug}</article>
}

// app/dashboard/layout.tsx - Nested layout
export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <div className="dashboard">
      <Sidebar />
      <main>{children}</main>
    </div>
  )
}
```

### Route Groups

Use parentheses for organization without affecting URL:

```
app/
├── (marketing)/
│   ├── about/
│   └── pricing/
└── (shop)/
    ├── products/
    └── cart/
```

## Data Fetching

### Server Components (Default)

```typescript
// ✅ Preferred: Server Component with async/await
async function getUser(id: string) {
  const res = await fetch(`https://api.example.com/users/${id}`, {
    next: { revalidate: 3600 } // ISR: revalidate every hour
  })
  if (!res.ok) throw new Error('Failed to fetch')
  return res.json()
}

export default async function UserProfile({ params }: { params: { id: string } }) {
  const user = await getUser(params.id)

  return <div>{user.name}</div>
}
```

### Client Components

```typescript
'use client'

import { useState, useEffect } from 'react'

export default function Counter() {
  const [count, setCount] = useState(0)

  return (
    <button onClick={() => setCount(count + 1)}>
      Count: {count}
    </button>
  )
}
```

**When to use 'use client'**:
- Event listeners (onClick, onChange, etc.)
- State and lifecycle (useState, useEffect, etc.)
- Browser-only APIs (localStorage, window, etc.)
- Custom hooks that use the above

## API Routes

```typescript
// app/api/users/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { z } from 'zod'

const userSchema = z.object({
  name: z.string().min(1),
  email: z.string().email(),
})

export async function GET(request: NextRequest) {
  try {
    const users = await db.user.findMany()
    return NextResponse.json(users)
  } catch (error) {
    return NextResponse.json(
      { error: 'Internal Server Error' },
      { status: 500 }
    )
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()
    const validated = userSchema.parse(body)

    const user = await db.user.create({ data: validated })
    return NextResponse.json(user, { status: 201 })
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json(
        { error: 'Validation failed', details: error.errors },
        { status: 400 }
      )
    }
    return NextResponse.json(
      { error: 'Internal Server Error' },
      { status: 500 }
    )
  }
}

// Dynamic route: app/api/users/[id]/route.ts
export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  const user = await db.user.findUnique({ where: { id: params.id } })
  if (!user) {
    return NextResponse.json({ error: 'User not found' }, { status: 404 })
  }
  return NextResponse.json(user)
}
```

## Metadata & SEO

```typescript
// Static metadata
import type { Metadata } from 'next'

export const metadata: Metadata = {
  title: 'My Awesome Site',
  description: 'The best site ever',
  openGraph: {
    title: 'My Awesome Site',
    description: 'The best site ever',
    images: ['/og-image.jpg'],
  },
  twitter: {
    card: 'summary_large_image',
  },
}

// Dynamic metadata
export async function generateMetadata({ params }: PageProps): Promise<Metadata> {
  const product = await getProduct(params.id)

  return {
    title: product.name,
    description: product.description,
    openGraph: {
      images: [product.image],
    },
  }
}
```

## Image Optimization

```typescript
import Image from 'next/image'

// ✅ Always use next/image for optimization
export function ProductCard({ product }: { product: Product }) {
  return (
    <div>
      <Image
        src={product.image}
        alt={product.name}
        width={500}
        height={300}
        priority={false} // Set to true for above-the-fold images
        placeholder="blur"
        blurDataURL={product.blurDataURL}
      />
    </div>
  )
}
```

## Environment Variables

```bash
# .env.local (never commit this)
DATABASE_URL="postgresql://..."
NEXTAUTH_SECRET="..."
NEXTAUTH_URL="http://localhost:3000"

# Public variables (accessible in browser) - prefix with NEXT_PUBLIC_
NEXT_PUBLIC_API_URL="https://api.example.com"
NEXT_PUBLIC_GA_ID="G-XXXXXXXXXX"
```

```typescript
// Access in code
const dbUrl = process.env.DATABASE_URL // Server-side only
const apiUrl = process.env.NEXT_PUBLIC_API_URL // Available everywhere
```

## Server Actions

```typescript
// app/actions.ts
'use server'

import { revalidatePath } from 'next/cache'
import { redirect } from 'next/navigation'

export async function createPost(formData: FormData) {
  const title = formData.get('title') as string
  const content = formData.get('content') as string

  // Validate
  if (!title || !content) {
    return { error: 'Title and content are required' }
  }

  // Create post
  const post = await db.post.create({
    data: { title, content }
  })

  // Revalidate cache
  revalidatePath('/blog')

  // Redirect
  redirect(`/blog/${post.slug}`)
}

// Use in component
export default function CreatePostForm() {
  return (
    <form action={createPost}>
      <input name="title" required />
      <textarea name="content" required />
      <button type="submit">Create Post</button>
    </form>
  )
}
```

## Middleware

```typescript
// middleware.ts (root level)
import { NextResponse } from 'next/server'
import type { NextRequest } from 'next/server'

export function middleware(request: NextRequest) {
  // Authentication check
  const token = request.cookies.get('token')

  if (!token && request.nextUrl.pathname.startsWith('/dashboard')) {
    return NextResponse.redirect(new URL('/login', request.url))
  }

  // Add custom header
  const response = NextResponse.next()
  response.headers.set('x-custom-header', 'value')
  return response
}

export const config = {
  matcher: ['/dashboard/:path*', '/api/:path*'],
}
```

## Performance Optimization

### Code Splitting

```typescript
// Lazy load components
import dynamic from 'next/dynamic'

const HeavyComponent = dynamic(() => import('@/components/HeavyComponent'), {
  loading: () => <p>Loading...</p>,
  ssr: false, // Disable server-side rendering if needed
})
```

### Caching Strategies

```typescript
// Static Generation (default)
export default async function Page() {
  const data = await fetch('https://api.example.com/data')
  return <div>{/* render */}</div>
}

// Incremental Static Regeneration
async function getData() {
  const res = await fetch('https://api.example.com/data', {
    next: { revalidate: 3600 } // Revalidate every hour
  })
  return res.json()
}

// Force dynamic (no caching)
async function getDynamicData() {
  const res = await fetch('https://api.example.com/data', {
    cache: 'no-store'
  })
  return res.json()
}
```

## Error Handling

```typescript
// app/error.tsx - Client-side error boundary
'use client'

export default function Error({
  error,
  reset,
}: {
  error: Error & { digest?: string }
  reset: () => void
}) {
  return (
    <div>
      <h2>Something went wrong!</h2>
      <button onClick={() => reset()}>Try again</button>
    </div>
  )
}

// app/global-error.tsx - Root error boundary
'use client'

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string }
  reset: () => void
}) {
  return (
    <html>
      <body>
        <h2>Something went wrong!</h2>
        <button onClick={() => reset()}>Try again</button>
      </body>
    </html>
  )
}

// app/not-found.tsx - 404 page
export default function NotFound() {
  return (
    <div>
      <h2>Not Found</h2>
      <p>Could not find requested resource</p>
    </div>
  )
}
```

## Testing

```typescript
// components/__tests__/Button.test.tsx
import { render, screen } from '@testing-library/react'
import { Button } from '../Button'

describe('Button', () => {
  it('renders button text', () => {
    render(<Button>Click me</Button>)
    expect(screen.getByText('Click me')).toBeInTheDocument()
  })
})

// app/__tests__/page.test.tsx
import { render, screen } from '@testing-library/react'
import HomePage from '../page'

// Mock Next.js router
jest.mock('next/navigation', () => ({
  useRouter() {
    return {
      push: jest.fn(),
      pathname: '/',
    }
  },
}))

describe('HomePage', () => {
  it('renders the home page', () => {
    render(<HomePage />)
    expect(screen.getByRole('main')).toBeInTheDocument()
  })
})
```

## Deployment Checklist

- [ ] Environment variables configured in Vercel dashboard
- [ ] `next.config.js` optimized for production
- [ ] Images optimized and using next/image
- [ ] Lighthouse score > 90
- [ ] Core Web Vitals passing
- [ ] Error tracking configured (Sentry)
- [ ] Analytics configured (GA4, PostHog)
- [ ] Security headers configured
- [ ] robots.txt and sitemap.xml generated

## Common Patterns

### Layout with Authentication

```typescript
// app/dashboard/layout.tsx
import { redirect } from 'next/navigation'
import { getServerSession } from 'next-auth'

export default async function DashboardLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const session = await getServerSession()

  if (!session) {
    redirect('/login')
  }

  return (
    <div className="dashboard">
      <Sidebar user={session.user} />
      <main>{children}</main>
    </div>
  )
}
```

### Parallel Routes

```
app/
└── dashboard/
    ├── @analytics/
    │   └── page.tsx
    ├── @team/
    │   └── page.tsx
    └── layout.tsx
```

```typescript
// app/dashboard/layout.tsx
export default function DashboardLayout({
  children,
  analytics,
  team,
}: {
  children: React.ReactNode
  analytics: React.ReactNode
  team: React.ReactNode
}) {
  return (
    <>
      {children}
      <div className="grid grid-cols-2 gap-4">
        {analytics}
        {team}
      </div>
    </>
  )
}
```

## Resources

- [Next.js Documentation](https://nextjs.org/docs)
- [App Router Migration Guide](https://nextjs.org/docs/app/building-your-application/upgrading/app-router-migration)
- [Server Actions](https://nextjs.org/docs/app/building-your-application/data-fetching/server-actions-and-mutations)
