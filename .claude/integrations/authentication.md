# Authentication Integration Guide

Complete setup guides for Auth.js (NextAuth) and Clerk.

## Auth.js (NextAuth.js) - Open Source

### Installation

```bash
npm install next-auth@beta @auth/prisma-adapter
npm install @prisma/client
```

### Basic Setup (Next.js 14 App Router)

```typescript
// auth.ts
import NextAuth from 'next-auth'
import { PrismaAdapter } from '@auth/prisma-adapter'
import Google from 'next-auth/providers/google'
import Credentials from 'next-auth/providers/credentials'
import { prisma } from '@/lib/prisma'
import bcrypt from 'bcrypt'

export const { handlers, auth, signIn, signOut } = NextAuth({
  adapter: PrismaAdapter(prisma),
  providers: [
    Google({
      clientId: process.env.GOOGLE_CLIENT_ID,
      clientSecret: process.env.GOOGLE_CLIENT_SECRET,
    }),
    Credentials({
      credentials: {
        email: { label: 'Email', type: 'email' },
        password: { label: 'Password', type: 'password' },
      },
      authorize: async (credentials) => {
        const user = await prisma.user.findUnique({
          where: { email: credentials.email as string },
        })

        if (!user) return null

        const passwordMatch = await bcrypt.compare(
          credentials.password as string,
          user.password
        )

        if (!passwordMatch) return null

        return {
          id: user.id,
          email: user.email,
          name: user.name,
        }
      },
    }),
  ],
  callbacks: {
    async session({ session, token }) {
      if (token) {
        session.user.id = token.sub!
      }
      return session
    },
  },
  pages: {
    signIn: '/login',
    error: '/error',
  },
})
```

### API Route

```typescript
// app/api/auth/[...nextauth]/route.ts
import { handlers } from '@/auth'

export const { GET, POST } = handlers
```

### Protecting Pages

```typescript
// app/dashboard/page.tsx
import { auth } from '@/auth'
import { redirect } from 'next/navigation'

export default async function DashboardPage() {
  const session = await auth()

  if (!session) {
    redirect('/login')
  }

  return (
    <div>
      <h1>Welcome, {session.user?.name}</h1>
    </div>
  )
}
```

### Middleware Protection

```typescript
// middleware.ts
import { auth } from '@/auth'
import { NextResponse } from 'next/server'

export default auth((req) => {
  const isAuthenticated = !!req.auth

  if (!isAuthenticated && req.nextUrl.pathname.startsWith('/dashboard')) {
    return NextResponse.redirect(new URL('/login', req.url))
  }

  return NextResponse.next()
})

export const config = {
  matcher: ['/dashboard/:path*', '/api/protected/:path*'],
}
```

### Client Components

```typescript
'use client'

import { signIn, signOut } from 'next-auth/react'

export function LoginButton() {
  return <button onClick={() => signIn()}>Sign In</button>
}

export function LogoutButton() {
  return <button onClick={() => signOut()}>Sign Out</button>
}
```

### Prisma Schema

```prisma
model User {
  id            String    @id @default(cuid())
  name          String?
  email         String?   @unique
  emailVerified DateTime?
  image         String?
  password      String?   // For credentials provider
  accounts      Account[]
  sessions      Session[]
  createdAt     DateTime  @default(now())
  updatedAt     DateTime  @updatedAt
}

model Account {
  id                String  @id @default(cuid())
  userId            String
  type              String
  provider          String
  providerAccountId String
  refresh_token     String? @db.Text
  access_token      String? @db.Text
  expires_at        Int?
  token_type        String?
  scope             String?
  id_token          String? @db.Text
  session_state     String?

  user User @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([provider, providerAccountId])
}

model Session {
  id           String   @id @default(cuid())
  sessionToken String   @unique
  userId       String
  expires      DateTime
  user         User     @relation(fields: [userId], references: [id], onDelete: Cascade)
}

model VerificationToken {
  identifier String
  token      String   @unique
  expires    DateTime

  @@unique([identifier, token])
}
```

