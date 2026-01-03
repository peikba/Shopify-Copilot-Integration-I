/// <summary>
/// Page Shopify Setup (ID 83100).
/// Configuration page for Shopify API integration.
/// </summary>
page 83100 "Shopify Setup"
{
    Caption = 'Shopify Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Shopify Setup";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("API Endpoint"; Rec."API Endpoint")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Shopify API endpoint URL. Must start with https://';
                }
                field("API User ID"; Rec."API User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the User ID for Shopify API authentication.';
                }
                field("API Password"; Rec."API Password")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the password for Shopify API authentication. The password will be encrypted.';
                    ExtendedDatatype = Masked;
                }
                field("Web Order Status Filter"; Rec."Web Order Status Filter")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies which order status to import from Shopify.';
                }
            }
            group(LastImport)
            {
                Caption = 'Last Import Information';

                field("Last Order No. Imported"; Rec."Last Order No. Imported")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last order number that was imported from Shopify.';
                }
                field("Last Date Imported"; Rec."Last Date Imported")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date of the last import.';
                }
                field("Last Time Imported"; Rec."Last Time Imported")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the time of the last import.';
                }
                field("Last DateTime Imported"; Rec."Last DateTime Imported")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date and time of the last import.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportOrders)
            {
                ApplicationArea = All;
                Caption = 'Import Orders';
                ToolTip = 'Imports orders from Shopify API.';
                Image = Import;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    ShopifyOrderImport: Codeunit "Shopify Order Import";
                begin
                    ShopifyOrderImport.ImportOrders();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.GetSetup();
    end;
}
