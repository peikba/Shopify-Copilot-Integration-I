# Shopify Integration for Business Central

This AL extension enables Business Central to integrate with Shopify's API to import orders automatically.

## Features

- **Automated Order Import**: Retrieve orders from Shopify API and create Sales Orders in Business Central
- **Secure Configuration**: Encrypted password storage for API credentials
- **Status Filtering**: Import orders based on status (Open, Closed, Cancelled, Any, or blank)
- **Job Queue Support**: Can be scheduled to run automatically via job queue
- **Customer Management**: Automatically creates customers if they don't exist
- **Order Tracking**: Tracks last import date/time and order number

## Components

### File Structure
The extension follows Microsoft's AL best practices for file naming and structure:

```
src/
├── Table/
│   └── ShopifySetup.Table.al
├── Enum/
│   └── ShopifyOrderStatus.Enum.al
├── Page/
│   └── ShopifySetup.Page.al
└── Codeunit/
    ├── ShopifyOrderImport.Codeunit.al
    ├── ShopifyHTTPClient.Codeunit.al
    └── ShopifyJSONHelper.Codeunit.al
```

### Tables
- **Shopify Setup (83100)**: Stores API configuration and import tracking

### Enums
- **Shopify Order Status (83100)**: Order status filter options

### Pages
- **Shopify Setup (83100)**: Configuration page for the integration

### Codeunits
- **Shopify Order Import (83100)**: Main import logic
- **Shopify HTTP Client (83101)**: HTTP communication with Shopify API
- **Shopify JSON Helper (83102)**: JSON parsing utilities

## Setup Instructions

1. **Open Shopify Setup Page**
   - Search for "Shopify Setup" in Business Central
   - The page will open with a singleton record

2. **Configure API Settings**
   - **API Endpoint**: Enter your Shopify store's API endpoint (must start with https://)
     - Example: `https://your-store.myshopify.com/admin/api/2024-01`
   - **API User ID**: Enter your Shopify API key
   - **API Password**: Enter your Shopify API password (will be encrypted automatically)
   - **Web Order Status Filter**: Select which orders to import
     - **Blank**: Only orders with no status
     - **Open**: Only open orders
     - **Closed**: Only closed orders
     - **Cancelled**: Only cancelled orders
     - **Any**: Import all orders regardless of status

3. **Test the Import**
   - Click the "Import Orders" action on the Shopify Setup page
   - The system will import orders and display a message with the count

4. **Schedule Automatic Import (Optional)**
   - Create a Job Queue Entry
   - Set Object Type to "Codeunit"
   - Set Object ID to "83100"
   - Set the recurrence pattern as needed

## How It Works

### Order Import Process
1. Retrieves orders from Shopify API using the configured endpoint
2. Filters orders based on the status filter setting
3. For each order:
   - Checks if it already exists (by External Document No.)
   - Creates or finds the customer by email
   - Creates a Sales Order Header
   - Creates Sales Lines for each line item
   - Updates import tracking information

### Customer Handling
- Searches for existing customers by email address
- Creates new customers automatically with billing address information
- Populates: Name, Email, Address, City, Postal Code, Country, Phone

### Item Matching
- Attempts to match items by SKU (checks Vendor Item No. field first, then Item No.)
- If no match found, creates a non-inventory line with the product description

### Order Data Mapping
- **External Document No.**: Shopify order name (e.g., "#40776")
- **Order Date**: Shopify created_at date
- **Currency**: Shopify order currency
- **Lines**: Quantity, Unit Price from Shopify line items

## API Authentication

The extension uses Basic Authentication with the Shopify API. You'll need:
- **API Key** (User ID): Generated in Shopify Admin
- **API Password**: Generated in Shopify Admin

The password is stored in an encrypted format in the database.

## Object IDs

This extension uses ID range: **83100 - 83149**

- Tables: 83100
- Pages: 83100
- Codeunits: 83100-83102
- Enums: 83100

## Technical Notes

- Follows Microsoft AL coding best practices
- Uses proper naming conventions (PascalCase for objects)
- Includes comprehensive XML documentation
- Implements proper error handling
- Uses TextEncoding UTF8 for all text operations
- Compatible with Business Central 27.0 and later

## Shopify API Documentation

For more information about Shopify's Orders API, visit:
https://shopify.dev/docs/api/admin-rest/2024-01/resources/order

## Support

For issues or questions, contact: Bech-Andersen Consult ApS

## License

Copyright © 2026 Bech-Andersen Consult ApS
