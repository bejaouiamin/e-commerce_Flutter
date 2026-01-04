# Flutter Backend (Express.js + MongoDB)

## Setup

1. Install dependencies:
   ```
npm install
   ```
2. Create a `.env` file (see `.env` example in repo).
3. Start the server:
   ```
npm run dev
   ```

## API Endpoints

- `POST /api/auth/register` — Register a new user
- `POST /api/auth/login` — Login and receive JWT
- `GET /api/user/profile` — Get user profile (JWT required)

## Folder Structure
- `src/` — Entry point
- `models/` — Mongoose models
- `controllers/` — Route controllers
- `routes/` — Express routes
- `middleware/` — Custom middleware
- `config/` — Configuration files

## Notes
- Replace `your_jwt_secret_here` in `.env` with a secure value.
- Make sure MongoDB is running locally or update `MONGO_URI`.
