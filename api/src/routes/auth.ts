import type { FastifyInstance } from 'fastify'
import bcrypt from 'bcrypt'
import { eq } from 'drizzle-orm'
import { db } from '../db/client.js'
import { users } from '../db/schema.js'

const SALT_ROUNDS = 12

const registerSchema = {
  body: {
    type: 'object',
    required: ['username', 'password'],
    properties: {
      username: { type: 'string', minLength: 3, maxLength: 50 },
      password: { type: 'string', minLength: 6, maxLength: 128 },
    },
    additionalProperties: false,
  },
} as const

const loginSchema = {
  body: {
    type: 'object',
    required: ['username', 'password'],
    properties: {
      username: { type: 'string' },
      password: { type: 'string' },
    },
    additionalProperties: false,
  },
} as const

export async function authRoutes(fastify: FastifyInstance) {
  fastify.post('/auth/register', { schema: registerSchema }, async (request, reply) => {
    const { username, password } = request.body as { username: string; password: string }

    const existing = await db.select({ id: users.id }).from(users).where(eq(users.username, username))
    if (existing.length > 0) {
      return reply.status(409).send({ error: 'Username already taken', statusCode: 409 })
    }

    const passwordHash = await bcrypt.hash(password, SALT_ROUNDS)
    const [user] = await db.insert(users).values({ username, passwordHash }).returning({
      id: users.id,
      username: users.username,
    })

    const token = fastify.jwt.sign({ id: user!.id, username: user!.username }, { expiresIn: config.jwtExpiry })
    return reply.status(201).send({ token, user })
  })

  fastify.post('/auth/login', { schema: loginSchema }, async (request, reply) => {
    const { username, password } = request.body as { username: string; password: string }

    const [user] = await db
      .select()
      .from(users)
      .where(eq(users.username, username))

    if (!user) {
      return reply.status(401).send({ error: 'Invalid credentials', statusCode: 401 })
    }

    const valid = await bcrypt.compare(password, user.passwordHash)
    if (!valid) {
      return reply.status(401).send({ error: 'Invalid credentials', statusCode: 401 })
    }

    const token = fastify.jwt.sign({ id: user.id, username: user.username }, { expiresIn: config.jwtExpiry })
    return reply.send({ token, user: { id: user.id, username: user.username } })
  })
}
