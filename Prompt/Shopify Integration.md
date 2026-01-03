Goal: 
Use AL language and create a app for Business Central.
Create an app to integrate between Shopifys API and Business Central
Format: use filenaming and structure from https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/compliance/apptest-bestpracticesforalcode
Use the Example files from the "Example Files" folder
Context: This will enable Business Central to retrieve Orders from the Shopify API
Expectations/Format: The list page must filter for only orders with the status from the setup file
Source: The solution must meet the following requirements
- Utilize the Sales Header and Sales Line table and pages in base application
Requirements:
- Create a codeunit: 
  - to run in a job queue to retrieve orders on a regular basis 
  - Importing the orders
  - Inserting the orders into the Sales Header and Sales Line Table
- A Setup table and Page must be created the page must include:
  - The Endpoint for the API
  - Tae last order number imported
  - The Last Date imported
  - The Last Time imported
  - The Last DateTime imported
  - The User ID for the API
  - The Password for the API and the password must be enchrypted
  - The Web Order Status to be imported (" ",Open,closed,cancelled,any) 

