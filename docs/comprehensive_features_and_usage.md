# PDF Processor Off: Comprehensive Features and Usage Manual

**Document Version 2.0**
*Extensive 15-Page Reference Guide for End-Users and Administrators*

---

## Chapter 1: Introduction and Scope

### 1.1 What is PDF Processor Off?
"PDF Processor Off" is a highly specialized, single-page web application built to facilitate the rapid creation, binding, and rendering of dynamic PDF documents. It acts as an offshoot or "satellite" to the primary `pdf_processor` platform. By operating without a heavy authentication frontend and directly interfacing with the core PostgreSQL database and generation microservices, it provides a frictionless WYSIWYG (What You See Is What You Get) editing experience.

### 1.2 Target Audience
This platform is designed for:
- **Logistics Operators**: Designing dynamic Bills of Lading, Air Waybills, and Packing Lists.
- **Finance Teams**: Creating Commercial Invoices, Quotations, and Purchase Orders.
- **System Integrators**: Mapping Waka ERP data endpoints directly to visual representations.

### 1.3 Key Philosophies
1. **Absolute Precision**: A pixel on the screen equals a point on the printed PDF.
2. **Data Separation**: The design (Template) is completely decoupled from the content (JSON Payload).
3. **Infinite Pagination**: Documents grow organically based on the volume of data injected into them.

---

## Chapter 2: System Prerequisites and Configuration

### 2.1 Environmental Setup
Before utilizing the editor, the underlying infrastructure must be operational. The application relies on Node.js microservices and a Vite-powered React frontend.

**Backend Configuration (`backend/.env`)**
The application requires connection strings to the central `pdf_processor` database:
```env
DB_NAME=pdf_processor
DB_USER=postgres
DB_PASSWORD=secret
DB_HOST=127.0.0.1
DB_PORT=5432
STATIC_USER_ID=b5f8c8d2-4321-... 
PYTHON_PATH=/usr/bin/python3
```
*Note*: The `STATIC_USER_ID` is a critical bypass mechanism. It attributes all template creations to a single master account when Waka JWT authentication is not present.

### 2.2 Python Requirements (For PDF Extraction)
For the PDF Machine Vision Importer to function, Python must be installed and configured:
1. Ensure **Python 3.0+** is installed on your system.
2. Navigate to the `backend/scripts` directory.
3. Run `pip install -r requirements.txt` (or `pip install pymupdf`) to install the required dependencies.

### 2.3 Bootstrapping the Services
To start the ecosystem:
1. **Backend Layer**: Navigate to the `backend/` directory. Run `npm run dev`. This concurrently launches:
   - API Gateway (Port 5000)
   - Template Service (Port 5002)
   - PDF Render Service (Port 5003)
   - CSV Parser Service (Port 5004)
2. **Frontend Layer**: Navigate to the `frontend/` directory. Run `npm run dev`. Open `http://localhost:5173`.

---

## Chapter 3: The Workspace Environment

The user interface is meticulously divided into focused zones.

### 3.1 The Top Navigation Controller
The persistent header bar is your command center.
- **Template Selector Dropdown**: Switch rapidly between saved templates.
- **Template Name Input**: Click to rename the active template. Names are sanitized for database storage.
- **Format Controllers**: 
  - **Size**: Toggle between A4, A3, and A5.
  - **Orientation**: Switch between Portrait and Landscape. The engine mathematically repositions all boxes to maintain proportional layout when the aspect ratio changes.
- **Action Buttons**: `Save` (writes to Postgres) and `Create PDF` (triggers Puppeteer render).

### 3.2 The Accordion Sidebar
The left panel utilizes an accordion structure to maximize canvas space.
- **Global Padding**: Define the absolute margins for the document (Top, Bottom, Left, Right). 
- **Demo Data (JSON)**: A live-updating JSON text area used to inject mock data into the canvas placeholders.
- **Import Modules**: Interfaces for uploading CSV layouts, PDF backgrounds, or raw HTML snippets.
- **Box Library**: The repository of draggable elements (Text, Logo, Table, Container).
- **Properties**: A context-sensitive panel that updates based on the currently selected Box.

---

## Chapter 4: Canvas Mechanics and Page Management

### 4.1 The Infinite Canvas
Unlike standard editors, the canvas is unbounded vertically. 
- A standard A4 Portrait page is rendered at `794px width` by `1123px height`.
- If you place a box at `Y: 1200`, the canvas automatically draws a page-break and renders a second visual page.

