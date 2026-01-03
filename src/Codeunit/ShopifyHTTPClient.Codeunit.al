/// <summary>
/// Codeunit Shopify HTTP Client (ID 83101).
/// Handles HTTP communication with Shopify API.
/// </summary>
codeunit 83101 "Shopify HTTP Client"
{
    var
        HttpRequestFailedErr: Label 'HTTP request failed with status code: %1', Comment = '%1 = Status code';
        InvalidResponseErr: Label 'Invalid response from Shopify API.';

    /// <summary>
    /// Gets orders from Shopify API.
    /// </summary>
    /// <param name="ShopifySetup">Shopify Setup record.</param>
    /// <returns>JSON array containing orders.</returns>
    procedure GetOrders(ShopifySetup: Record "Shopify Setup"): JsonArray
    var
        HttpClient: HttpClient;
        HttpRequestMessage: HttpRequestMessage;
        HttpResponseMessage: HttpResponseMessage;
        JsonHelper: Codeunit "Shopify JSON Helper";
        ResponseText: Text;
        ResponseJson: JsonObject;
        OrdersArray: JsonArray;
        Url: Text;
    begin
        // Build URL with status filter
        Url := BuildOrdersUrl(ShopifySetup);

        // Setup authentication
        SetupBasicAuthentication(HttpClient, ShopifySetup);

        // Make HTTP request
        if not HttpClient.Get(Url, HttpResponseMessage) then
            Error(HttpRequestFailedErr, HttpResponseMessage.HttpStatusCode());

        if not HttpResponseMessage.IsSuccessStatusCode() then
            Error(HttpRequestFailedErr, HttpResponseMessage.HttpStatusCode());

        // Parse response
        HttpResponseMessage.Content().ReadAs(ResponseText);
        if not ResponseJson.ReadFrom(ResponseText) then
            Error(InvalidResponseErr);

        // Extract orders array
        if ResponseJson.Contains('orders') then begin
            if not JsonHelper.GetArray(ResponseJson, 'orders', OrdersArray) then
                Clear(OrdersArray);
        end else if ResponseJson.Contains('order') then begin
            // Single order response
            Clear(OrdersArray);
            OrdersArray.Add(ResponseJson.AsToken());
        end;

        exit(OrdersArray);
    end;

    /// <summary>
    /// Builds the orders URL with filters.
    /// </summary>
    /// <param name="ShopifySetup">Shopify Setup record.</param>
    /// <returns>Complete URL for orders endpoint.</returns>
    local procedure BuildOrdersUrl(ShopifySetup: Record "Shopify Setup"): Text
    var
        Url: Text;
        StatusFilter: Text;
    begin
        Url := ShopifySetup."API Endpoint";
        if not Url.EndsWith('/') then
            Url += '/';
        Url += 'orders.json';

        // Add status filter if not "Any"
        if ShopifySetup."Web Order Status Filter" <> ShopifySetup."Web Order Status Filter"::Any then begin
            StatusFilter := GetStatusFilterValue(ShopifySetup."Web Order Status Filter");
            if StatusFilter <> '' then
                Url += '?status=' + StatusFilter;
        end;

        exit(Url);
    end;

    /// <summary>
    /// Gets the status filter value for API.
    /// </summary>
    /// <param name="OrderStatus">Order status enum.</param>
    /// <returns>Status filter value for API.</returns>
    local procedure GetStatusFilterValue(OrderStatus: Enum "Shopify Order Status"): Text
    begin
        case OrderStatus of
            OrderStatus::" ":
                exit('');
            OrderStatus::Open:
                exit('open');
            OrderStatus::Closed:
                exit('closed');
            OrderStatus::Cancelled:
                exit('cancelled');
            OrderStatus::Any:
                exit('any');
        end;
        exit('');
    end;

    /// <summary>
    /// Sets up basic authentication for HTTP client.
    /// </summary>
    /// <param name="HttpClient">HTTP client to configure.</param>
    /// <param name="ShopifySetup">Shopify Setup record.</param>
    local procedure SetupBasicAuthentication(var HttpClient: HttpClient; ShopifySetup: Record "Shopify Setup")
    var
        HttpHeaders: HttpHeaders;
        Base64Convert: Codeunit "Base64 Convert";
        Credentials: Text;
        EncodedCredentials: Text;
    begin
        // Create Basic Auth header
        Credentials := ShopifySetup."API User ID" + ':' + ShopifySetup.GetPassword();
        EncodedCredentials := Base64Convert.ToBase64(Credentials);

        HttpClient.DefaultRequestHeaders().Add('Authorization', 'Basic ' + EncodedCredentials);
        HttpClient.DefaultRequestHeaders().Add('Content-Type', 'application/json');
    end;
}
