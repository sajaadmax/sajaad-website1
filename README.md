# ModernWeb - Modern Web Development Template

A production-ready Next.js application built with TypeScript, Tailwind CSS, and modern best practices.

## 🚀 Features

- **Next.js 14** with App Router for optimal performance
- **TypeScript** for type safety and better developer experience
- **Tailwind CSS** with custom design system and responsive utilities
- **ESLint + Prettier** for code quality and formatting
- **SEO Optimized** with next-seo integration
- **Mobile-First** responsive design approach
- **Accessibility** focused with ARIA labels and semantic HTML
- **Performance** optimized with modern build tools
- **Vercel Ready** for seamless deployment

## 🛠️ Tech Stack

### Frontend

- **Framework**: Next.js 14 with App Router
- **Language**: TypeScript
- **Styling**: Tailwind CSS with custom design system
- **Code Quality**: ESLint + Prettier
- **SEO**: next-seo
- **HTTP Client**: Axios
- **UI Components**: Custom component library with class-variance-authority

### Backend

- **Framework**: FastAPI (Python)
- **Database**: PostgreSQL with SQLAlchemy ORM
- **Cache**: Redis
- **Authentication**: JWT with bcrypt password hashing
- **API Documentation**: Automatic OpenAPI/Swagger docs
- **Logging**: Structured logging with structlog

### DevOps

- **Containerization**: Docker & Docker Compose
- **Database Migrations**: Alembic
- **Development Tools**: Hot reloading, auto-restart
- **Production**: Multi-stage Docker builds, health checks

## 📁 Project Structure

```
modern-web-app/
├── src/                     # Frontend source code
│   ├── app/                # Next.js App Router
│   │   ├── api/           # API routes & health checks
│   │   ├── layout.tsx     # Root layout with Header/Footer
│   │   ├── page.tsx       # Homepage
│   │   └── globals.css    # Global styles & design system
│   ├── components/         # Reusable components
│   │   ├── ui/            # Base UI components (Button, etc.)
│   │   ├── layout/        # Layout components (Header, Footer)
│   │   └── sections/      # Page sections (Hero, etc.)
│   ├── hooks/             # Custom React hooks (useAuth, usePosts)
│   └── lib/               # Utility functions & API client
├── backend/                # Python FastAPI backend
│   ├── app/               # Backend application code
│   │   ├── api/           # API endpoints (auth, users, posts)
│   │   ├── core/          # Core functionality (config, security)
│   │   ├── crud/          # Database operations
│   │   ├── models/        # SQLAlchemy database models
│   │   └── schemas/       # Pydantic schemas for validation
│   ├── requirements.txt   # Python dependencies
│   └── Dockerfile         # Backend Docker configuration
├── scripts/               # Management scripts (setup, docker)
├── public/                # Static assets
├── docker-compose.yml     # Production Docker setup
├── docker-compose.dev.yml # Development Docker setup
└── Dockerfile             # Frontend Docker configuration
```

## 🚀 Getting Started

### Prerequisites

- Node.js 18+
- Python 3.11+
- Docker & Docker Compose (recommended)
- PostgreSQL (if not using Docker)

### Quick Start with Docker (Recommended)

1. **Clone and setup**

   ```bash
   git clone <your-repo-url>
   cd modern-web-app
   ./scripts/setup.sh
   ```

2. **Start development environment**

   ```bash
   ./scripts/docker-dev.sh start
   ```