### 4.2 Rulers and Alignment Guides
Professional documents require millimeter precision.
- **Dynamic Rulers**: Displayed in standard increments on the top and left axes.
- **Draggable Guides**: Click the small arrows on the rulers and drag them into the canvas. This creates infinite blue guide lines.
- **Snap-to-Grid**: When dragging a box near a guide line or the edge of another box, it magnetically "snaps" into place, ensuring perfect columnar alignment.

### 4.3 Outline Modes
To assist in debugging complex grid layouts, the top bar offers an Outline Toggle:
- **None**: Shows exactly what will print.
- **Template Outline**: Draws a red border around the absolute boundaries of the page.
- **Box Outline**: Draws a faint dashed line around every invisible box, helping you locate empty text elements.

---

## Chapter 5: Tools and Box Components

Everything on the canvas is an instance of a `Box`.

### 5.1 The Text Box
The atomic unit of the editor.
- **Behavior**: Absolute positioning. Text is rendered starting from the top-left coordinate.
- **Snapping**: Double-clicking a text box causes it to automatically calculate the distances to the nearest boxes (Left, Right, Top, Bottom) and expand to touch their borders. This allows users to build perfect spreadsheet-like grids instantly.

### 5.2 The Image / Logo Box
Designed for company branding.
- **Configuration**: Set the `Field Name` to `company_logo`. In the Demo Data, provide a Base64 string or a public URL.
- **Rendering**: The box enforces `object-fit: contain`, ensuring the logo is never stretched or distorted, regardless of the box's drawn dimensions.

### 5.3 The Data Table Box
A specialized, complex box used for rendering lists.
- **Static vs Dynamic**: A static table is a fixed grid (e.g., 3x3). A dynamic table binds to a JSON array and grows infinitely.
- **Configuration**: Uses a dedicated pop-up modal to define Column Count, Header Names, and JSON Key bindings.

### 5.4 The Container Box
Used for nested layouts.
- Containers allow you to drag elements inside them. If the container moves, all children move. This is heavily utilized when importing raw HTML structures that rely on `div` nesting.

---

## Chapter 6: Text Box Formatting and Layout

When a box is selected, the Properties Panel activates.

### 6.1 Logical Bindings
- **Label Name**: A friendly name (e.g., "Vessel Name").
- **Field Name**: The exact JSON key (e.g., `vessel_voyage`).

### 6.2 The Content Field
The heart of data injection.
- You can type static text: `Terms: Freight Prepaid`.
- You can use Mustache-style placeholders: `{{vessel_voyage}}`.
- You can combine them: `Vessel / Voyage: {{vessel_name}} / {{voyage_number}}`.

### 6.3 Typography Options
- **Font Size**: Adjustable from 6 to 72. 
- **Font Family**: Standard web-safe fonts. Note: The exact font must be installed on the backend server that runs the PDF generation, otherwise Puppeteer will fall back to system defaults.
- **Font Weight & Color**: Standard HEX pickers and weight dropdowns.
- **Alignment**: Left, Center, Right, and Justify support.

### 6.4 Smart Borders
A massive problem in visual grid builders is "double borders" (where the bottom border of Box A touches the top border of Box B, creating a 2px thick line).
- The engine runs a collision-detection algorithm on every render. If it detects two boxes touching within an 8px threshold, it automatically disables the overlapping border, ensuring a clean 1px grid across the entire document.

---

## Chapter 7: Advanced Data Table Mechanisms

Logistics documents are defined by their item lists. The Data Table engine is engineered to handle massive, multi-page lists flawlessly.

### 7.1 Dynamic Row Generation
When a table is configured as dynamic, it listens to a specific array in the JSON payload (e.g., `items`). If `items` has 50 entries, the table attempts to draw 50 rows.

### 7.2 The Pagination Engine
If the 50 rows exceed the vertical height of the A4 page:
1. The engine calculates how many rows fit in the remaining space on Page 1.
2. It visually "breaks" the table.
3. It creates Page 2, re-draws the Table Headers, and continues the list.
4. Any static boxes (like a "Total Value" box) placed *below* the table on Page 1 are automatically calculated and pushed down to the very end of the list on Page X.

### 7.3 Attached List Mode (ALM)
In many industries, if a list is too long, the main document should not span 5 pages. Instead, it should say "As Per Attached List".
- **Threshold**: You can configure a threshold (e.g., 3 rows).
- **Execution**: If the data exceeds 3 rows, Page 1 of the PDF will shrink the table to 1 row containing the text "Find details in attached list". 
- **Annex Generation**: The actual data table is pushed entirely to Page 2, functioning as a dedicated annex.

---

## Chapter 8: Data Binding and JSON Parsing

