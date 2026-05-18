# PDF Processor Off - Code Flow Explanation

## 1. System Architecture Overview
The "PDF Processor Off" project utilizes a decoupled architecture, dividing responsibilities between a monolithic frontend Single Page Application (SPA) and a microservices-based backend routed through an API Gateway.

### Frontend
- **Framework**: React (built with Vite).
- **Core Component**: The application centers around `TemplateEditor.jsx`, a massive React component that manages canvas state, drag-and-drop interactions, dynamic layout calculations, and property configurations.

### Backend Microservices (Node.js/Express)
- **API Gateway (Port 5000)**: Acts as the single entry point. It handles CORS, Waka JWT authentication, rate limiting, and proxies requests to downstream microservices using `http-proxy-middleware`.
- **Template Service (Port 5002)**: Manages CRUD (Create, Read, Update, Delete) operations for templates stored in the shared PostgreSQL database.
- **PDF Service (Port 5003)**: Responsible for the actual PDF rendering. It takes template JSON data and injected variables, constructs an HTML DOM, and utilizes Puppeteer (headless Chrome) to print it to a binary PDF stream.
- **CSV Service (Port 5004)**: Processes uploaded CSV files containing positional data and maps them into the JSON box structures expected by the frontend.
- **Python Extraction Script**: Executed via the Node.js backend. Uses PyMuPDF to extract structural vector lines and text blocks from uploaded PDFs, allowing automated recreation of layout grids. Requires `pip install -r requirements.txt`.

---

## 2. Detailed Execution Flows

### 2.1. Application Initialization & Authentication
1. **Entry**: The user navigates to the frontend application URL, potentially including a `?token=...` query parameter.
2. **Context Guard**: The React `WakaEntryGuard` intercepts the load.
3. **Validation**: The frontend sends a `GET /api/waka/validate-entry` request to the API Gateway.
4. **Verification**: 
   - The Gateway decodes the JWT (expecting `waka-auth` issuer).
   - It extracts the `company_id` and performs a secondary validation check against the Waka Master Data base URL (`/api/v1/master-data/companies/...`).
5. **Unlock**: If valid, the Gateway returns success, the frontend context is hydrated with roles and company data, and the `TemplateEditor` is rendered.

### 2.2. Interactive Template Editing (Frontend State)
1. **State Management**: `TemplateEditor.jsx` holds an array of `boxes` in React state. Each box is an object containing `id`, `type`, `position` (x,y), `size` (width, height), and `properties` (font, borders).
2. **Drag & Drop**: 
   - When a user mouses down on a box, `isDragging` is set to true.
   - `mousemove` events update the `position` coordinates in real-time.
   - `mouseup` finalizes the position in state.
3. **Dynamic Pagination & Table Calculation**: 
   - A complex `useMemo` hook evaluates `dataTableLayout`. 
   - If demo data is provided and a table is set to "dynamic", the hook calculates the effective height of the table. 
   - If the table height exceeds the canvas page height, the logic computes row ranges to paginate the table across multiple visual pages, shifting elements below the table downwards appropriately.

### 2.3. Data Import Flow (e.g., CSV)
1. **Upload**: The user uploads a CSV in the frontend sidebar.
2. **Proxy Request**: A `POST /api/csv/import-structure` is sent as multipart/form-data.
3. **Routing**: The API Gateway intercepts `/api/csv/*` and proxies it to the CSV Service (Port 5004).
4. **Parsing**: The CSV Service reads columns (Left, Top, Right, Bottom, Field Name, etc.) and transforms them into standard box JSON objects.
5. **Update**: The array is returned to the frontend, which overwrites the `boxes` state, instantly rendering the imported layout.

### 2.4. Template Saving Flow
1. **Action**: The user clicks the "Save" button.
2. **Payload Construction**: The frontend packages the `settings`, `pages` (containing the current `boxes`), and extracts `template_key_value` pairs by scanning all box placeholders.
3. **API Call**: A `POST /api/templates` (for new) or `PUT /api/templates/:id` (for updates) is fired.
4. **Database Write**: The API Gateway routes this to the Template Service, which executes SQL queries against the PostgreSQL `templates` table.
5. **Waka Sync (Optional)**: Concurrently, a call to `/api/waka/save-template` at the Gateway formats the template metadata and forwards it to the external Waka Integration service using an API key.

### 2.5. PDF Generation Flow
1. **Trigger**: The user clicks "Create PDF".
2. **Request**: The frontend sends a `POST /api/pdf/generate` with the `templateId` and the active JSON `demoData`.
3. **Processing**: 
   - The Gateway proxies the request to the PDF Service.
   - The PDF Service retrieves the full template layout from the database.
   - It replaces all `{{placeholders}}` in the template with the provided `demoData`.
   - It generates an HTML document that closely mimics the frontend layout engine.
4. **Puppeteer Rendering**: The HTML is loaded into a headless Chrome instance via Puppeteer. Puppeteer's `page.pdf()` function captures the layout as a PDF file.
5. **Delivery**: The binary buffer is sent back through the HTTP response to the frontend, where it triggers an automatic browser download for the user.
