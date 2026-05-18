# PDF Processor Off - Comprehensive Features and Usage Manual

**Version 1.0**

---

## 1. Executive Summary & Purpose

"PDF Processor Off" is an advanced, lightweight, single-page web application designed for creating, managing, and generating dynamic PDF templates visually. Designed as a specialized satellite application to the main `pdf_processor` platform, this system bypasses complex user authentication layers to focus purely on rapid template creation and high-fidelity PDF output. 

By operating directly on a shared PostgreSQL database and communicating with specialized backend microservices, the tool allows logistics, freight forwarding, and commercial operators to visually map out complex documents—such as Bills of Lading, Commercial Invoices, and Quotations—without writing HTML or CSS.

The defining characteristic of this application is its **WYSIWYG (What You See Is What You Get)** editor, which perfectly matches the generated PDF byte-for-byte using a headless Chromium engine. This manual serves as an exhaustive guide to every feature, configuration, and technical interaction within the platform.

---

## 2. Architecture and Technologies

The application is structured into a modern decoupled architecture. Understanding this architecture is crucial for leveraging its full potential and troubleshooting issues.

### 2.1. Frontend (React + Vite)
The user interface is built entirely as a Single Page Application (SPA) using React. 
- **State Management**: The application handles complex state (hundreds of boxes, their coordinates, and real-time drag-and-drop metrics) entirely in-memory using React Hooks (`useState`, `useMemo`, `useEffect`).
- **CSS Architecture**: Uses vanilla CSS (`TemplateEditor.css`) with specific print media queries that map screen pixels to printable points.
- **Dynamic Layout Engine**: Calculates table heights dynamically in real-time. If a table receives 50 rows of JSON data, the frontend calculates exactly how many pages are needed and renders the pagination visually on the canvas.

### 2.2. Backend Microservices (Node.js)
The backend is split into multiple concurrent services to isolate workloads:
1. **API Gateway (Port 5000)**: The single entry point for the frontend. It manages rate limiting, CORS, Waka JWT validation, and proxies requests to downstream services.
2. **Template Service (Port 5002)**: The CRUD interface for the PostgreSQL database. It saves the JSON structure of the templates and extracts key-value parameter pairs automatically.
3. **PDF Service (Port 5003)**: The generation engine. It receives a template ID and a JSON payload, constructs an invisible HTML DOM identical to the frontend canvas, and uses Puppeteer to "print" it to a binary PDF.
4. **CSV Service (Port 5004)**: A utility service that parses uploaded CSV structures and converts them into canvas box coordinates.

### 2.3. Python Integration (PyMuPDF)
For advanced layout importing, the backend relies on a Python script (`detect_template_cells.py`) using the `PyMuPDF` library. When a user uploads a PDF, the script analyzes the vector lines (rectangles, strokes) and text blocks to automatically recreate the grid of the document as interactive React boxes.

---

## 3. Getting Started & Installation

### 3.1. Environment Configuration
The backend requires a `.env` file to map to the existing database.
```env
DB_NAME=pdf_processor
DB_USER=postgres
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
STATIC_USER_ID=uuid-of-static-user
PYTHON_PATH=C:\Path\To\python.exe
```
*Note on `STATIC_USER_ID`: Since this offshoot app has no login screen, it binds all created templates to this specific user ID in the database.*

### 3.2. Python Prerequisites (For PDF Extraction)
For the advanced PDF Import (machine vision) feature to work, Python and `PyMuPDF` are required:
1. Ensure **Python 3.0+** is installed on your system.
2. Navigate to the `backend/scripts` directory.
3. Run `pip install -r requirements.txt` (or `pip install pymupdf`) to install the required Python packages.

### 3.3. Starting the System
1. **Backend**: Navigate to the `backend` folder and run `npm install`, followed by `npm run dev`. You will see the Gateway, Template Service, PDF Service, and CSV service start simultaneously.
2. **Frontend**: Navigate to the `frontend` folder, run `npm install`, and then `npm run dev`. The Vite server will typically start on `http://localhost:5173`.

