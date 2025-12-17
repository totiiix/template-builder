// controllers/resourceController.ts - Template for CRUD controller
import { Request, Response, NextFunction } from 'express'
import * as resourceService from '@/services/resourceService'
import { createResourceSchema, updateResourceSchema } from '@/validators/resourceValidator'
import type { AuthRequest } from '@/middleware/auth'

/**
 * Get all resources with pagination
 * @route GET /api/resources
 */
export async function getAll(
  req: Request,
  res: Response,
  next: NextFunction
) {
  try {
    const page = parseInt(req.query.page as string) || 1
    const limit = parseInt(req.query.limit as string) || 10
    const search = req.query.search as string | undefined

    const result = await resourceService.getAll({ page, limit, search })

    res.json({
      data: result.data,
      pagination: {
        page,
        limit,
        total: result.total,
        totalPages: Math.ceil(result.total / limit),
      },
    })
  } catch (error) {
    next(error)
  }
}

/**
 * Get a single resource by ID
 * @route GET /api/resources/:id
 */
export async function getById(
  req: Request,
  res: Response,
  next: NextFunction
) {
  try {
    const { id } = req.params
    const resource = await resourceService.getById(id)

    if (!resource) {
      return res.status(404).json({ error: 'Resource not found' })
    }

    res.json(resource)
  } catch (error) {
    next(error)
  }
}

/**
 * Create a new resource
 * @route POST /api/resources
 */
export async function create(
  req: AuthRequest,
  res: Response,
  next: NextFunction
) {
  try {
    const validated = createResourceSchema.parse(req.body)

    const resource = await resourceService.create({
      ...validated,
      userId: req.user!.id, // From auth middleware
    })

    res.status(201).json(resource)
  } catch (error) {
    next(error)
  }
}

/**
 * Update a resource
 * @route PATCH /api/resources/:id
 */
export async function update(
  req: AuthRequest,
  res: Response,
  next: NextFunction
) {
  try {
    const { id } = req.params
    const validated = updateResourceSchema.parse(req.body)

    // Check if resource exists and belongs to user
    const existing = await resourceService.getById(id)
    if (!existing) {
      return res.status(404).json({ error: 'Resource not found' })
    }

    // Optional: Check ownership
    if (existing.userId !== req.user!.id) {
      return res.status(403).json({ error: 'Forbidden' })
    }

    const resource = await resourceService.update(id, validated)
    res.json(resource)
  } catch (error) {
    next(error)
  }
}

/**
 * Delete a resource
 * @route DELETE /api/resources/:id
 */
export async function remove(
  req: AuthRequest,
  res: Response,
  next: NextFunction
) {
  try {
    const { id } = req.params

    // Check if resource exists and belongs to user
    const existing = await resourceService.getById(id)
    if (!existing) {
      return res.status(404).json({ error: 'Resource not found' })
    }

    // Optional: Check ownership
    if (existing.userId !== req.user!.id) {
      return res.status(403).json({ error: 'Forbidden' })
    }

    await resourceService.remove(id)
    res.status(204).send()
  } catch (error) {
    next(error)
  }
}
