import type { FastifyInstance } from 'fastify'
import { eq, and, desc } from 'drizzle-orm'
import { db } from '../db/client.js'
import { todos } from '../db/schema.js'

const todoBodySchema = {
  type: 'object',
  required: ['title'],
  properties: {
    title: { type: 'string', minLength: 1, maxLength: 500 },
  },
  additionalProperties: false,
} as const

const patchBodySchema = {
  type: 'object',
  minProperties: 1,
  properties: {
    title:     { type: 'string', minLength: 1, maxLength: 500 },
    completed: { type: 'boolean' },
  },
  additionalProperties: false,
} as const

const idParamSchema = {
  type: 'object',
  properties: {
    id: { type: 'string', format: 'uuid' },
  },
} as const

export async function todoRoutes(fastify: FastifyInstance) {
  const preHandler = [fastify.authenticate]

  fastify.get('/todos', { preHandler }, async (request) => {
    const userId = request.user.id
    return db.select().from(todos).where(eq(todos.userId, userId)).orderBy(desc(todos.createdAt))
  })

  fastify.post('/todos', { preHandler, schema: { body: todoBodySchema } }, async (request, reply) => {
    const userId = request.user.id
    const { title } = request.body as { title: string }
    const [todo] = await db.insert(todos).values({ userId, title }).returning()
    return reply.status(201).send(todo)
  })

  fastify.patch('/todos/:id', { preHandler, schema: { params: idParamSchema, body: patchBodySchema } }, async (request, reply) => {
    const userId = request.user.id
    const { id } = request.params as { id: string }
    const body = request.body as { title?: string; completed?: boolean }

    const [todo] = await db
      .update(todos)
      .set(body)
      .where(and(eq(todos.id, id), eq(todos.userId, userId)))
      .returning()

    if (!todo) return reply.status(404).send({ error: 'Todo not found', statusCode: 404 })
    return todo
  })

  fastify.delete('/todos/:id', { preHandler, schema: { params: idParamSchema } }, async (request, reply) => {
    const userId = request.user.id
    const { id } = request.params as { id: string }

    const [deleted] = await db
      .delete(todos)
      .where(and(eq(todos.id, id), eq(todos.userId, userId)))
      .returning({ id: todos.id })

    if (!deleted) return reply.status(404).send({ error: 'Todo not found', statusCode: 404 })
    return deleted
  })
}