### 3.4. Authentication Methods
- **Local Dev Mode**: Operates freely with the static user ID.
- **Waka Integration Mode**: If the URL contains `?token=eyJ...`, the React `WakaEntryGuard` intercepts the load, verifies the JWT signature against the Gateway, and extracts the `company_id`.

---

## 4. The Core Editor Interface

The workspace is divided into three primary zones: The Top Navigation Bar, the Left Sidebar, and the Infinite Canvas.

### 4.1. Top Navigation Bar
- **Template Name**: An editable text field. This is the official name stored in the database.
- **Page Size Dropdown**: Select `A4`, `A3`, or `A5`. Changing this dynamically recalculates the canvas dimensions (e.g., A4 is `794px` by `1123px`).
- **Orientation Toggle**: Switches between `Portrait` and `Landscape`. When toggled, an algorithm scales and repositions all existing boxes proportionally to fit the new aspect ratio.
- **Save Button**: Persists the template to the database.
- **Create PDF**: Triggers the Puppeteer rendering engine using the active layout and the currently loaded Demo Data.

### 4.2. Left Sidebar (Accordion Panels)
The sidebar uses an accordion design to manage screen space. 
- **Global Padding**: Adjust the Top, Right, Bottom, and Left margins of the entire document.
- **Template Settings**: Configure outline modes to see invisible borders, and set global font families.
- **Demo Data (JSON)**: A crucial panel for testing variables.
- **Import Panels**: dedicated panels for CSV, PDF, and HTML.

### 4.3. The Canvas Area
The canvas is a 1:1 representation of the final PDF. 
- **Title Area**: A reserved space at the very top (90px) for the Document Title.
- **Pages**: As elements or data tables exceed the vertical height of a single page, the canvas visually splits, showing a page break gap, simulating how the printer will cut the pages.

### 4.4. Rulers, Guides, and Alignment
- **Dynamic Rulers**: Displayed on the top and left edges.
- **Draggable Guides**: You can pull arrows from the rulers to drop persistent vertical and horizontal blue guide lines onto the canvas. This is critical for aligning columns perfectly.
- **Snap-to-Grid**: By default, moving boxes near a guide or another box will "snap" them into perfect pixel alignment, ensuring professional, uniform tables.

---

## 5. Box Elements and The Library

Everything on the canvas is a "Box". A box is an absolute-positioned `div` with specific X/Y coordinates, a defined width and height, and a set of styling properties.

### 5.1. The Text Box
The most common element. It is used for static labels (e.g., "Shipper:") and dynamic values (e.g., `{{shipper_name}}`).
- **Behavior**: The text is fixed to the top-left of the box with padding.
- **Double-Click Snapping**: If you double-click a text box, it will automatically expand its width and height to touch the nearest adjacent boxes, instantly creating a seamless grid without double-borders.

### 5.2. The Logo / Image Box
- Represents an image. The content must be a placeholder that resolves to a Base64 image string or a publicly accessible URL, e.g., `{{company_logo}}`.
- The box ensures the image is scaled to fit within its boundaries while maintaining aspect ratio (object-fit: contain).

### 5.3. The Data Table Box
The most complex and powerful element in the system.
- **Static Mode**: A simple grid where you manually define the number of rows and columns. Good for fixed-size forms.
- **Dynamic Mode**: The table is bound to a JSON array. It will automatically generate as many rows as needed to display the array.

### 5.4. The Container Box
Used for grouping elements. It allows you to create a logical block of items that travel together. Useful for complex "Items" arrays where each item isn't a single table row, but rather a cluster of data (e.g., a header, a description paragraph, and a nested sub-table).

---

## 6. Configuring Elements (The Properties Panel)

When you click on any box in the canvas, the Properties Panel opens on the left. This is where you configure what the box actually *does*.

### 6.1. Identifiers
- **Label Name**: The human-readable name of the field (e.g., "Consignee").
- **Field Name**: The machine-readable JSON key (e.g., `consignee_name`).

### 6.2. Content and Placeholders
- **Static Content**: If you type "Terms and Conditions", that exact text prints on every PDF.
- **Dynamic Placeholders**: If you type `{{field_name}}`, the system will search the provided JSON payload at generation time for `field_name` and replace the text.
- **Mixed Content**: You can mix them: `Invoice No: {{invoice_number}}`.

