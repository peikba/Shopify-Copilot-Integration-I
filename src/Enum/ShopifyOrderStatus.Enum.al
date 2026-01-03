/// <summary>
/// Enum Shopify Order Status (ID 83100).
/// Represents the status filter for Shopify orders.
/// </summary>
enum 83100 "Shopify Order Status"
{
    Caption = 'Shopify Order Status';
    Extensible = false;

    value(0; " ")
    {
        Caption = ' ';
    }
    value(1; Open)
    {
        Caption = 'Open';
    }
    value(2; Closed)
    {
        Caption = 'Closed';
    }
    value(3; Cancelled)
    {
        Caption = 'Cancelled';
    }
    value(4; Any)
    {
        Caption = 'Any';
    }
}
