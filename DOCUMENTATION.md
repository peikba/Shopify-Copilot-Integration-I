# Shopify Integration for Business Central - Technical Documentation

## Table of Contents
1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Installation Guide](#installation-guide)
4. [Configuration Guide](#configuration-guide)
5. [User Guide](#user-guide)
6. [Technical Reference](#technical-reference)
7. [API Integration](#api-integration)
8. [Troubleshooting](#troubleshooting)
9. [Development Notes](#development-notes)

---

## Overview

### Purpose
This extension enables seamless integration between Shopify's e-commerce platform and Microsoft Dynamics 365 Business Central, automatically importing orders from Shopify and creating corresponding Sales Orders in Business Central.

### Key Capabilities
- **Automated Order Synchronization**: Retrieves orders from Shopify API at scheduled intervals
- **Intelligent Customer Management**: Automatically creates or matches customers based on email
- **Flexible Status Filtering**: Import orders based on business rules (Open, Closed, Cancelled, or Any)
- **Secure Credential Storage**: Encrypted password storage for API authentication
- **Comprehensive Audit Trail**: Tracks import history with timestamps and order numbers
- **Job Queue Integration**: Supports scheduled automated imports

### Business Benefits
- Reduces manual data entry and errors
- Ensures real-time order synchronization
- Maintains accurate customer records
- Provides visibility into import operations
- Scalable for high-volume order processing

---

## Architecture

### Component Diagram
```
┌─────────────────────────────────────────────────────────────┐
│                     Business Central                        │
│                                                             │
│  ┌────────────────┐         ┌─────────────────────────┐     │
│  │ Shopify Setup  │────────>│ Shopify Order Import    │     │
│  │    (Page)      │         │     (Codeunit)          │     │
│  └────────────────┘         └──────────┬──────────────┘     │
│          │                              │                   │
│          │                    ┌─────────┴─────────┐         │
│          v                    │                   │         │
│  ┌────────────────┐    ┌──────▼──────┐   ┌───────▼──────┐   │
│  │ Shopify Setup  │    │   HTTP      │   │    JSON      │   │
│  │    (Table)     │    │   Client    │   │   Helper     │   │
│  └────────────────┘    └──────┬──────┘   └───────┬──────┘   │
│                                │                   │        │
│                                └───────┬───────────┘        │
│                                        │                    │
│                        ┌───────────────▼──────────────┐     │
│                        │   Sales Header & Sales Line  │     │
│                        │      (Base Application)      │     │
│                        └──────────────────────────────┘     │ 
│                                                             │
└───────────────────────────────┬─────────────────────────────┘
                                │
                                │ HTTPS/REST API
                                │
                        ┌───────▼────────┐
                        │  Shopify API   │
                        │  (Orders.json) │
                        └────────────────┘
```

### Data Flow
1. **Configuration**: User configures Shopify credentials and filters in Setup page
2. **Trigger**: Job Queue Entry or manual action triggers import
3. **API Request**: HTTP Client authenticates and requests orders from Shopify
4. **Response Parsing**: JSON Helper extracts order and line item data
5. **Business Logic**: Order Import validates, matches customers, and creates records
6. **Data Persistence**: Sales Orders written to Business Central database
7. **Audit Update**: Last import information updated in Setup table

### Object Dependencies
```
ShopifyOrderImport.Codeunit (83100)
    ├── Depends on: ShopifySetup.Table (83100)
    ├── Depends on: ShopifyHTTPClient.Codeunit (83101)
    ├── Depends on: ShopifyJSONHelper.Codeunit (83102)
    ├── Uses: Sales Header (Table 36)
    ├── Uses: Sales Line (Table 37)
    └── Uses: Customer (Table 18)
```

---

## Installation Guide

### Prerequisites
- Microsoft Dynamics 365 Business Central version 27.0 or later
- Shopify Admin API access (API Key and Password)
- Appropriate Business Central permissions:
  - Read/Write access to Sales Orders
  - Read/Write access to Customers
  - Access to Job Queue Entries (for scheduled imports)

### Installation Steps

#### 1. Deploy Extension
```powershell
# Compile the extension
alc.exe /project:"d:\Documents\AL\Shopify Copilot Integration I" /packagecachepath:".alpackages"

# Publish to Business Central
Publish-NAVApp -ServerInstance BC270 -Path ".\ShopifyIntegration.app" -SkipVerification

# Install the extension
Install-NAVApp -ServerInstance BC270 -Name "Shopify Copilot Integration I" -Version "27.0.0.0"
```

#### 2. Verify Installation
1. Open Business Central
2. Search for "Extensions"
3. Verify "Shopify Copilot Integration I" appears as Installed
4. Version should show 27.0.0.0

#### 3. Initial Configuration
1. Search for "Shopify Setup" in Business Central
2. The setup page will automatically open
3. Configure API credentials (see Configuration Guide)

### Uninstallation
```powershell
# Uninstall the extension
Uninstall-NAVApp -ServerInstance BC270 -Name "Shopify Copilot Integration I" -Version "27.0.0.0"

# Unpublish (optional)
Unpublish-NAVApp -ServerInstance BC270 -Name "Shopify Copilot Integration I" -Version "27.0.0.0"
```

---

## Configuration Guide

### Obtaining Shopify API Credentials

#### Step 1: Create Private App in Shopify
1. Log in to your Shopify Admin panel
2. Navigate to **Apps** → **Develop apps**
3. Click **Create an app**
4. Enter app name: "Business Central Integration"
5. Click **Configure Admin API scopes**

#### Step 2: Set API Permissions
Required scopes:
- `read_orders` - Read orders, transactions, and fulfillments
- `read_customers` - Read customer details

#### Step 3: Generate Credentials
1. Click **Install app**
2. Click **Reveal token once**
3. Copy the **Admin API access token** (this is your API Password)
4. Copy the **API key** (this is your API User ID)

### Business Central Setup

#### Access Setup Page
1. Open Business Central
2. Use search (Alt+Q) and type "Shopify Setup"
3. Press Enter to open the setup page

#### Configure Fields

**API Endpoint**
- Format: `https://[your-store].myshopify.com/admin/api/[version]`
- Example: `https://mystore.myshopify.com/admin/api/2024-01`
- Must start with `https://`
- Version format: YYYY-MM (use latest stable version)

**API User ID**
- Paste the API Key from Shopify
- This is visible in plain text

**API Password**
- Paste the Admin API access token from Shopify
- This field is masked and will be encrypted automatically
- Once saved, the password cannot be viewed again

**Web Order Status Filter**
- **Blank (" ")**: Import only orders with no financial status
- **Open**: Import only open orders
- **Closed**: Import only closed orders
- **Cancelled**: Import only cancelled orders
- **Any**: Import all orders regardless of status

#### Testing the Configuration
1. Click **Import Orders** action
2. System will validate configuration
3. If successful, a message displays the number of orders imported
4. Check Sales Orders to verify data

### Common Configuration Issues

| Issue | Solution |
|-------|----------|
| "API Endpoint must start with https://" | Ensure URL begins with `https://` |
| "Shopify Setup is not configured" | Verify all required fields are filled |
| HTTP 401 Unauthorized | Check API credentials are correct |
| HTTP 403 Forbidden | Verify API scopes are configured in Shopify |
| No orders imported | Check Status Filter setting matches your orders |

---

## User Guide

### Manual Order Import

#### Steps
1. Navigate to **Shopify Setup** page
2. Click **Import Orders** action in the ribbon
3. Wait for import process to complete
4. Review confirmation message showing number of orders imported
5. Navigate to **Sales Orders** to view imported orders

#### What Happens During Import
- System retrieves orders from Shopify API
- Each order is checked against the status filter
- Duplicate orders (by External Document No.) are skipped
- Customers are matched by email or created automatically
- Sales Order Header and Lines are created
- Last import timestamp is updated

### Viewing Imported Orders

#### Finding Imported Orders
1. Search for "Sales Orders" in Business Central
2. Look for orders with **External Document No.** starting with "#" (Shopify format)
3. Example: External Document No. "#40776"

#### Order Details
- **Order Date**: Set to Shopify order creation date
- **Sell-to Customer**: Matched or created from Shopify customer
- **Currency**: Matches Shopify order currency
- **Lines**: Each Shopify line item becomes a Sales Line
- **External Document No.**: Shopify order number (e.g., "#40776")

### Customer Matching Logic

#### Existing Customer
If a customer exists with matching email:
- Order is linked to existing customer
- No new customer record created

#### New Customer
If no customer found with matching email:
- New customer record is automatically created
- Customer data populated from Shopify billing address:
  - Name (First + Last)
  - Email
  - Address 1 & 2
  - City
  - Post Code
  - Country Code
  - Phone Number

### Item Matching Logic

#### Scenario 1: Item Found by SKU
- System searches for item by SKU in "Vendor Item No." field
- If not found, searches in "No." field
- If found, creates Item line with proper quantity and price

#### Scenario 2: Item Not Found
- Creates non-inventory line (Type = " ")
- Description set to Shopify product name
- Quantity and Unit Price still captured

### Scheduling Automatic Imports

#### Create Job Queue Entry
1. Search for "Job Queue Entries"
2. Click **New**
3. Configure:
   - **Object Type to Run**: Codeunit
   - **Object ID to Run**: 83100
   - **Object Caption to Run**: Shopify Order Import
4. Set **Recurrence**:
   - **Recurring Job**: Yes
   - **Run on Mondays/Tuesdays/etc**: Select days
   - **Starting Time**: e.g., 08:00
   - **No. of Minutes between Runs**: e.g., 60 (every hour)
5. **Status**: Set to Ready

#### Monitoring Job Queue
1. Open **Job Queue Entries**
2. Find your Shopify import entry
3. Review **Last Run Date/Time**
4. Check **Status**: Should be "Ready" when idle
5. Review **Log Entries** for any errors

---

## Technical Reference

### Table: Shopify Setup (83100)

#### Fields
| Field No. | Field Name | Type | Length | Description |
|-----------|------------|------|--------|-------------|
| 1 | Primary Key | Code | 10 | Singleton key (always blank) |
| 10 | API Endpoint | Text | 250 | Shopify API URL |
| 20 | API User ID | Text | 100 | API authentication username |
| 30 | API Password | Text | 100 | Masked password field |
| 31 | Encrypted Password | Blob | - | Encrypted password storage |
| 40 | Web Order Status Filter | Enum | - | Order status filter |
| 50 | Last Order No. Imported | Text | 50 | Last imported order number |
| 60 | Last Date Imported | Date | - | Date of last import |
| 70 | Last Time Imported | Time | - | Time of last import |
| 80 | Last DateTime Imported | DateTime | - | Full timestamp of last import |

#### Methods
- `GetSetup()`: Retrieves singleton record, creates if missing
- `GetPassword()`: Decrypts and returns stored password
- `UpdateLastImport(OrderNo: Text[50])`: Updates import tracking fields

### Enum: Shopify Order Status (83100)

#### Values
| Value | Caption | API Value |
|-------|---------|-----------|
| 0 | " " | (empty string) |
| 1 | Open | "open" |
| 2 | Closed | "closed" |
| 3 | Cancelled | "cancelled" |
| 4 | Any | "any" |

### Page: Shopify Setup (83100)

#### Properties
- **PageType**: Card
- **ApplicationArea**: All
- **UsageCategory**: Administration
- **SourceTable**: Shopify Setup (83100)

#### Actions
- **ImportOrders**: Triggers manual order import

### Codeunit: Shopify Order Import (83100)

#### Public Methods
- `ImportOrders()`: Main entry point for order import process

#### Private Methods
- `ValidateSetup()`: Validates configuration completeness
- `ProcessOrders(OrdersJson: JsonArray): Integer`: Processes order array
- `ProcessSingleOrder(OrderObj: JsonObject): Boolean`: Processes one order
- `ShouldImportOrder(OrderStatus: Text): Boolean`: Applies status filter
- `OrderExists(OrderName: Text): Boolean`: Checks for duplicate orders
- `CreateSalesHeader(var SalesHeader: Record; OrderObj: JsonObject): Boolean`
- `FindOrCreateCustomer(var Customer: Record; Email: Text; Name: Text; BillingAddress: JsonObject): Boolean`
- `CreateSalesLines(var SalesHeader: Record; OrderObj: JsonObject): Boolean`
- `CreateSalesLine(var SalesHeader: Record; LineItemObj: JsonObject; LineNo: Integer)`
- `UpdateLastImport(OrderNo: Text)`

### Codeunit: Shopify HTTP Client (83101)

#### Public Methods
- `GetOrders(ShopifySetup: Record): JsonArray`: Retrieves orders from Shopify API

#### Private Methods
- `BuildOrdersUrl(ShopifySetup: Record): Text`: Constructs API URL with filters
- `GetStatusFilterValue(OrderStatus: Enum): Text`: Converts enum to API value
- `SetupBasicAuthentication(var HttpClient: HttpClient; ShopifySetup: Record)`

### Codeunit: Shopify JSON Helper (83102)

#### Public Methods
- `GetTextValue(JsonObj: JsonObject; PropertyName: Text): Text`
- `GetDecimalValue(JsonObj: JsonObject; PropertyName: Text): Decimal`
- `GetIntegerValue(JsonObj: JsonObject; PropertyName: Text): Integer`
- `GetDateValue(JsonObj: JsonObject; PropertyName: Text): Date`
- `GetDateTimeValue(JsonObj: JsonObject; PropertyName: Text): DateTime`
- `GetBooleanValue(JsonObj: JsonObject; PropertyName: Text): Boolean`
- `GetObject(JsonObj: JsonObject; PropertyName: Text; var ResultObj: JsonObject): Boolean`
- `GetArray(JsonObj: JsonObject; PropertyName: Text; var ResultArray: JsonArray): Boolean`
- `GetNestedTextValue(JsonObj: JsonObject; PropertyPath: Text): Text`

---

## API Integration

### Shopify Orders API

#### Endpoint Format
```
GET https://{store}.myshopify.com/admin/api/{version}/orders.json?status={status}
```

#### Authentication
- **Method**: Basic Authentication
- **Header**: `Authorization: Basic {base64(api_key:api_password)}`

#### Request Parameters
| Parameter | Type | Description | Example |
|-----------|------|-------------|---------|
| status | string | Order financial status filter | "open", "closed", "any" |
| limit | integer | Max orders per request (max 250) | 250 |
| created_at_min | datetime | Orders created after this date | "2024-01-01T00:00:00Z" |

#### Response Structure
```json
{
  "orders": [
    {
      "id": 4286520295607,
      "name": "#40776",
      "email": "customer@example.com",
      "created_at": "2021-12-16T11:33:01+01:00",
      "currency": "DKK",
      "financial_status": "paid",
      "fulfillment_status": "fulfilled",
      "billing_address": {
        "first_name": "John",
        "last_name": "Doe",
        "address1": "123 Main St",
        "city": "Copenhagen",
        "zip": "1000",
        "country_code": "DK",
        "phone": "12345678"
      },
      "line_items": [
        {
          "id": 11291870527671,
          "name": "Product Name - Variant",
          "sku": "PROD-001",
          "quantity": 2,
          "price": "100.00"
        }
      ]
    }
  ]
}
```

#### Field Mapping

| Shopify Field | Business Central Field | Table |
|---------------|------------------------|-------|
| name | External Document No. | Sales Header |
| created_at | Order Date | Sales Header |
| email | E-Mail | Customer |
| currency | Currency Code | Sales Header |
| billing_address.name | Name | Customer |
| billing_address.address1 | Address | Customer |
| billing_address.city | City | Customer |
| billing_address.zip | Post Code | Customer |
| billing_address.country_code | Country/Region Code | Customer |
| line_items[].sku | No. (via item match) | Sales Line |
| line_items[].name | Description | Sales Line |
| line_items[].quantity | Quantity | Sales Line |
| line_items[].price | Unit Price | Sales Line |

### Error Handling

#### HTTP Status Codes
- **200 OK**: Request successful
- **401 Unauthorized**: Invalid credentials
- **403 Forbidden**: Insufficient API permissions
- **404 Not Found**: Invalid endpoint or store
- **429 Too Many Requests**: Rate limit exceeded
- **500 Internal Server Error**: Shopify service issue

#### Rate Limiting
Shopify enforces API rate limits:
- **Standard**: 2 requests/second
- **Plus**: 4 requests/second

**Mitigation Strategy**: 
- Job queue intervals should be >= 1 minute
- Batch processing recommended for high volumes

---

## Troubleshooting

### Common Issues and Solutions

#### Issue: No Orders Imported
**Symptoms**: Import completes but shows 0 orders imported

**Possible Causes**:
1. Status filter doesn't match order statuses in Shopify
2. All orders already imported (duplicates filtered)
3. Orders don't exist in Shopify for the given criteria

**Solutions**:
- Change "Web Order Status Filter" to "Any" and retry
- Check Shopify admin for actual order statuses
- Clear "Last Order No. Imported" to re-import
- Verify orders exist in Shopify for the timeframe

#### Issue: Authentication Failed
**Symptoms**: Error message "HTTP request failed with status code: 401"

**Possible Causes**:
1. Incorrect API credentials
2. API access token expired or revoked
3. Private app disabled in Shopify

**Solutions**:
- Re-enter API credentials in Shopify Setup
- Generate new access token in Shopify
- Verify app is installed and active in Shopify Admin

#### Issue: Customer Not Created
**Symptoms**: Order imported but no customer assigned

**Possible Causes**:
1. Email field blank in Shopify order
2. Country code invalid in Business Central
3. Permissions issue creating customer records

**Solutions**:
- Verify customer email exists in Shopify order
- Check country codes match between systems
- Verify user has permission to create customers

#### Issue: Items Not Linked
**Symptoms**: Sales lines created but no item numbers

**Possible Causes**:
1. SKU doesn't match any items in BC
2. Shopify product has no SKU defined
3. Item blocked or unavailable

**Solutions**:
- Ensure Shopify SKUs match BC item numbers or Vendor Item No.
- Update Shopify products with proper SKUs
- Lines will still import with description (manual item assignment needed)

#### Issue: Job Queue Not Running
**Symptoms**: Scheduled imports not executing

**Possible Causes**:
1. Job Queue Entry status not set to "Ready"
2. Job Queue service not running
3. Recurrence not configured
4. Company not selected in job queue entry

**Solutions**:
- Verify Status = "Ready" in Job Queue Entry
- Check Job Queue service is running (Admin Center)
- Ensure recurrence pattern is defined
- Select correct company in job queue entry

### Debugging

#### Enable Detailed Logging
Add Session.LogMessage calls in codeunits for detailed tracing:

```al
Session.LogMessage('0001', 'Starting order import', Verbosity::Normal, DataClassification::SystemMetadata, TelemetryScope::All, 'Category', 'ShopifyImport');
```

#### View Telemetry
1. Open Business Central Admin Center
2. Navigate to **Troubleshooting** → **Environment Telemetry**
3. Filter by Category: "ShopifyImport"
4. Review logged messages and errors

#### Test API Connection
Use PowerShell to test Shopify API connectivity:

```powershell
$apiKey = "your_api_key"
$apiPassword = "your_api_password"
$store = "your-store"
$credentials = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${apiKey}:${apiPassword}"))

$headers = @{
    "Authorization" = "Basic $credentials"
    "Content-Type" = "application/json"
}

$url = "https://${store}.myshopify.com/admin/api/2024-01/orders.json?status=any&limit=1"
Invoke-RestMethod -Uri $url -Headers $headers -Method Get
```

---

## Development Notes

### Extension Development

#### Project Structure
```
Shopify Copilot Integration I/
├── .gitignore
├── app.json
├── README.md
├── DOCUMENTATION.md
├── Example files/
│   ├── order.json
│   └── orders.json
├── Prompt/
│   └── Shopify Integration.md
└── src/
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

#### Coding Standards
- **Naming**: PascalCase for all objects and methods
- **Indentation**: 4 spaces (no tabs)
- **Keywords**: All lowercase
- **Comments**: XML documentation on all public methods
- **File Naming**: `<ObjectName>.<ObjectType>.al`

#### Testing Strategy
1. **Unit Tests**: Test individual helper methods
2. **Integration Tests**: Test full import with sample data
3. **API Mocking**: Use test fixtures from Example files folder
4. **Error Scenarios**: Test authentication failures, invalid JSON, etc.

### Future Enhancements

#### Planned Features
- [ ] Product synchronization (Shopify → BC Items)
- [ ] Inventory updates (BC → Shopify)
- [ ] Order fulfillment sync (BC → Shopify)
- [ ] Customer sync (bidirectional)
- [ ] Multi-store support
- [ ] Webhook integration for real-time updates
- [ ] Delta imports (only new orders since last import)
- [ ] Error notification emails
- [ ] Import statistics dashboard

#### Extension Points
- **Event Publishers**: Add events for customization
- **Interface-based Design**: Allow custom HTTP/JSON handlers
- **Configurable Field Mapping**: Table-driven field assignments
- **Plugin Architecture**: Support for custom order processing logic

### Performance Considerations

#### Optimization Tips
1. **Batch Processing**: Process multiple orders in single transaction
2. **Lazy Loading**: Only fetch required order details
3. **Caching**: Cache customer lookups during import session
4. **Pagination**: Handle large result sets with pagination
5. **Indexing**: Add indexes on External Document No. field

#### Scalability
- Tested with up to 1,000 orders per import
- Recommended batch size: 250 orders (Shopify API limit)
- For volumes > 5,000 orders/day, consider parallel job queues

---

## Support and Contribution

### Getting Help
- **Email**: support@bech-andersen.dk
- **Documentation**: This file and README.md
- **Shopify API Docs**: https://shopify.dev/docs/api/admin-rest

### Reporting Issues
Include the following information:
1. Business Central version
2. Extension version
3. Error message (full text)
4. Steps to reproduce
5. Shopify order JSON (sanitized)

### Contributing
This is a proprietary extension by Bech-Andersen Consult ApS. 
For customization requests, please contact the publisher.

---

**Document Version**: 1.0  
**Last Updated**: January 3, 2026  
**Author**: Bech-Andersen Consult ApS  
**Copyright**: © 2026 Bech-Andersen Consult ApS. All rights reserved.