3. **Access your applications**
   - Frontend: [http://localhost:3000](http://localhost:3000)
   - Backend API: [http://localhost:8000](http://localhost:8000)
   - API Documentation: [http://localhost:8000/docs](http://localhost:8000/docs)
   - Database Admin: [http://localhost:8080](http://localhost:8080)

### Local Development (Without Docker)

1. **Install frontend dependencies**

   ```bash
   npm install
   ```

2. **Setup backend**

   ```bash
   cd backend
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```

3. **Configure environment**

   ```bash
   cp env.example .env.local
   cp backend/env.example backend/.env
   # Edit files with your configuration
   ```

4. **Start services**

   ```bash
   # Terminal 1: Backend
   cd backend && source venv/bin/activate && uvicorn app.main:app --reload

   # Terminal 2: Frontend
   npm run dev
   ```

## 📝 Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run start` - Start production server
- `npm run lint` - Run ESLint
- `npm run lint:fix` - Fix ESLint issues
- `npm run format` - Format code with Prettier
- `npm run format:check` - Check code formatting
- `npm run type-check` - Run TypeScript type checking

## 🎨 Design System

### Colors

- **Primary**: Blue scale (primary-50 to primary-950)
- **Secondary**: Gray scale (secondary-50 to secondary-950)
- **Accent**: Purple scale (accent-50 to accent-950)

### Typography

- **Font Family**: Inter (system fallbacks)
- **Scale**: Responsive text sizes from xs to 6xl

### Spacing

- **Base Unit**: 4px (0.25rem)
- **Scale**: Consistent spacing system (4, 8, 12, 16, 20, 24, 32, 48, 64, 96, 128)

### Animations

- **Fade In**: Smooth opacity transitions
- **Slide Up/Down**: Vertical slide animations
- **Scale In**: Subtle scale animations

## 🔧 Configuration

### Tailwind CSS

Custom configuration in `tailwind.config.ts` with:

- Extended color palette
- Custom animations and keyframes
- Responsive breakpoints
- Typography and form plugins

### ESLint

Enhanced configuration with:

- Next.js recommended rules
- Prettier integration
- TypeScript support
- Accessibility rules

### Prettier

Code formatting configuration:

- Single quotes
- Trailing commas
- 80 character line width
- 2 space indentation

## 📱 Responsive Design

- **Mobile First**: Base styles for mobile devices
- **Breakpoints**: xs (475px), sm (640px), md (768px), lg (1024px), xl (1280px), 2xl (1536px)
- **Grid System**: Flexible grid layouts that adapt to screen sizes
- **Typography**: Responsive text sizing and spacing

## ♿ Accessibility

- **Semantic HTML**: Proper heading hierarchy and landmarks
- **ARIA Labels**: Screen reader support for interactive elements
- **Keyboard Navigation**: Full keyboard accessibility
- **Color Contrast**: WCAG AA compliant color combinations
- **Focus Management**: Visible focus indicators

## 🚀 Performance

- **Next.js Optimization**: Built-in performance features
- **Image Optimization**: Next.js Image component
- **Code Splitting**: Automatic route-based code splitting
- **Static Generation**: Pre-rendered pages where possible
- **Bundle Analysis**: Optimized bundle sizes

## 🔒 Security

- **Input Validation**: Type-safe data handling
- **Environment Variables**: Secure configuration management
- **HTTPS**: Secure connections in production
- **Content Security Policy**: XSS protection

## 📈 SEO

- **Meta Tags**: Comprehensive meta information
- **Open Graph**: Social media optimization
- **Twitter Cards**: Twitter-specific meta tags
- **Structured Data**: Schema.org markup ready
- **Sitemap**: Automatic sitemap generation

## 🧪 Testing

- **Unit Tests**: Component testing setup
- **Integration Tests**: API and page testing
- **E2E Tests**: End-to-end testing ready
- **Coverage**: Test coverage reporting

## 🔌 API Endpoints

The FastAPI backend provides comprehensive REST API endpoints:

### Authentication

- `POST /api/v1/auth/login` - User login
- `POST /api/v1/auth/register` - User registration
- `POST /api/v1/auth/refresh` - Refresh access token

### Users

- `GET /api/v1/users/me` - Get current user
- `PUT /api/v1/users/me` - Update current user
- `GET /api/v1/users` - List users (admin only)

### Posts

- `GET /api/v1/posts` - List posts
- `POST /api/v1/posts` - Create post
- `GET /api/v1/posts/{id}` - Get post by ID
- `PUT /api/v1/posts/{id}` - Update post
- `DELETE /api/v1/posts/{id}` - Delete post
- `GET /api/v1/posts/slug/{slug}` - Get post by slug

Visit [http://localhost:8000/docs](http://localhost:8000/docs) for interactive API documentation.

## 🚀 Deployment

### Docker Production Deployment

1. **Configure production environment**

   ```bash
   cp env.example .env.production
   cp backend/env.example backend/.env
   # Edit with production values
   ```

2. **Deploy with Docker**

   ```bash
   ./scripts/docker-prod.sh start
   ```

3. **Deploy updates**
   ```bash
   ./scripts/docker-prod.sh deploy
   ```

### Cloud Platforms

#### Vercel + Railway/Render

- **Frontend**: Deploy to Vercel
- **Backend**: Deploy to Railway or Render
- **Database**: Use managed PostgreSQL

#### AWS/Google Cloud

- **Frontend**: CloudFront + S3 or App Engine
- **Backend**: ECS, App Engine, or Cloud Run
- **Database**: RDS or Cloud SQL

#### Traditional VPS

- Use Docker Compose on any VPS
- Configure reverse proxy (nginx)
- Set up SSL certificates

## 📚 Learning Resources

- [Next.js Documentation](https://nextjs.org/docs)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
- [Tailwind CSS Documentation](https://tailwindcss.com/docs)
- [React Documentation](https://react.dev/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and linting
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- **Issues**: [GitHub Issues](https://github.com/your-username/modern-web-app/issues)
- **Discussions**: [GitHub Discussions](https://github.com/your-username/modern-web-app/discussions)
- **Documentation**: [Project Wiki](https://github.com/your-username/modern-web-app/wiki)

---

Built with ❤️ using modern web technologies
