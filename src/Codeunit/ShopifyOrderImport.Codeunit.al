/// <summary>
/// Codeunit Shopify Order Import (ID 83100).
/// Handles importing orders from Shopify API and creating Sales Orders in Business Central.
/// </summary>
codeunit 83100 "Shopify Order Import"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ImportOrders();
    end;

    var
        ShopifySetup: Record "Shopify Setup";
        HttpClientHelper: Codeunit "Shopify HTTP Client";
        JsonHelper: Codeunit "Shopify JSON Helper";
        ImportInProgressMsg: Label 'Importing orders from Shopify...';
        ImportCompletedMsg: Label 'Import completed. %1 order(s) imported successfully.', Comment = '%1 = Number of orders';
        NoSetupErr: Label 'Shopify Setup is not configured. Please configure the setup before importing orders.';

    /// <summary>
    /// Main procedure to import orders from Shopify.
    /// </summary>
    procedure ImportOrders()
    var
        OrdersJson: JsonArray;
        OrderCount: Integer;
        Window: Dialog;
    begin
        ShopifySetup.GetSetup();
        ValidateSetup();

        Window.Open(ImportInProgressMsg);

        OrdersJson := HttpClientHelper.GetOrders(ShopifySetup);
        OrderCount := ProcessOrders(OrdersJson);

        Window.Close();
        Message(ImportCompletedMsg, OrderCount);
    end;

    /// <summary>
    /// Validates that the setup is configured correctly.
    /// </summary>
    local procedure ValidateSetup()
    begin
        ShopifySetup.TestField("API Endpoint");
        ShopifySetup.TestField("API User ID");

        if not ShopifySetup."Encrypted Password".HasValue() then
            Error(NoSetupErr);
    end;

    /// <summary>
    /// Processes the orders from JSON array.
    /// </summary>
    /// <param name="OrdersJson">JSON array containing orders.</param>
    /// <returns>Number of orders imported.</returns>
    local procedure ProcessOrders(OrdersJson: JsonArray): Integer
    var
        OrderToken: JsonToken;
        OrderCount: Integer;
    begin
        OrderCount := 0;
        foreach OrderToken in OrdersJson do
            if ProcessSingleOrder(OrderToken.AsObject()) then
                OrderCount += 1;

        exit(OrderCount);
    end;

    /// <summary>
    /// Processes a single order and creates a Sales Order.
    /// </summary>
    /// <param name="OrderObj">JSON object containing order data.</param>
    /// <returns>True if order was processed successfully.</returns>
    local procedure ProcessSingleOrder(OrderObj: JsonObject): Boolean
    var
        SalesHeader: Record "Sales Header";
        OrderStatus: Text;
    begin
        // Check order status filter
        OrderStatus := JsonHelper.GetTextValue(OrderObj, 'financial_status');
        if not ShouldImportOrder(OrderStatus) then
            exit(false);

        // Check if order already exists
        if OrderExists(JsonHelper.GetTextValue(OrderObj, 'name')) then
            exit(false);

        // Create Sales Header
        if not CreateSalesHeader(SalesHeader, OrderObj) then
            exit(false);

        // Create Sales Lines
        if not CreateSalesLines(SalesHeader, OrderObj) then begin
            SalesHeader.Delete(true);
            exit(false);
        end;

        // Update last import information
        UpdateLastImport(JsonHelper.GetTextValue(OrderObj, 'name'));

        exit(true);
    end;

    /// <summary>
    /// Checks if the order should be imported based on status filter.
    /// </summary>
    /// <param name="OrderStatus">The order status from Shopify.</param>
    /// <returns>True if order should be imported.</returns>
    local procedure ShouldImportOrder(OrderStatus: Text): Boolean
    begin
        case ShopifySetup."Web Order Status Filter" of
            ShopifySetup."Web Order Status Filter"::" ":
                exit(OrderStatus = '');
            ShopifySetup."Web Order Status Filter"::Open:
                exit(OrderStatus.ToLower() = 'open');
            ShopifySetup."Web Order Status Filter"::Closed:
                exit(OrderStatus.ToLower() = 'closed');
            ShopifySetup."Web Order Status Filter"::Cancelled:
                exit(OrderStatus.ToLower() = 'cancelled');
            ShopifySetup."Web Order Status Filter"::Any:
                exit(true);
        end;
        exit(false);
    end;

    /// <summary>
    /// Checks if an order already exists in Business Central.
    /// </summary>
    /// <param name="OrderName">The Shopify order name/number.</param>
    /// <returns>True if order exists.</returns>
    local procedure OrderExists(OrderName: Text): Boolean
    var
        SalesHeader: Record "Sales Header";
    begin
        SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
        SalesHeader.SetRange("External Document No.", OrderName);
        exit(not SalesHeader.IsEmpty());
    end;

    /// <summary>
    /// Creates a Sales Header from Shopify order data.
    /// </summary>
    /// <param name="SalesHeader">The Sales Header record to create.</param>
    /// <param name="OrderObj">JSON object containing order data.</param>
    /// <returns>True if Sales Header was created successfully.</returns>
    local procedure CreateSalesHeader(var SalesHeader: Record "Sales Header"; OrderObj: JsonObject): Boolean
    var
        Customer: Record Customer;
        BillingAddress: JsonObject;
        CustomerEmail: Text;
        CustomerName: Text;
    begin
        Clear(SalesHeader);
        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::Order;
        SalesHeader.Insert(true);

        // Set external document number (Shopify Order Number)
        SalesHeader."External Document No." := CopyStr(JsonHelper.GetTextValue(OrderObj, 'name'), 1, MaxStrLen(SalesHeader."External Document No."));

        // Set order date
        SalesHeader."Order Date" := JsonHelper.GetDateValue(OrderObj, 'created_at');
        SalesHeader."Document Date" := SalesHeader."Order Date";

        // Get customer information
        CustomerEmail := JsonHelper.GetTextValue(OrderObj, 'email');
        if JsonHelper.GetObject(OrderObj, 'billing_address', BillingAddress) then
            CustomerName := JsonHelper.GetTextValue(BillingAddress, 'name');

        // Find or create customer
        if FindOrCreateCustomer(Customer, CustomerEmail, CustomerName, BillingAddress) then
            SalesHeader.Validate("Sell-to Customer No.", Customer."No.");

        // Set currency
        SalesHeader.Validate("Currency Code", CopyStr(JsonHelper.GetTextValue(OrderObj, 'currency'), 1, MaxStrLen(SalesHeader."Currency Code")));

        SalesHeader.Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Finds or creates a customer based on email.
    /// </summary>
    /// <param name="Customer">The Customer record to find or create.</param>
    /// <param name="Email">Customer email.</param>
    /// <param name="Name">Customer name.</param>
    /// <param name="BillingAddress">Billing address JSON object.</param>
    /// <returns>True if customer was found or created.</returns>
    local procedure FindOrCreateCustomer(var Customer: Record Customer; Email: Text; Name: Text; BillingAddress: JsonObject): Boolean
    begin
        // Try to find customer by email
        Customer.SetRange("E-Mail", Email);
        if Customer.FindFirst() then
            exit(true);

        // Create new customer
        Customer.Init();
        Customer.Insert(true);
        Customer.Validate(Name, CopyStr(Name, 1, MaxStrLen(Customer.Name)));
        Customer.Validate("E-Mail", CopyStr(Email, 1, MaxStrLen(Customer."E-Mail")));

        // Set address fields
        Customer.Address := CopyStr(JsonHelper.GetTextValue(BillingAddress, 'address1'), 1, MaxStrLen(Customer.Address));
        Customer."Address 2" := CopyStr(JsonHelper.GetTextValue(BillingAddress, 'address2'), 1, MaxStrLen(Customer."Address 2"));
        Customer.City := CopyStr(JsonHelper.GetTextValue(BillingAddress, 'city'), 1, MaxStrLen(Customer.City));
        Customer."Post Code" := CopyStr(JsonHelper.GetTextValue(BillingAddress, 'zip'), 1, MaxStrLen(Customer."Post Code"));
        Customer."Country/Region Code" := CopyStr(JsonHelper.GetTextValue(BillingAddress, 'country_code'), 1, MaxStrLen(Customer."Country/Region Code"));
        Customer."Phone No." := CopyStr(JsonHelper.GetTextValue(BillingAddress, 'phone'), 1, MaxStrLen(Customer."Phone No."));

        Customer.Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Creates Sales Lines from Shopify order line items.
    /// </summary>
    /// <param name="SalesHeader">The Sales Header to add lines to.</param>
    /// <param name="OrderObj">JSON object containing order data.</param>
    /// <returns>True if Sales Lines were created successfully.</returns>
    local procedure CreateSalesLines(var SalesHeader: Record "Sales Header"; OrderObj: JsonObject): Boolean
    var
        LineItemsArray: JsonArray;
        LineItemToken: JsonToken;
        LineNo: Integer;
    begin
        if not JsonHelper.GetArray(OrderObj, 'line_items', LineItemsArray) then
            exit(false);

        LineNo := 10000;
        foreach LineItemToken in LineItemsArray do begin
            CreateSalesLine(SalesHeader, LineItemToken.AsObject(), LineNo);
            LineNo += 10000;
        end;

        exit(true);
    end;

    /// <summary>
    /// Creates a single Sales Line from line item data.
    /// </summary>
    /// <param name="SalesHeader">The Sales Header to add line to.</param>
    /// <param name="LineItemObj">JSON object containing line item data.</param>
    /// <param name="LineNo">Line number.</param>
    local procedure CreateSalesLine(var SalesHeader: Record "Sales Header"; LineItemObj: JsonObject; LineNo: Integer)
    var
        SalesLine: Record "Sales Line";
        Item: Record Item;
        SKU: Text;
    begin
        Clear(SalesLine);
        SalesLine.Init();
        SalesLine."Document Type" := SalesHeader."Document Type";
        SalesLine."Document No." := SalesHeader."No.";
        SalesLine."Line No." := LineNo;

        // Try to find item by SKU
        SKU := JsonHelper.GetTextValue(LineItemObj, 'sku');
        if SKU <> '' then begin
            Item.SetRange("Vendor Item No.", SKU);
            if not Item.FindFirst() then begin
                Item.Reset();
                Item.SetRange("No.", SKU);
                Item.FindFirst();
            end;
        end;

        if Item."No." <> '' then begin
            SalesLine.Type := SalesLine.Type::Item;
            SalesLine.Validate("No.", Item."No.");
        end else begin
            SalesLine.Type := SalesLine.Type::" ";
            SalesLine.Description := CopyStr(JsonHelper.GetTextValue(LineItemObj, 'name'), 1, MaxStrLen(SalesLine.Description));
        end;

        SalesLine.Validate(Quantity, JsonHelper.GetDecimalValue(LineItemObj, 'quantity'));
        SalesLine.Validate("Unit Price", JsonHelper.GetDecimalValue(LineItemObj, 'price'));

        SalesLine.Insert(true);
    end;

    /// <summary>
    /// Updates the last import information in setup.
    /// </summary>
    /// <param name="OrderNo">The last order number imported.</param>
    local procedure UpdateLastImport(OrderNo: Text)
    begin
        ShopifySetup.UpdateLastImport(CopyStr(OrderNo, 1, MaxStrLen(ShopifySetup."Last Order No. Imported")));
    end;
}
