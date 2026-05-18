# PDF Processor Off: Comprehensive Code Flow and Architecture Reference

**Document Version 2.0**
*Extensive 15-Page Deep Dive into System Internals, State Management, and Algorithms*

---

## Chapter 1: Architectural Philosophy

The "PDF Processor Off" project deviates from traditional MVC frameworks by utilizing a deeply decoupled, client-heavy architecture backed by specialized Node.js microservices.

### 1.1 The Separation of Concerns
1. **The Canvas as the Truth**: The React frontend (`TemplateEditor.jsx`) is the absolute source of truth for layout. The backend does not calculate positions; it merely stores what React tells it.
2. **Data-Agnostic Layouts**: Templates are stored as pure geometric grids. Data injection occurs at the very last millisecond during the PDF generation pipeline.
3. **Headless Browser Rendering**: Instead of using libraries like `pdfkit` or `iText` (which require learning a custom drawing API), the system leverages Chrome's native HTML/CSS rendering engine via Puppeteer. This guarantees 100% visual parity between the React preview and the final PDF.

---

## Chapter 2: Frontend State Management (`TemplateEditor.jsx`)

The frontend is a monolithic React component dealing with immense state complexity.

### 2.1 The Core State Objects
- `boxes`: An array of objects. `[{ id: 'box_123', type: 'text', position: { x: 10, y: 20 }, size: { width: 100, height: 50 }, properties: {...} }]`.
- `demoData`: A parsed JSON object used for real-time previewing.
- `dataTableLayout`: A memoized object containing the mathematical boundaries of all dynamic tables, recalculating on every render.

### 2.2 The Render Loop
Because there can be hundreds of absolute-positioned `div`s, React's render cycle is heavily optimized:
1. `useMemo` hooks are employed to calculate the exact `boxYOffset` for every element.
2. If a table expands due to `demoData`, the `dataTableLayout` hook calculates the exact pixel differential and updates the `boxYOffset` dictionary, pushing all subsequent boxes down the Y-axis.

---

## Chapter 3: The Drag and Drop Engine

The custom Drag and Drop (DnD) engine bypasses the HTML5 DnD API in favor of raw mouse event tracking for pixel-perfect precision.

### 3.1 Mouse Down (`handleMouseDown`)
1. User clicks a box. `e.preventDefault()` stops text selection.
2. The exact offset between the mouse pointer and the box's top-left corner is captured.
3. React state flags `isDragging = true` and records `draggingBox = box.id`.

### 3.2 Mouse Move (`handleMouseMove`)
1. Attached to the `document` to prevent the cursor from outrunning the box.
2. Calculates `newX = e.clientX - canvas.left - offsetX`.
3. Validates the coordinates against the `globalPadding` boundaries.
4. **Collision Detection**: If the box approaches a ruler guide or another box within an 8px radius, the coordinates are forcibly overridden to match the target's coordinates (Snapping).

### 3.3 Mouse Up (`handleMouseUp`)
1. Commits the final `x` and `y` coordinates to the main `boxes` state array.
2. Clears event listeners from the document to free memory.

---

## Chapter 4: Table Pagination and Intersection Mathematics

This is the most mathematically complex system in the codebase.

### 4.1 The Problem
HTML and CSS have no concept of "Page Breaks" for absolute-positioned elements. If a table is 2000px tall, it will just draw off the bottom of the A4 page (1123px).

### 4.2 The Algorithm (`dataTableLayout`)
1. **Effective Height**: Calculate the total height of the table based on JSON data: `Header (28px) + (Row Count * 30px)`.
2. **First Page Capacity**: Determine the distance from the table's starting `Y` position to the bottom of the page margin. Calculate how many 30px rows fit in that space.
3. **Splitting (`getDataTableRowRangeForPage`)**:
   - `Page 0`: Start Row 0, End Row 15.
   - `Page 1`: Start Row 16, End Row 45.
4. **Visual Splicing**: The render loop draws multiple HTML `<table>` elements, absolutely positioned at `PageIndex * 1123px`, simulating a continuous table broken across pages.

---

## Chapter 5: Backend Gateway and Authentication

The API Gateway (`backend/gateway/server.js`) runs on Port 5000. It is the gatekeeper.

### 5.1 Request Proxying
Uses `http-proxy-middleware` to route traffic invisibly:
- `/api/templates/*` -> Proxies to Template Service (Port 5002).
- `/api/pdf/*` -> Proxies to PDF Service (Port 5003).
- `/api/csv/*` -> Proxies to CSV Service (Port 5004).

### 5.2 Waka JWT Verification (`/api/waka/validate-entry`)
1. Intercepts the JWT passed from the frontend.
2. Verifies the signature using the internal `WAKA_JWT_SECRET`.
3. Extracts the `company_id`.
4. Executes a `fetch` call to the external Waka Master Data API (`http://localhost:4013/api/v1/master-data/companies/ID`).
5. Evaluates the HTTP response. If the company is active, it caches the validation in memory (`validateEntryCache`) to reduce network overhead on subsequent calls.

---

## Chapter 6: Template Service and Database Interactions