### 6.3. Typography and Formatting
- **Font Size**: Ranging from 6pt to 72pt. The editor instantly scales the text to match the PDF output.
- **Font Family**: Select from standard web-safe fonts (Arial, Times New Roman, Courier) or custom loaded fonts.
- **Font Weight**: Normal, Bold, Bolder, Lighter.
- **Text Alignment**: Left, Center, Right, Justify.
- **Font Color & Background Color**: Supports HEX codes to match corporate branding.

### 6.4. Border Management
- **Border Toggle**: You can turn the border on or off completely.
- **Smart Borders**: When boxes touch each other (snapping), the system automatically calculates "Edge Visibility" to prevent double-thick borders where two boxes meet. This ensures clean, single-line spreadsheet grids.

---

## 7. Advanced Data Tables and Pagination

The system's crown jewel is its dynamic layout engine for Data Tables. Documents like Bills of Lading often have item lists that range from 1 item to 100 items.

### 7.1. Static vs. Dynamic Mode
In the Table Configuration panel, you can toggle a table to be "Dynamic Rows from Data". You must provide an array of `Column Keys` (e.g., `marks_and_numbers, description, weight`).

### 7.2. The Flow of Pagination
When you paste JSON data containing an array of 20 items:
1. **Effective Height Calculation**: The frontend calculates exactly how many pixels 20 rows will take (e.g., 28px header + 20 * 30px row height).
2. **Page Intersection**: It checks if this height pushes the table past the bottom margin of the first page.
3. **Splitting**: If it exceeds the page, it determines how many rows fit on Page 1. It then virtually "breaks" the table. 
4. **Subsequent Pages**: It creates Page 2, renders the table header again, and continues the rows.
5. **Pushing Sibling Elements**: Any static boxes (like "Total Weight" or "Signature") that were positioned *below* the table on Page 1 are automatically calculated and pushed down to the very end of the table, even if that is on Page 3.

### 7.3. Attached List Thresholds
In logistics, a standard practice is that if a list is too long, the first page simply says "AS PER ATTACHED LIST", and all items are moved to an annex.
- **Threshold**: By default, if the item count exceeds 3 (configurable), the system engages "Attached List Mode".
- **Page 1**: The table on page 1 shrinks to show only the header and a single large row reading "Find details in attached list".
- **Page 2+**: The full table begins on page 2.

---

## 8. Import Modules

To prevent the tedious process of building a 100-box grid from scratch, the system offers powerful import tools.

### 8.1. CSV Import
You can define your template in Excel and upload it.
**Required Columns**:
- `Field Name` (or `Parameter Name`, `Title`)
- Coordinates: Either `Left, Top, Right, Bottom` OR `Position X, Position Y, Width, Height`
- Optional: `Content`, `Font Size`, `Alignment`, `Background Color`.

The CSV Service reads this and injects an array of fully-formed boxes directly into the canvas.

### 8.2. PDF Import (Machine Vision)
If you have a blank PDF of the form you want to digitize:
1. Upload the PDF.
2. The Node.js backend saves it temporarily and spawns a Python process.
3. **PyMuPDF** scans the document for horizontal and vertical vector lines (`rects` and `lines`), detecting intersections to discover the table grid.
4. It also extracts text blocks to identify labels.
5. It returns a JSON structure mapping every cell in the PDF to an interactive React box.
6. The user now has a fully editable grid perfectly aligned to the original PDF.

### 8.3. HTML Import
You can paste raw HTML snippets (e.g., from an old web system). A regex and DOM parser will attempt to extract `div`s and `table`s, converting them into absolute-positioned boxes.

---

## 9. Data Binding & Preview

Building a template blind is difficult. The application provides a real-time data preview mechanism.

