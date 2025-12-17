# Node.js Backend Stack Conventions

## Overview

Conventions for Node.js backend projects using Express.js or Fastify with TypeScript.

## Project Structure

```
src/
├── config/              # Configuration files
│   ├── database.ts
│   ├── env.ts
│   └── logger.ts
├── controllers/         # Route controllers
│   ├── authController.ts
│   └── userController.ts
├── middleware/          # Express/Fastify middleware
│   ├── auth.ts
│   ├── errorHandler.ts
│   └── validation.ts
├── models/             # Database models (Prisma schema elsewhere)
│   └── types.ts
├── routes/             # Route definitions
│   ├── auth.routes.ts
│   └── user.routes.ts
├── services/           # Business logic
│   ├── authService.ts
│   └── userService.ts
├── utils/              # Utility functions
│   ├── logger.ts
│   └── password.ts
├── validators/         # Input validation schemas (Zod)
│   └── userValidator.ts
├── types/              # TypeScript types
│   └── index.ts
├── app.ts              # Express/Fastify app setup
└── server.ts           # Server entry point
```

## Express.js Setup

```typescript
// app.ts
import express from 'express'
import cors from 'cors'
import helmet from 'helmet'
import morgan from 'morgan'
import { errorHandler } from './middleware/errorHandler'
import authRoutes from './routes/auth.routes'
import userRoutes from './routes/user.routes'

export const app = express()

// Security middleware
app.use(helmet())
app.use(cors({
  origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
  credentials: true,
}))

// Body parsing
app.use(express.json({ limit: '10mb' }))
app.use(express.urlencoded({ extended: true }))

// Logging
app.use(morgan('combined'))

// Routes
app.use('/api/auth', authRoutes)
app.use('/api/users', userRoutes)

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() })
})

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Not found' })
})

// Error handler (must be last)
app.use(errorHandler)

// server.ts
import { app } from './app'
import { logger } from './utils/logger'

const PORT = process.env.PORT || 8000

app.listen(PORT, () => {
  logger.info(`Server running on port ${PORT}`)
})
```

## Controllers

```typescript
// controllers/userController.ts
import { Request, Response, NextFunction } from 'express'
import * as userService from '@/services/userService'
import { createUserSchema } from '@/validators/userValidator'

export async function getUsers(
  req: Request,
  res: Response,
  next: NextFunction
) {
  try {
    const users = await userService.getAllUsers()
    res.json(users)
  } catch (error) {
    next(error)
  }
}

export async function createUser(
  req: Request,
  res: Response,
  next: NextFunction
) {
  try {
    const validated = createUserSchema.parse(req.body)
    const user = await userService.createUser(validated)
    res.status(201).json(user)
  } catch (error) {
    next(error)
  }
}

export async function getUserById(
  req: Request,
  res: Response,
  next: NextFunction
) {
  try {
    const { id } = req.params
    const user = await userService.getUserById(id)

    if (!user) {
      return res.status(404).json({ error: 'User not found' })
    }

    res.json(user)
  } catch (error) {
    next(error)
  }
}
```

## Services

```typescript
// services/userService.ts
import { prisma } from '@/lib/prisma'
import { hashPassword } from '@/utils/password'
import type { CreateUserInput, User } from '@/types'

export async function getAllUsers(): Promise<User[]> {
  return prisma.user.findMany({
    select: {
      id: true,
      email: true,
      name: true,
      createdAt: true,
      // Don't return password!
    },
  })
}

export async function createUser(input: CreateUserInput): Promise<User> {
  const hashedPassword = await hashPassword(input.password)

  return prisma.user.create({
    data: {
      ...input,
      password: hashedPassword,
    },
    select: {
      id: true,
      email: true,
      name: true,
      createdAt: true,
    },
  })
}

export async function getUserById(id: string): Promise<User | null> {
  return prisma.user.findUnique({
    where: { id },
    select: {
      id: true,
      email: true,
      name: true,
      createdAt: true,
    },
  })
}
```

## Routes

```typescript
// routes/user.routes.ts
import { Router } from 'express'
import * as userController from '@/controllers/userController'
import { authenticate } from '@/middleware/auth'
import { validate } from '@/middleware/validation'
import { createUserSchema } from '@/validators/userValidator'

const router = Router()

// Public routes
router.post(
  '/',
  validate(createUserSchema),
  userController.createUser
)

// Protected routes
router.use(authenticate) // All routes below require auth

router.get('/', userController.getUsers)
router.get('/:id', userController.getUserById)

export default router
```

## Middleware

