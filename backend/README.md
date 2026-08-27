# City Mobile Service - Backend

Node.js/Express backend API for the City Mobile Service management application.

## Prerequisites

- Node.js 18+
- A [Supabase](https://supabase.com) project with the following tables:
  - `staff` (id, full_name, email, password_hash, role, is_active, created_at)
  - `service_entries` (id, customer_name, phone_number, device_model, device_imei, problem_description, service_type, status, price, deposit, estimated_completion, notes, assigned_to, created_by, created_at, updated_at)
  - `settings` (id, key, value, created_at, updated_at)
  - `service_types` (id, name, is_default, created_at)

## Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Copy `.env.example` to `.env` and fill in your values:
   ```bash
   cp .env.example .env
   ```

3. Run in development mode:
   ```bash
   npm run dev
   ```

4. Run in production mode:
   ```bash
   npm start
   ```

## API Endpoints

### Authentication
| Method | Endpoint            | Description                    |
|--------|---------------------|--------------------------------|
| POST   | /api/auth/login     | Login, returns JWT             |
| POST   | /api/auth/register  | Register staff (admin only)    |
| GET    | /api/auth/me        | Get current authenticated user |

### Service Entries
| Method | Endpoint                    | Description                       |
|--------|-----------------------------|-----------------------------------|
| GET    | /api/services               | List all (search, filter, sort, pagination) |
| GET    | /api/services/:id           | Get single entry                  |
| POST   | /api/services               | Create entry                      |
| PUT    | /api/services/:id           | Update entry                      |
| DELETE | /api/services/:id           | Delete entry                      |
| PUT    | /api/services/:id/complete  | Mark as completed                 |
| PUT    | /api/services/:id/ready     | Mark as ready                     |

### Customers
| Method | Endpoint           | Description                       |
|--------|--------------------|-----------------------------------|
| GET    | /api/customers     | List customers (with search)      |
| GET    | /api/customers/:name | Get customer profile + history  |

### Statistics
| Method | Endpoint              | Description                    |
|--------|-----------------------|--------------------------------|
| GET    | /api/stats/overview   | Dashboard overview stats       |
| GET    | /api/stats/revenue    | Revenue breakdown              |
| GET    | /api/stats/services   | Service type statistics        |
| GET    | /api/stats/pending    | Pending services count/list    |
| GET    | /api/stats/upcoming   | Upcoming checkouts             |

### Settings
| Method | Endpoint      | Description           |
|--------|---------------|-----------------------|
| GET    | /api/settings | Get all settings      |
| PUT    | /api/settings | Update settings       |

### Service Types
| Method | Endpoint              | Description           |
|--------|-----------------------|-----------------------|
| GET    | /api/service-types    | List all service types |
| POST   | /api/service-types    | Add custom type       |
| DELETE | /api/service-types/:id| Remove custom type    |

### Export
| Method | Endpoint          | Description              |
|--------|-------------------|--------------------------|
| GET    | /api/export/csv   | Export data as CSV       |
| GET    | /api/export/print | Get printable data       |

## Query Parameters for /api/services

- `search` - Search customer name, phone, device model, or IMEI
- `status` - Filter by status (pending, in_progress, ready, completed, delivered)
- `service_type` - Filter by service type
- `sort_by` - Sort field (created_at, customer_name, status, price)
- `sort_order` - asc or desc (default: desc)
- `page` - Page number (default: 1)
- `limit` - Items per page (default: 20)