## Clerk - Managed Authentication

### Installation

```bash
npm install @clerk/nextjs
```

### Setup

```typescript
// middleware.ts
import { authMiddleware } from '@clerk/nextjs'

export default authMiddleware({
  publicRoutes: ['/', '/about', '/api/public(.*)'],
})

export const config = {
  matcher: ['/((?!.+\\.[\\w]+$|_next).*)', '/', '/(api|trpc)(.*)'],
}
```

### Layout Wrapper

```typescript
// app/layout.tsx
import { ClerkProvider } from '@clerk/nextjs'

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <ClerkProvider>
      <html lang="en">
        <body>{children}</body>
      </html>
    </ClerkProvider>
  )
}
```

### Client Components

```typescript
'use client'

import {
  UserButton,
  SignInButton,
  SignUpButton,
  SignOutButton,
  useUser,
} from '@clerk/nextjs'

export function AuthButtons() {
  const { isSignedIn, user } = useUser()

  if (!isSignedIn) {
    return (
      <>
        <SignInButton mode="modal">
          <button>Sign In</button>
        </SignInButton>
        <SignUpButton mode="modal">
          <button>Sign Up</button>
        </SignUpButton>
      </>
    )
  }

  return (
    <div>
      <span>Welcome, {user.firstName}!</span>
      <UserButton afterSignOutUrl="/" />
    </div>
  )
}
```

### Server Components

```typescript
// app/dashboard/page.tsx
import { auth, currentUser } from '@clerk/nextjs'
import { redirect } from 'next/navigation'

export default async function DashboardPage() {
  const { userId } = auth()

  if (!userId) {
    redirect('/sign-in')
  }

  const user = await currentUser()

  return (
    <div>
      <h1>Welcome, {user?.firstName}</h1>
      <p>Email: {user?.emailAddresses[0]?.emailAddress}</p>
    </div>
  )
}
```

### Protect API Routes

```typescript
// app/api/protected/route.ts
import { auth } from '@clerk/nextjs'
import { NextResponse } from 'next/server'

export async function GET() {
  const { userId } = auth()

  if (!userId) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  return NextResponse.json({ userId })
}
```

## Environment Variables

```bash
# Auth.js
NEXTAUTH_SECRET="your-secret-key-here"
NEXTAUTH_URL="http://localhost:3000"

# Google OAuth
GOOGLE_CLIENT_ID="your-google-client-id"
GOOGLE_CLIENT_SECRET="your-google-client-secret"

# Clerk
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY="pk_test_xxxxx"
CLERK_SECRET_KEY="sk_test_xxxxx"
NEXT_PUBLIC_CLERK_SIGN_IN_URL="/sign-in"
NEXT_PUBLIC_CLERK_SIGN_UP_URL="/sign-up"
NEXT_PUBLIC_CLERK_AFTER_SIGN_IN_URL="/dashboard"
NEXT_PUBLIC_CLERK_AFTER_SIGN_UP_URL="/dashboard"
```

## Comparison: Auth.js vs Clerk

| Feature | Auth.js | Clerk |
|---------|---------|-------|
| **Cost** | Free | Free tier, then paid |
| **Setup Complexity** | Medium | Easy |
| **Customization** | Full control | Limited |
| **UI Components** | DIY | Pre-built |
| **User Management** | Database required | Built-in dashboard |
| **Email Verification** | Manual setup | Built-in |
| **Magic Links** | Manual | Built-in |
| **Multi-factor Auth** | Manual | Built-in |

## Best Practices

- [ ] Use HTTPS in production
- [ ] Rotate secrets regularly
- [ ] Implement session timeout
- [ ] Add rate limiting to auth endpoints
- [ ] Store passwords with bcrypt (salt rounds ≥ 10)
- [ ] Implement email verification
- [ ] Add password reset flow
- [ ] Log authentication events
- [ ] Implement account lockout after failed attempts

---

**Resources**:
- [Auth.js Documentation](https://authjs.dev)
- [Clerk Documentation](https://clerk.com/docs)