```typescript
// middleware/auth.ts
import { Request, Response, NextFunction } from 'express'
import jwt from 'jsonwebtoken'

export interface AuthRequest extends Request {
  user?: {
    id: string
    email: string
  }
}

export async function authenticate(
  req: AuthRequest,
  res: Response,
  next: NextFunction
) {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '')

    if (!token) {
      return res.status(401).json({ error: 'No token provided' })
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET!) as {
      id: string
      email: string
    }

    req.user = decoded
    next()
  } catch (error) {
    res.status(401).json({ error: 'Invalid token' })
  }
}

// middleware/errorHandler.ts
import { Request, Response, NextFunction } from 'express'
import { ZodError } from 'zod'
import { logger } from '@/utils/logger'

export function errorHandler(
  error: Error,
  req: Request,
  res: Response,
  next: NextFunction
) {
  logger.error(error)

  // Zod validation errors
  if (error instanceof ZodError) {
    return res.status(400).json({
      error: 'Validation failed',
      details: error.errors,
    })
  }

  // JWT errors
  if (error.name === 'JsonWebTokenError') {
    return res.status(401).json({ error: 'Invalid token' })
  }

  // Database errors
  if (error.name === 'PrismaClientKnownRequestError') {
    return res.status(400).json({ error: 'Database error' })
  }

  // Default error
  res.status(500).json({
    error: 'Internal server error',
    ...(process.env.NODE_ENV === 'development' && {
      message: error.message,
      stack: error.stack,
    }),
  })
}

// middleware/validation.ts
import { Request, Response, NextFunction } from 'express'
import { ZodSchema } from 'zod'

export function validate(schema: ZodSchema) {
  return (req: Request, res: Response, next: NextFunction) => {
    try {
      schema.parse(req.body)
      next()
    } catch (error) {
      next(error)
    }
  }
}
```

## Validators

```typescript
// validators/userValidator.ts
import { z } from 'zod'

export const createUserSchema = z.object({
  email: z.string().email('Invalid email'),
  password: z.string().min(8, 'Password must be at least 8 characters'),
  name: z.string().min(1, 'Name is required'),
})

export const updateUserSchema = z.object({
  email: z.string().email().optional(),
  name: z.string().min(1).optional(),
})
```

## Database (Prisma)

```prisma
// prisma/schema.prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id        String   @id @default(cuid())
  email     String   @unique
  password  String
  name      String
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@map("users")
}
```

```typescript
// lib/prisma.ts
import { PrismaClient } from '@prisma/client'

const globalForPrisma = global as unknown as { prisma: PrismaClient }

export const prisma =
  globalForPrisma.prisma ||
  new PrismaClient({
    log: process.env.NODE_ENV === 'development' ? ['query', 'error', 'warn'] : ['error'],
  })

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma
```

## Environment Variables

```bash
# .env
NODE_ENV=development
PORT=8000

# Database
DATABASE_URL="postgresql://user:password@localhost:5432/dbname"

# JWT
JWT_SECRET="your-secret-key-here"
JWT_EXPIRES_IN="7d"

# CORS
CORS_ORIGIN="http://localhost:3000"

# External APIs
STRIPE_SECRET_KEY="sk_test_..."
RESEND_API_KEY="re_..."
```

## Testing

```typescript
// __tests__/userService.test.ts
import { describe, it, expect, beforeEach } from 'vitest'
import { createUser, getUserById } from '@/services/userService'
import { prisma } from '@/lib/prisma'

describe('UserService', () => {
  beforeEach(async () => {
    await prisma.user.deleteMany()
  })

  it('creates a user', async () => {
    const user = await createUser({
      email: 'test@example.com',
      password: 'password123',
      name: 'Test User',
    })

    expect(user.email).toBe('test@example.com')
    expect(user.name).toBe('Test User')
    expect(user).not.toHaveProperty('password')
  })

  it('gets user by id', async () => {
    const created = await createUser({
      email: 'test@example.com',
      password: 'password123',
      name: 'Test User',
    })

    const found = await getUserById(created.id)
    expect(found?.id).toBe(created.id)
  })
})
```

## Scripts

```json
{
  "scripts": {
    "dev": "tsx watch src/server.ts",
    "build": "tsc",
    "start": "node dist/server.js",
    "test": "vitest",
    "test:coverage": "vitest --coverage",
    "db:migrate": "prisma migrate dev",
    "db:push": "prisma db push",
    "db:studio": "prisma studio",
    "db:seed": "tsx prisma/seed.ts",
    "lint": "eslint src --ext .ts",
    "format": "prettier --write \"src/**/*.ts\""
  }
}
```

## Resources

- [Express.js Documentation](https://expressjs.com)
- [Fastify Documentation](https://fastify.dev)
- [Prisma Documentation](https://prisma.io/docs)
- [Zod Documentation](https://zod.dev)
