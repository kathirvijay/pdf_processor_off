# DocCanvas (PDF Processor) Setup Guide

This document provides a complete, step-by-step guide to setting up the project from scratch, including the database, backend, and frontend.

## Prerequisites
- **Node.js** (v18 or higher recommended)
- **PostgreSQL** (v13 or higher recommended)
- **pgAdmin** or another PostgreSQL database client
- **Python** (v3.0 or higher required for PDF cell extraction)

---

## 1. Database Setup

The database utilizes a specific schema (`doccanvas`) to securely organize all tables.

### Step 1.1: Create the User and Database
1. Open **pgAdmin** and connect to your default PostgreSQL server.
2. Right-click on your default database (usually `postgres`) and open the **Query Tool**.
3. Open the `Sql/1_create_database.sql` file and run the entire script. This creates the user `doccanvas_user` and the database `doccanvas`.

### Step 1.2: Create the Schema, Tables, and Permissions
1. In the pgAdmin left sidebar, find your newly created **`doccanvas`** database. 
2. **Right-click specifically on `doccanvas`** and open a new **Query Tool**. (This ensures you are connected to the right database).
3. Open the `Sql/2_create_schema_and_tables.sql` file and run the entire script. 
4. This script will automatically:
   - Create the `doccanvas` schema.
   - Grant full permissions to `doccanvas_user`.
   - Create all 5 foundational tables (`users`, `standardized_templates`, `template_designs`, `templates`, `generated_pdfs`).

### Step 1.3: Seed Dummy Data (For Admin Panel)
1. Stay in the `doccanvas` Query Tool.
2. Open and run the `Sql/seed_admin_data.sql` script.
3. This populates all tables with mock templates, designs, and generated PDFs so the Admin Panel has data to display immediately.

### Step 1.4: Verify the Setup
1. Stay in the `doccanvas` Query Tool.
2. Open and run the `Sql/verify.sql` script. 
3. This script will run comprehensive checks to prove the schema, tables, columns, and foreign keys were successfully created.

---

## 2. Backend Setup

The backend handles template generation, PDF manipulation, and database connections.

### Step 2.1: Environment Variables
1. Navigate to the `backend` folder.
2. You will see a file named `.env.example`. Make a copy of this file and rename it to **`.env`**.
3. Open the `.env` file and ensure the database credentials match what you set in Step 1.1:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=doccanvas
   DB_USER=doccanvas_user
   DB_PASSWORD=admin@123
   ```

### Step 2.2: Install Dependencies
1. Open a terminal (Command Prompt, PowerShell, or VSCode Terminal).
2. Navigate to the backend directory:
   ```bash
   cd D:\java\pdf_processor_off\backend
   ```
3. Install the required Node packages:
   ```bash
   npm install
   ```

### Step 2.3: Install Python (If Not Installed)
If your system does not already have Python installed, you must install it for the PDF machine-vision features to work:
1. Download Python 3.x from the [official Python website](https://www.python.org/downloads/).
2. **CRITICAL STEP**: When running the installer, you **MUST** check the box at the bottom that says **"Add python.exe to PATH"** (or "Add Python to environment variables").
3. Click "Install Now" and finish the setup.
4. Restart your terminal completely before proceeding.

### Step 2.4: Install Python Dependencies
1. Navigate to the backend scripts directory:
   ```bash
   cd D:\java\pdf_processor_off\backend\scripts
   ```
2. Install the required Python packages:
   ```bash
   pip install -r requirements.txt
   ```
   *(This installs `PyMuPDF` which is required for extracting tables and form fields from PDFs).*

### Step 2.5: Start the Backend Server
1. Navigate back to the `backend` directory if you aren't already there:
   ```bash
   cd D:\java\pdf_processor_off\backend
   ```
2. Run the development server:
   ```bash
   npm run dev
   ```
3. You should see logs confirming that the Gateway, Template Service, PDF Service, and CSV Service have all successfully started and connected to the database.

---

## 3. Frontend Setup

The frontend is a React application built with Vite.

### Step 3.1: Install Dependencies
1. Open a **new** terminal window.
2. Navigate to the frontend directory:
   ```bash
   cd D:\java\pdf_processor_off\frontend
   ```
3. Install the required Node packages:
   ```bash
   npm install
   ```

### Step 3.2: Start the Frontend Server
1. In the frontend terminal, run:
   ```bash
   npm run dev
   ```
2. The terminal will output a local URL (usually `http://localhost:5173`).

---

## 4. Easy User Access

Once both the Backend and Frontend servers are running:
1. Open your web browser (Chrome, Edge, Firefox, etc.).
2. Navigate to **`http://localhost:5173`** (or whichever port Vite gave you in Step 3.2).
3. You can now use the DocCanvas application to visually design PDF templates and map your data! 

*(Note: To stop the servers when you are done working, go to your terminal windows and press `Ctrl + C`.)*