### 9.1. The Demo Data Panel
Located in the sidebar, this accepts raw JSON.
```json
{
  "shipper_name": "Global Freight Logistics Ltd.\n123 Ocean Drive, Suite 400\nMiami, FL 33132",
  "consignee": "Acme Manufacturing\n789 Industrial Way\nBerlin, Germany",
  "vessel_voyage": "MSC ISABELLA / V. 123W",
  "items": [
    { "marks": "N/M", "packages": "10 Pallets", "description": "ELECTRONIC GOODS", "weight": "2500 KG" },
    { "marks": "PO-998", "packages": "5 Cartons", "description": "SPARE PARTS", "weight": "150 KG" }
  ]
}
```

### 9.2. Instant Resolution
As soon as valid JSON is parsed:
1. The canvas scans all boxes.
2. Any box containing `{{shipper_name}}` immediately displays the multi-line string.
3. Any dynamic table bound to the `items` array instantly expands to show 2 rows.
4. If a value is missing or empty, the box behaves gracefully (either collapsing or hiding the raw `{{key}}` text to prevent ugly prints).

---

## 10. Saving and Synchronization

### 10.1. Database Storage
When "Save" is clicked:
1. The frontend creates a giant JSON object representing the `settings` (orientation, page size) and `pages` (the array of box configurations).
2. **Template Key-Value Extraction**: The frontend maps every `fieldName` to its respective `content` or placeholder to create a dictionary of required variables.
3. Sent to `POST /api/templates`. The Postgres database stores this in the `templates` table as a `jsonb` column.

### 10.2. Waka Integration
If the application was opened via a Waka JWT token, it implies integration with the Waka ERP.
- A background request is made to `/api/waka/save-template`.
- The template metadata, its unique `template_code`, and its required variable schema are pushed to Waka's Integration Service. This allows the Waka ERP to know what fields this PDF requires when the ERP triggers automated generations.

---

## 11. The PDF Generation Engine

The core philosophy is that the browser is the ultimate rendering engine.

### 11.1. The Payload
Clicking "Create PDF" sends the `templateId` and the current `Demo Data` to the PDF Service.

### 11.2. HTML Reconstruction
The PDF service does not use a PDF drawing library (like PDFKit or iText). Instead, it reconstructs the React DOM.
- It iterates through the boxes.
- It translates X/Y coordinates, Width/Height, and Properties into inline CSS `style="..."` attributes on absolute positioned `div` elements.
- It executes the exact same pagination and table-splitting logic that the frontend `TemplateEditor` uses, ensuring page breaks happen precisely where the user saw them.

### 11.3. Puppeteer Execution
- A headless instance of Chromium is launched via Puppeteer.
- The reconstructed HTML is injected into the headless browser.
- Web fonts are allowed to load.
- `page.pdf()` is invoked with `printBackground: true`, exact `width` and `height` matching the defined page size, and margins set to 0 (because the application handles padding internally).
- The resulting binary buffer is streamed to the user.

---

## 12. Best Practices & Troubleshooting

### 12.1. Handling Layout Overlaps
**Symptom**: Boxes are printing on top of each other.
**Solution**: The system uses absolute positioning. Ensure boxes do not overlap in the editor. Use the "Snap to Grid" and double-click expansion features to ensure boxes touch edge-to-edge perfectly rather than overlapping.

### 12.2. Table Splitting Issues
**Symptom**: A table is cutting text in half across a page break.
**Solution**: Ensure the `Row Height` in the table properties is high enough to accommodate the cell padding. The pagination engine calculates breaks mathematically based on row count multiplied by row height. If text wraps to a second line but the row height is configured for a single line, Puppeteer will cut it in half.

### 12.3. Missing Images / Logos
**Symptom**: Logos show as broken image links in the final PDF.
**Solution**: The headless Chromium instance must be able to resolve the URL. Do not use `localhost` URLs for images if the backend is running in a Docker container that cannot resolve the host's localhost. Prefer Base64 encoded strings or public CDN URLs for logos.

### 12.4. Proxy and Gateway Errors (502 / 503)
**Symptom**: "Template service unavailable" or "Proxy error" toasts appear.
**Solution**: The API Gateway (Port 5000) cannot reach the microservice. Verify that `npm run dev` in the `backend` folder successfully started all services. Ensure no other applications are occupying ports 5002, 5003, or 5004.

---
*End of Document. For further technical integrations, refer to the backend API documentation and Waka ERP standard operating procedures.*
