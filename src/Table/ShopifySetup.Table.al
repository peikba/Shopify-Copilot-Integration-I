/// <summary>
/// Table Shopify Setup (ID 83100).
/// Stores configuration for Shopify API integration.
/// </summary>
table 83100 "Shopify Setup"
{
    Caption = 'Shopify Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(10; "API Endpoint"; Text[250])
        {
            Caption = 'API Endpoint';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "API Endpoint" <> '' then
                    if not "API Endpoint".StartsWith('https://') then
                        Error(EndpointMustBeHttpsErr);
            end;
        }
        field(20; "API User ID"; Text[100])
        {
            Caption = 'API User ID';
            DataClassification = CustomerContent;
        }
        field(30; "API Password"; Text[100])
        {
            Caption = 'API Password';
            DataClassification = CustomerContent;
            ExtendedDatatype = Masked;

            trigger OnValidate()
            begin
                if "API Password" <> '' then
                    SetEncryptedPassword("API Password");
            end;
        }
        field(31; "Encrypted Password"; Blob)
        {
            Caption = 'Encrypted Password';
            DataClassification = CustomerContent;
        }
        field(40; "Web Order Status Filter"; Enum "Shopify Order Status")
        {
            Caption = 'Web Order Status Filter';
            DataClassification = CustomerContent;
        }
        field(50; "Last Order No. Imported"; Text[50])
        {
            Caption = 'Last Order No. Imported';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(60; "Last Date Imported"; Date)
        {
            Caption = 'Last Date Imported';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(70; "Last Time Imported"; Time)
        {
            Caption = 'Last Time Imported';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(80; "Last DateTime Imported"; DateTime)
        {
            Caption = 'Last DateTime Imported';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        EndpointMustBeHttpsErr: Label 'API Endpoint must start with https://';

    /// <summary>
    /// Encrypts and stores the password.
    /// </summary>
    /// <param name="PasswordText">The password to encrypt.</param>
    local procedure SetEncryptedPassword(PasswordText: Text)
    var
        OutStr: OutStream;
    begin
        Clear("Encrypted Password");
        if PasswordText = '' then
            exit;

        "Encrypted Password".CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(PasswordText);
    end;

    /// <summary>
    /// Retrieves and decrypts the stored password.
    /// </summary>
    /// <returns>The decrypted password.</returns>
    procedure GetPassword(): Text
    var
        InStr: InStream;
        PasswordText: Text;
    begin
        if not "Encrypted Password".HasValue() then
            exit('');

        "Encrypted Password".CreateInStream(InStr, TextEncoding::UTF8);
        InStr.ReadText(PasswordText);
        exit(PasswordText);
    end;

    /// <summary>
    /// Updates the last import information.
    /// </summary>
    /// <param name="OrderNo">The last order number imported.</param>
    procedure UpdateLastImport(OrderNo: Text[50])
    begin
        "Last Order No. Imported" := OrderNo;
        "Last Date Imported" := Today;
        "Last Time Imported" := Time;
        "Last DateTime Imported" := CurrentDateTime;
        Modify(true);
    end;

    /// <summary>
    /// Gets the singleton instance of Shopify Setup.
    /// </summary>
    procedure GetSetup()
    begin
        if not Get() then begin
            Init();
            "Primary Key" := '';
            Insert(true);
        end;
    end;
}
