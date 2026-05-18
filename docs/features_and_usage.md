# PDF Processor Off - Features and Usage Guide

## 1. Introduction
"PDF Processor Off" is a lightweight, single-page web application designed to create and manage PDF templates visually. It operates as a satellite application to the main `pdf_processor` backend, reusing the same PostgreSQL database. Because it is a reduced version, it does not have a complex login system—it either relies on a static user ID in the database or authenticates via Waka JWT tokens. 

The primary goal of the tool is to allow users to drag-and-drop text boxes and data tables onto a virtual canvas, bind them to JSON data using placeholders, and generate high-fidelity PDF documents.

---

## 2. Core Features

### 2.1. Visual Drag-and-Drop Template Editor
- **Interactive Canvas**: An intuitive workspace where you can visually arrange document elements.
- **Multiple Page Sizes**: Support for standard page sizes including A4, A3, and A5.
- **Orientation Control**: Easily switch between Portrait and Landscape layouts.
- **Box Library**: Drag predefined elements (Text Boxes, Tables, Containers, Images/Logos) directly onto the canvas.
- **Precise Alignment**: Includes rulers, draggable alignment guides, and snap-to-grid features.
- **Outline Modes**: Toggle visual borders around boxes to debug layouts or create structured grid templates.

### 2.2. Import Capabilities
To speed up template creation, you can import existing document structures:
- **CSV Import**: Upload a CSV file containing field names, coordinates (Left, Top, Right, Bottom / Width, Height), and default contents. The system instantly translates this into a canvas layout.
- **PDF Background Setup**: (Requires Python backend setup) Upload a background PDF. The backend utilizes PyMuPDF to extract tables, vector lines, and text blocks to align and map interactive boxes automatically over the original PDF structure.
- **HTML Import**: Paste raw HTML, and the system attempts to convert basic structural elements into canvas boxes.

### 2.3. Data Binding & Dynamic Tables
- **Placeholders**: Text boxes support variable injection using the `{{variable_name}}` syntax. 
- **Demo Data Preview**: A dedicated panel allows you to paste raw JSON data. The canvas will immediately resolve the placeholders and display the real content.
- **Dynamic Data Tables**: When bound to an array of data, tables automatically expand. If the rows exceed the page height, the table seamlessly spans across multiple generated pages.

### 2.4. Waka Integration
- **Token Validation**: The application can secure entry by validating a Waka JWT token passed via the URL, checking the user's company and roles.
- **Template Synchronization**: Templates created here can be saved and synchronized directly back into Waka's master data integration services.

### 2.5. High-Fidelity PDF Generation
- **Puppeteer Rendering**: The backend uses headless Chrome (Puppeteer) to render the exact visual representation of the template with the injected data, ensuring the downloaded PDF looks identical to the editor preview.

---

## 3. How to Use the Application

### Step 1: Starting the Application
1. **Python Setup (Required for PDF Machine Vision Import)**: Ensure Python 3.0+ is installed. Navigate to the `backend/scripts` directory and run `pip install -r requirements.txt`.
2. Start the backend by navigating to the `backend` folder and running `npm run dev`. This spins up the API Gateway (5000), Template Service (5002), PDF Service (5003), and CSV Service (5004).
3. Start the frontend by navigating to the `frontend` folder and running `npm run dev`.
4. Open the provided Localhost URL (e.g., `http://localhost:5173`).

### Step 2: Creating a New Template
1. Upon loading, click **"Create New Template"** or select an existing one from the dropdown in the top navigation bar.
2. Configure the **Page Size** (e.g., A4) and **Orientation** in the top navigation.
3. Open the **Box Library** from the left sidebar. Drag a "Text Box" or "Table" onto the white canvas.

### Step 3: Configuring Elements
1. Click on the box you just placed on the canvas to select it.
2. Open the **Properties** panel on the left sidebar.
3. Set the **Field Name** (e.g., `invoice_number`).
4. Set the **Content**. If you want it to be dynamic, use `{{invoice_number}}`.
5. Adjust font size, weight, alignment, and box borders as needed.

### Step 4: Importing a Layout (Optional)
If you have a CSV defining your layout:
1. Open the **CSV Import** panel.
2. Select your file. The system will read the X/Y coordinates and create the boxes automatically.

### Step 5: Testing with Demo Data
1. Open the **Demo Data (JSON)** panel in the left sidebar.
2. Paste a JSON object that matches your placeholders. Example:
   ```json
   {
     "invoice_number": "INV-2026-001",
     "customer_name": "Acme Corp"
   }
   ```
3. The canvas will instantly update, replacing `{{invoice_number}}` with `INV-2026-001`.

### Step 6: Saving and Generating the PDF
1. **Save**: Click the **Save** button in the top navigation. Give your template a name. This stores it in the PostgreSQL database.
2. **Create PDF**: Click the **Create PDF** button. The frontend will send the template ID and your Demo Data to the backend. The backend will render the PDF and prompt your browser to download the final document.
