/// <summary>
/// Codeunit Shopify JSON Helper (ID 83102).
/// Provides helper functions for parsing JSON data from Shopify.
/// </summary>
codeunit 83102 "Shopify JSON Helper"
{
    /// <summary>
    /// Gets a text value from JSON object.
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <returns>The text value or empty string if not found.</returns>
    procedure GetTextValue(JsonObj: JsonObject; PropertyName: Text): Text
    var
        JsonToken: JsonToken;
    begin
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit('');

        if JsonToken.IsValue() then
            exit(JsonToken.AsValue().AsText());

        exit('');
    end;

    /// <summary>
    /// Gets a decimal value from JSON object.
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <returns>The decimal value or 0 if not found.</returns>
    procedure GetDecimalValue(JsonObj: JsonObject; PropertyName: Text): Decimal
    var
        JsonToken: JsonToken;
        DecimalValue: Decimal;
        TextValue: Text;
    begin
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(0);

        if JsonToken.IsValue() then begin
            TextValue := JsonToken.AsValue().AsText();
            if Evaluate(DecimalValue, TextValue) then
                exit(DecimalValue);
        end;

        exit(0);
    end;

    /// <summary>
    /// Gets an integer value from JSON object.
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <returns>The integer value or 0 if not found.</returns>
    procedure GetIntegerValue(JsonObj: JsonObject; PropertyName: Text): Integer
    var
        JsonToken: JsonToken;
        IntegerValue: Integer;
        TextValue: Text;
    begin
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(0);

        if JsonToken.IsValue() then begin
            TextValue := JsonToken.AsValue().AsText();
            if Evaluate(IntegerValue, TextValue) then
                exit(IntegerValue);
        end;

        exit(0);
    end;

    /// <summary>
    /// Gets a date value from JSON object (ISO 8601 format).
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <returns>The date value or today if not found.</returns>
    procedure GetDateValue(JsonObj: JsonObject; PropertyName: Text): Date
    var
        JsonToken: JsonToken;
        DateTimeValue: DateTime;
        TextValue: Text;
    begin
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(Today);

        if JsonToken.IsValue() then begin
            TextValue := JsonToken.AsValue().AsText();
            if Evaluate(DateTimeValue, TextValue, 9) then // Format 9 is ISO 8601
                exit(DT2Date(DateTimeValue));
        end;

        exit(Today);
    end;

    /// <summary>
    /// Gets a datetime value from JSON object (ISO 8601 format).
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <returns>The datetime value or current datetime if not found.</returns>
    procedure GetDateTimeValue(JsonObj: JsonObject; PropertyName: Text): DateTime
    var
        JsonToken: JsonToken;
        DateTimeValue: DateTime;
        TextValue: Text;
    begin
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(CurrentDateTime);

        if JsonToken.IsValue() then begin
            TextValue := JsonToken.AsValue().AsText();
            if Evaluate(DateTimeValue, TextValue, 9) then // Format 9 is ISO 8601
                exit(DateTimeValue);
        end;

        exit(CurrentDateTime);
    end;

    /// <summary>
    /// Gets a boolean value from JSON object.
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <returns>The boolean value or false if not found.</returns>
    procedure GetBooleanValue(JsonObj: JsonObject; PropertyName: Text): Boolean
    var
        JsonToken: JsonToken;
    begin
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(false);

        if JsonToken.IsValue() then
            exit(JsonToken.AsValue().AsBoolean());

        exit(false);
    end;

    /// <summary>
    /// Gets a JSON object from a JSON object.
    /// </summary>
    /// <param name="JsonObj">The parent JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <param name="ResultObj">The resulting JSON object.</param>
    /// <returns>True if object was found and retrieved.</returns>
    procedure GetObject(JsonObj: JsonObject; PropertyName: Text; var ResultObj: JsonObject): Boolean
    var
        JsonToken: JsonToken;
    begin
        Clear(ResultObj);
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(false);

        if not JsonToken.IsObject() then
            exit(false);

        ResultObj := JsonToken.AsObject();
        exit(true);
    end;

    /// <summary>
    /// Gets a JSON array from a JSON object.
    /// </summary>
    /// <param name="JsonObj">The parent JSON object.</param>
    /// <param name="PropertyName">The property name.</param>
    /// <param name="ResultArray">The resulting JSON array.</param>
    /// <returns>True if array was found and retrieved.</returns>
    procedure GetArray(JsonObj: JsonObject; PropertyName: Text; var ResultArray: JsonArray): Boolean
    var
        JsonToken: JsonToken;
    begin
        Clear(ResultArray);
        if not JsonObj.Get(PropertyName, JsonToken) then
            exit(false);

        if not JsonToken.IsArray() then
            exit(false);

        ResultArray := JsonToken.AsArray();
        exit(true);
    end;

    /// <summary>
    /// Gets a nested text value from JSON object using dot notation.
    /// </summary>
    /// <param name="JsonObj">The JSON object.</param>
    /// <param name="PropertyPath">The property path (e.g., 'customer.email').</param>
    /// <returns>The text value or empty string if not found.</returns>
    procedure GetNestedTextValue(JsonObj: JsonObject; PropertyPath: Text): Text
    var
        PathParts: List of [Text];
        CurrentObj: JsonObject;
        NextObj: JsonObject;
        PathPart: Text;
        i: Integer;
    begin
        PathParts := PropertyPath.Split('.');
        CurrentObj := JsonObj;

        for i := 1 to PathParts.Count() - 1 do begin
            PathPart := PathParts.Get(i);
            if not GetObject(CurrentObj, PathPart, NextObj) then
                exit('');
            CurrentObj := NextObj;
        end;

        exit(GetTextValue(CurrentObj, PathParts.Get(PathParts.Count())));
    end;
}