### 8.1 The Demo Data Console
The application provides a real-time interpreter for testing logic.
```json
{
  "document_no": "BOL-998877",
  "issue_date": "2026-05-11",
  "shipper_details": "Oceanic Freight Ltd.\n123 Port Rd\nMiami, FL",
  "items": [
    { "marks": "N/M", "qty": 10, "desc": "Electronic Goods", "weight": "1500kg" },
    { "marks": "PO-112", "qty": 5, "desc": "Spare Parts", "weight": "250kg" }
  ]
}
```

### 8.2 Real-time Resolution
As you type in the Demo Data panel, the React state immediately parses the JSON.
- Multiline strings (`\n`) are automatically converted to vertical text wrapping.
- Table arrays trigger the recalculation of the Pagination Engine instantly, adding or removing visual pages on the fly.
- If a value evaluates to `null` or `undefined`, the placeholder gracefully disappears to prevent `{{variable}}` from printing on final documents.

---

## Chapter 9: Document Import and Extraction

Creating grids from scratch is tedious. The platform provides automated ingestion.

### 9.1 CSV Importer
Users can map a document in Excel and upload the `.csv`.
- **Columns**: `Field Name`, `Left`, `Top`, `Width`, `Height`.
- The CSV service parses this and instantly populates the canvas with properly sized and named boxes.

### 9.2 PDF Machine Vision Importer
If a user has a blank PDF form (like an industry-standard FIATA Bill of Lading):
1. The user uploads the PDF.
2. The Gateway routes it to a Python microservice running `PyMuPDF`.
3. The script scans the binary for `rect` and `line` operators, finding intersecting vector lines to discover the table cells.
4. It extracts text blocks to identify labels within those cells.
5. It returns a fully formed JSON array of React Boxes. The canvas instantly transforms into a fully editable, perfectly aligned replica of the uploaded PDF.

---

## Chapter 10: Saving, Exporting, and Waka Synchronization

### 10.1 Saving to PostgreSQL
Clicking `Save` initiates the persistence cycle.
- The `TemplateEditor` serializes the hundreds of box objects into a massive JSON structure (`settings` and `pages`).
- It scans all `fieldName` properties to generate a `template_key_value` dictionary. This dictionary tells the backend exactly what data this specific template requires to function.
- It triggers an Upsert query via the Template Service.

### 10.2 Waka Integration
If authenticated via Waka (`?token=...`), an additional network request fires.
- The template metadata, including the `template_code` and the `template_key_value` schema, is posted to the Waka Master Data Integration API.
- This allows the central Waka ERP to discover the template and programmatically map its own database fields to the template's required variables.

### 10.3 PDF Generation
When `Create PDF` is clicked:
- A payload containing `{ templateId, demoData }` is sent to the PDF Service.
- The service injects the data into the JSON layout, builds a literal HTML DOM in memory, and commands headless Chromium (Puppeteer) to take a high-resolution print snapshot.
- A binary PDF buffer is downloaded to the client browser.

---

## Chapter 11: Real-World Use Cases

### 11.1 The Bill of Lading (BOL)
- **Challenge**: BOLs have incredibly strict grid layouts and variable-length item lists.
- **Solution**: Use the PDF Importer to map the blank FIATA BOL. Use Double-Click Snapping to ensure no double borders. Set the main table to Dynamic Mode with an Attached List threshold of 5.

### 11.2 The Commercial Invoice
- **Challenge**: Requires logos, multiline addresses, and total calculations at the bottom.
- **Solution**: Use the Logo box for branding. Place a Static Box for "Total USD" *below* the dynamic items table. The Pagination Engine will guarantee the Total USD box is always pushed to the very bottom of the invoice, regardless of how many items are purchased.

---

## Chapter 12: Troubleshooting User Scenarios

### 12.1 Boxes are Overlapping on Print
- **Cause**: Absolute positioning allows elements to overlap if placed carelessly.
- **Fix**: Turn on `Outline Mode -> Box Outline` to see invisible boundaries. Ensure boxes are snapped edge-to-edge.

### 12.2 Text is Cut Off Horizontally
- **Cause**: The text string is a single unbroken word (no spaces) or the box is too narrow.
- **Fix**: Enable text wrapping or expand the width of the box.

### 12.3 API Gateway 502 / Proxy Errors
- **Cause**: The downstream microservices (Port 5002, 5003) have crashed or were not started.
- **Fix**: Check the terminal running the backend. Look for `EADDRINUSE` (port conflict) or missing `dotenv` configurations. Restart via `npm run dev`.

---
*End of Document.*
