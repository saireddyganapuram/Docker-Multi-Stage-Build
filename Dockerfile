###########################################
# STAGE 1: Build / prepare the app
###########################################

FROM node:20-alpine AS build

# Set working directory inside the container
WORKDIR /app

# Copy only package files first for better caching
COPY package*.json ./

# Install dependencies (could also run tests here)
RUN npm ci

# Now copy the rest of the source code
COPY . .

# (Optional) Run tests or build step here
# RUN npm test
# If using TypeScript or bundlers, build here:
# RUN npm run build

###########################################
# STAGE 2: Production runtime image
###########################################

FROM node:20-alpine

# Set working directory
WORKDIR /app

# Set environment to production
ENV NODE_ENV=production

# Copy only what is needed from the build stage
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/server.js ./server.js
COPY --from=build /app/public ./public
# If you had a dist/ folder (build output), you’d copy that too

# Expose the port the app runs on
EXPOSE 3000

# Command to start the app
CMD ["node", "server.js"]
