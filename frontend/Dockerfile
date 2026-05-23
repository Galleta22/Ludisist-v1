# Use official Node runtime as a parent image
FROM node:18-alpine

# Set work directory
WORKDIR /app

# Install dependencies (ensure package.json and lockfile are copied)
COPY package*.json ./
RUN npm install

# Copy project
COPY . .

# Expose port
EXPOSE 3000

# Command to run in development mode (easiest for seamless migration without full build process)
CMD ["npm", "start"]
