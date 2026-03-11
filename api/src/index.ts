import Fastify from 'fastify'
import cors from '@fastify/cors'
import jwt from '@fastify/jwt'
import { config } from './config.js'
import authPlugin from './plugins/auth.js'
import { authRoutes } from './routes/auth.js'
import { todoRoutes } from './routes/todos.js'

const fastify = Fastify({ logger: true })

await fastify.register(cors, { origin: true })
await fastify.register(jwt, { secret: config.jwtSecret })
await fastify.register(authPlugin)
await fastify.register(authRoutes)
await fastify.register(todoRoutes)

try {
  await fastify.listen({ port: config.port, host: '0.0.0.0' })
} catch (err) {
  fastify.log.error(err)
  process.exit(1)
}