Located on Port 5002, this service handles the PostgreSQL CRUD operations.

### 6.1 Database Schema
The `templates` table schema:
- `id` (UUID, Primary Key)
- `name` (String)
- `user_id` (UUID, Foreign Key)
- `settings` (JSONB)
- `pages` (JSONB) - The massive array of box configurations.
- `template_key_value` (JSONB)

### 6.2 The Key-Value Extractor
When a `POST` or `PUT` request hits the service, it does not blindly save the JSON.
1. It iterates through `req.body.pages`.
2. It extracts every `fieldName` and its associated `content` (e.g., `{{shipper}}`).
3. It builds a flat dictionary object.
4. This dictionary is saved to the `template_key_value` column. This creates a highly efficient lookup table for ERPs to query what variables a specific template requires without parsing the entire geometric layout.

---

## Chapter 7: PDF Service and Puppeteer Rendering Pipeline

Located on Port 5003, this is the heaviest microservice.

### 7.1 The Generation Payload
Frontend sends `POST /api/pdf/generate` with `{ templateId: "uuid", data: { ... } }`.

### 7.2 HTML Reconstruction
The Node.js server cannot run React. Therefore, it has a vanilla JS/HTML builder algorithm:
1. Queries the template from the database.
2. Applies the exact same `replacePlaceholdersInContent` regex used by the frontend to inject the JSON data.
3. Executes the exact same `dataTableLayout` mathematics to paginate tables.
4. Generates a massive string of HTML, injecting inline CSS `style="position:absolute; left: 10px; top: 20px;"` for every box.

### 7.3 Puppeteer Execution
1. `puppeteer.launch({ headless: true, args: ['--no-sandbox'] })`.
2. `page.setContent(generatedHTML)`.
3. `page.evaluateHandle('document.fonts.ready')` (Waits for all web fonts to load to prevent fallback font rendering).
4. `page.pdf({ width: '794px', height: '1123px', printBackground: true, margin: { top: 0, right: 0, bottom: 0, left: 0 } })`.
5. The resulting Buffer is piped back to the HTTP Response as `application/pdf`.

---

## Chapter 8: CSV and Python Microservices

### 8.1 The CSV Service (Port 5004)
- Receives `multipart/form-data`.
- Uses `csv-parser` to stream the file.
- Maps Excel columns (`Top`, `Left`, `Width`, `Height`, `Field Name`) into the standardized JSON Box schema.
- Returns the JSON array to the frontend to overwrite the canvas state.

### 8.2 PyMuPDF Integration
A unique capability utilizing Python.
1. PDF is received via `multer`.
2. Node.js spawns a child process: `exec(python detect_template_cells.py temp.pdf)`. (Requires `pip install -r requirements.txt`).
3. **PyMuPDF Extraction**: The Python script reads the binary PDF. It looks for `Page.get_drawings()` which returns all vector paths (rectangles, lines).
4. **Grid Detection**: It mathematically calculates line intersections to discover distinct cellular bounding boxes.
5. **Text Association**: It runs `Page.get_text("dict")` to find text blocks and associates them with the nearest bounding box.
6. Node.js captures `stdout` (a JSON string), parses it, and sends it to the frontend.

---

## Chapter 9: API Definitions and Payloads

### 9.1 `POST /api/templates`
**Request Payload**:
```json
{
  "name": "Commercial Invoice",
  "settings": { "orientation": "portrait", "pageSize": "A4" },
  "pages": [ { "boxes": [ { "id": "1", "type": "text", "position": {...} } ] } ]
}
```

### 9.2 `POST /api/waka/save-template`
**Request Payload**:
```json
{
  "token": "eyJ...",
  "template_name": "Commercial Invoice",
  "template_code": "doc_commercial_invoice",
  "variables": [
    { "name": "invoice_no", "example": "{{invoice_no}}", "required": false }
  ]
}
```
*Note*: This pushes the template schema directly into the Waka ERP's master data system.

---

## Chapter 10: Security and CORS Implementations

### 10.1 CORS Strategy
The API Gateway enforces strict origin policies:
```javascript
const allowedOrigins = [
  process.env.CORS_ORIGIN, 'http://localhost:3000', 'http://localhost:5173'
];
```

### 10.2 Rate Limiting
To prevent abuse on the Waka integration endpoints, an in-memory Map tracks IP requests:
- `/api/waka/validate-entry`: Limited to 60 requests per minute.
- `/api/waka/save-template`: Limited to 20 requests per minute.

---

## Chapter 11: Scalability and Memory Management

### 11.1 Puppeteer Memory Leaks
Chromium is incredibly memory-intensive. The PDF service uses a `try...finally` block to guarantee `browser.close()` is called, even if the rendering throws an error. Zombie Chrome processes will rapidly exhaust server RAM.

### 11.2 Frontend DOM Overload
Rendering 500 absolute-positioned `div` elements triggers heavy browser reflows. The `TemplateEditor.jsx` utilizes `React.memo` and highly targeted state updates to prevent the entire canvas from re-rendering when a single box is dragged.

---
*End of Document. Refer to standard Waka ERP architectural guidelines for deployment topologies.*
